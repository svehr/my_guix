#!/usr/bin/env bash
# Run git, but refuse to do so inside ~/agents.
# The agent can change the git config and the hooks of its clones.
# Git would run the programs named there on the host, outside of the sandbox.
#
# This script checks only the current directory.
# It does not check options such as "git -C DIR".
set -eu

agents="$(realpath -m -- "$HOME/agents")"
if [[ "$(pwd -P)/" == "$agents/"* ]]; then
  echo "agent-box-git.sh: refusing to run git in $agents" >&2
  exit 128
fi

exec git "$@"