#!/usr/bin/env bash
# Run git, but refuse to do so inside the "agents directory".
# The agent can change the git config and hooks of its clones, and git
# would run the programs named there on the host.
#
# This checks only the current directory.
# It does not look at options such as "git -C DIR".
set -eu

agents="$(realpath -m -- "$HOME/agents")"
if [[ "$(pwd -P)/" == "$agents/"* ]]; then
  echo "agent-box-git.sh: refusing to run git in $agents" >&2
  exit 128
fi

exec git "$@"