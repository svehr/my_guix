#!/usr/bin/env bash
# Print the path of the agent clone if you are in your own repository, and the other way around.
# The function `agent-box-cd` from .bashrc changes to the printed directory.
# Run this script on the host.
#
# This directory contains one symlink for each clone, which is used for the way back:
#
#   ~/.local/share/agent-box/host-repositories/<name of the clone>    -> <your own repository>
#
# The git config of the clone also contains this path, but the agent can change that file.
# It could then lead you to a repository in which git runs programs of the agent.
# The sandbox cannot access the directory with the symlinks.
#
# The symlink is written whenever this script runs in your own repository.
# agent-box-clone.sh does this for a new clone.
# If you move your repository, run this script there once.
set -eu

fail() {
  echo "agent-box-other-path.sh: $1" >&2
  exit 1
}

links="$HOME/.local/share/agent-box/host-repositories"
agents="$(realpath -m -- "$HOME/agents")"
dir="$(pwd -P)"

if [[ "$dir/" == "$agents/"* ]]; then
  name="${dir#"$agents"}"
  name="${name#/}"
  name="${name%%/*}"
  if [ -z "$name" ]; then
    fail "cd into one of the clones in $agents first"
  fi

  if ! root="$(readlink -- "$links/$name")"; then
    fail "the original repository of $name is not known, run this once in that repository"
  fi
  if ! cd -- "$root"; then
    fail "the original repository of $name was moved or deleted, run this once in its new location"
  fi

  # The saved path is outdated if the clone now belongs to another repository.
  clone="$(git remote get-url agent 2> /dev/null || true)"
  if [ -z "$clone" ] || [ "$(realpath -m -- "$clone")" != "$agents/$name" ]; then
    fail "the remote \"agent\" of $root does not point to $agents/$name"
  fi

  printf '%s\n' "$root"
else
  if ! root="$(git rev-parse --show-toplevel)"; then
    fail "not inside a git repository"
  fi
  if ! clone="$(git remote get-url agent)"; then
    fail "no remote \"agent\", create a clone with agent-box-clone.sh first"
  fi
  if [ ! -d "$clone" ]; then
    fail "the clone does not exist: $clone"
  fi

  clone="$(realpath -- "$clone")"
  name="$(basename -- "$clone")"
  if [ "$clone" != "$agents/$name" ]; then
    fail "the clone is not directly inside $agents: $clone"
  fi

  mkdir -p "$links"
  ln -sfn -- "$root" "$links/$name"

  printf '%s\n' "$clone"
fi
