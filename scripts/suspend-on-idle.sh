#! /bin/bash

## CONFIG

SLEEP_THRESHOLD_MINUTES=60

## VARS

greeter_since=""   # when the greeter timer started, empty if not running
idle_millis=0
cached_pid=""
display=""
user_xauthority=""

## FUNCTIONS

# true only if the LightDM greeter is what's currently on screen (not a TTY)
lightdm_greeter_active() {
  local session
  session=$(loginctl show-seat seat0 -p ActiveSession --value)
  [ -n "$session" ] && [ "$(loginctl show-session "$session" -p Service --value)" = "lightdm-greeter" ]
}

# look up DISPLAY and XAUTHORITY from the window manager's environment
load_x_env() {
  local pid=$1 graphical_user user_home

  display=$(tr '\0' '\n' < "/proc/$pid/environ" | awk -F= '$1=="DISPLAY" {print $2}')
  user_xauthority=$(tr '\0' '\n' < "/proc/$pid/environ" | awk -F= '$1=="XAUTHORITY" {print $2}')

  if [ -z "$user_xauthority" ]; then
    graphical_user=$(stat -c '%U' "/proc/$pid")
    user_home=$(getent passwd "$graphical_user" | cut -d: -f6)
    user_xauthority="$user_home/.Xauthority"
  fi

  cached_pid=$pid
}

# sets idle_millis; returns non-zero if there is nothing to time
# (call directly, not in $(...), so the variables persist)
get_idle_millis() {
  local pid
  pid=$(pgrep -x awesome | head -n1)

  if [ -z "$pid" ]; then
    cached_pid=""

    if ! lightdm_greeter_active; then
      greeter_since=""
      return 1
    fi

    if [ -z "$greeter_since" ]; then
      echo "LightDM greeter active. Starting new login timeout"
      greeter_since=$EPOCHSECONDS
    fi
    idle_millis=$(( (EPOCHSECONDS - greeter_since) * 1000 ))
    return 0
  fi

  if [ -n "$greeter_since" ]; then
    echo "Graphical session begun. Killing login timeout"
    greeter_since=""
  fi

  [ "$pid" = "$cached_pid" ] || load_x_env "$pid"

  if ! idle_millis=$(DISPLAY=$display XAUTHORITY=$user_xauthority xprintidle 2>/dev/null); then
    echo "Failed to get idle millis from X session. DISPLAY was $display"
    return 1
  fi
}

sleep_inhibited() {
  systemd-inhibit --list --mode=block --what=sleep --no-legend --no-pager | grep -q .
}

suspend_system() {
  local charge_state
  charge_state=$(upower -i /org/freedesktop/UPower/devices/DisplayDevice | awk '/state/ {print $2}')

  case "$charge_state" in
    charging | pending-charge | fully-charged) systemctl suspend ;;
    *) systemctl suspend-then-hibernate ;;
  esac
}

## SCRIPT

trap 'echo "Shutting down idle watcher"; kill $! 2>/dev/null; exit 0' SIGTERM SIGINT

while true; do
  # run sleep in the background so signals are handled immediately
  sleep 60 &
  wait $!

  get_idle_millis || continue
  (( idle_millis / 60000 >= SLEEP_THRESHOLD_MINUTES )) || continue

  if sleep_inhibited; then
    echo "System is idle, but an active systemd inhibitor block was detected. Staying awake."
    continue
  fi

  echo "Caught lacking. Time to sleep"
  suspend_system
  greeter_since=""   # fresh timeout after waking
done