#!/usr/bin/env bash
# Print the path of the package list for the current directory.
# The file does not have to exist.
# agent-box.sh and agent-box-manifest.sh both use this script to agree on the location.
#
# The path of the list contains the full path of the directory, for example:
#
#   /home/me/agents/foo -> ~/.config/agent-box/projects/home/me/agents/foo.scm
set -eu

# This is the full path with all symlinks resolved.
# It starts with a slash, so "projects$dir" below does not need another one.
dir="$(pwd -P)"
printf '%s\n' "$HOME/.config/agent-box/projects$dir.scm"
