# shellcheck shell=sh

export XDG_CONFIG_HOME="${HOME}/.config"
export XDG_CACHE_HOME="${HOME}/.cache"
export XDG_DATA_HOME="${HOME}/.local/share"
export XDG_STATE_HOME="${HOME}/.local/state"

export EDITOR="hx"
export VISUAL="zed --wait"
export MANPAGER="sh -c 'col --no-backspaces --spaces | bat --language man -p'"

# Ensure ~/.local/bin is ahead of system and Homebrew paths
case ":${PATH}:" in
  *":${HOME}/.local/bin:"*) ;;
  *) export PATH="${HOME}/.local/bin:${PATH}" ;;
esac
