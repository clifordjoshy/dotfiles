#!/bin/sh

export PATH="$HOME/.local/bin:$PATH"

# fixkeyboard

# export QT_QPA_PLATFORMTHEME="qt5ct"
export EDITOR="vim"
export VISUAL="vim"
export TERMINAL="alacritty"
export BROWSER="brave"
export GTK_THEME="Catppuccin-Mocha"
export DIFFPROG="meld"

# ~/ Clean-up:
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export VIMINIT="source ~/.config/vim/vimrc"
export LESSHISTFILE="-"
export PYTHON_HISTORY="$XDG_STATE_HOME/python_history"
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"
export WGETRC="${XDG_CONFIG_HOME:-$HOME/.config}/wget/wgetrc"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export ANDROID_HOME="$XDG_DATA_HOME/android/sdk"
export ANDROID_USER_HOME="$XDG_DATA_HOME/android/user"
#export ZDOTDIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
#export WINEPREFIX="${XDG_DATA_HOME:-$HOME/.local/share}/wineprefixes/default"
export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"
export DOTNET_CLI_HOME="$XDG_DATA_HOME/dotnet"
export GOPATH="${XDG_DATA_HOME:-$HOME/.local/share}/go"
export HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/history"

#xinput disable $(xinput list | grep -Eio '(touchpad|glidepoint)\s*id\=[0-9]{1,2}' | grep -Eo '[0-9]{1,2}')

