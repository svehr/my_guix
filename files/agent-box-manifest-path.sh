#!/usr/bin/env bash
# Print the path of the package list for the current directory.
# The file does not have to exist. Used by agent-box.sh and
# agent-box-manifest.sh, so that both always agree on the location.
#
#   /home/me/agents/foo -> ~/.config/agent-box/projects/home/me/agents/foo.scm
set -eu

dir="$(pwd -P)"  # full path, symlinks resolved; starts with a slash
printf '%s\n' "$HOME/.config/agent-box/projects$dir.scm"
