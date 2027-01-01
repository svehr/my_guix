#!/usr/bin/env bash
# Create a separate clone of the current repository for the agent.
# The clone is added as the remote "agent", so that you can fetch the agent's commits.
# Run this script on the host, inside the repository that you want to clone:
#
#   agent-box-clone.sh          clone to ~/agents/<name of the repository>
#   agent-box-clone.sh NAME     clone to ~/agents/NAME
set -eu

fail() {
  echo "agent-box-clone.sh: $1" >&2
  exit 1
}

if ! command -v agent-box-other-path.sh > /dev/null; then
  fail "agent-box-other-path.sh not found in PATH"
fi

agents="$HOME/agents"
mkdir -p "$agents"

# Repositories in ~/agents are clones that the agent can change.
# Running git in them on the host is not safe, see agent-box-git.sh.
if [[ "$(pwd -P)/" == "$(cd "$agents" && pwd -P)/"* ]]; then
  fail "run this in your own repository, not in $agents"
fi

if ! root="$(git rev-parse --show-toplevel)"; then
  fail "not inside a git repository"
fi

name="${1:-$(basename "$root")}"
# The target must stay inside ~/agents.
# A name may start with one dot, for example ".dotfiles", but not with two dots.
# The name ".." would be the parent directory of ~/agents.
# Other names that start with two dots are harmless, but rejecting all of them is simpler.
if [[ "$name" == */* || "$name" == . || "$name" == ..* ]]; then
  fail "not a valid name (must not contain a slash, be \".\" or start with \"..\"): $name"
fi
target="$agents/$name"

# The target could still be a symlink that points outside of ~/agents.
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

# We call `git clone` with the following options:
# - `--no-hardlinks` keeps the files of the two repositories separate.
#   Without `--no-hardlinks`, both repositories would share files on disk.
#   The agent could then damage the original repository.
# - `--origin local-origin` sets the name of the remote for the original repository.
#   The name "origin" stays free for the "origin" remote of the original repository.
git clone --no-hardlinks --origin local-origin -- "$root" "$target"

if [ -z "$remote" ]; then
  git remote add agent "$target"
fi

# This blocks plain `git fetch`, `git pull` and `git push` for the remote "agent":
# - `git fetch` and `git pull` would run `git upload-pack` in the clone on the host.
# - `git push` would run `git receive-pack` in the clone on the host.
#   That program also runs the hooks of the clone, which the agent can change.
#
# `skipFetchAll` is needed because `git fetch --all` would otherwise fail.
# agent-box-fetch.sh sets the same options again, so change them in both scripts.
git config remote.agent.uploadpack 'echo "Blocked because git would run in the clone outside of the sandbox, use agent-box-pull.sh or agent-box-fetch.sh instead" >&2; false'
git config remote.agent.receivepack 'echo "Blocked because git would run in the clone outside of the sandbox, use agent-box-update.sh instead" >&2; false'
git config remote.agent.skipFetchAll true

# This saves the path of this repository, so that `agent-box-cd` works in the clone.
agent-box-other-path.sh > /dev/null

echo "Created $target"
echo "Get the agent's commits with: agent-box-pull.sh"
