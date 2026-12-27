#!/usr/bin/env bash
# Create a separate clone of the current repository for the agent, and add it
# as the remote "agent", so that you can fetch the agent's commits.
# Run it on the host, inside your own repository:
#
#   agent-box-clone.sh          clone to ~/agents/<name of the repository>
#   agent-box-clone.sh NAME     clone to ~/agents/NAME
set -eu

fail() {
  echo "agent-box-clone.sh: $1" >&2
  exit 1
}

agents="$HOME/agents"
mkdir -p "$agents"

# You can not clone projects inside the "agents directory".
if [[ "$(pwd -P)/" == "$(cd "$agents" && pwd -P)/"* ]]; then
  fail "run this in your own repository, not in $agents"
fi

if ! root="$(git rev-parse --show-toplevel)"; then
  fail "not inside a git repository"
fi

name="${1:-$(basename "$root")}"
# Make sure that the target stays inside the "agents directory".
# One dot at the start is fine (.dotfiles), but not "." itself or "..".
if [[ "$name" == */* || "$name" == . || "$name" == ..* ]]; then
  fail "not a valid name (must not contain a slash, be \".\" or start with \"..\"): $name"
fi
target="$agents/$name"

# Check the resulting path as well, with ".." and symlinks resolved.
if [[ "$(realpath -m -- "$target")" != "$(realpath -m -- "$agents")/"* ]]; then
  fail "the target is not inside $agents: $target"
fi

if [ -e "$target" ]; then
  fail "already exists: $target"
fi

# An "agent" remote may be left over from an earlier clone at the same path.
remote="$(git remote get-url agent 2> /dev/null || true)"
if [ -n "$remote" ] && [ "$remote" != "$target" ]; then
  fail "the remote \"agent\" already points to $remote"
fi

if [ -n "$(git status --porcelain)" ]; then
  fail "there are uncommitted changes, commit or stash them first"
fi

# --no-hardlinks: otherwise both repositories would share the same files on
# disk, and the agent could damage yours.
# `--origin local-origin`: so that we can keep the same remote names in the clone
git clone --no-hardlinks --origin local-origin -- "$root" "$target"

if [ -z "$remote" ]; then
  git remote add agent "$target"
fi

echo "Created $target"
echo "Get the agent's commits with: git fetch agent"
