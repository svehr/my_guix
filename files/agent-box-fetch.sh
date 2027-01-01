#!/usr/bin/env bash
# Fetch the agent's commits, choose one of its branches and print the name of that branch.
# Run this script on the host, inside the original repository and not inside the clone:
#
#   agent-box-fetch.sh       use the branch with the most recent commit
#   agent-box-fetch.sh -i    select the branch with dmenu
#
# The branches of the clone get the name agent/<branch>.
# Like `git fetch`, this script does not change your local branches.
# Use agent-box-pull.sh for that.
#
# Only the name of the branch is printed to stdout because agent-box-pull.sh reads it from there.
#
# This script runs git in the clone only inside the sandbox.
# A plain `git fetch agent` would run `git upload-pack` in the clone on the host.
# That program tries to ignore dangerous settings in the git config of the clone.
# But the documentation of git says that some risk remains in an untrusted repository.
# This script therefore also blocks plain git commands that use the remote "agent".
set -eu -o pipefail

fail() {
  echo "agent-box-fetch.sh: $1" >&2
  exit 1
}

usage() {
  echo "usage: agent-box-fetch.sh [-i]" >&2
  exit 1
}

interactive=false
while getopts "i" option; do
  case "$option" in
    i) interactive=true ;;
    *) usage ;;
  esac
done
if [ "$OPTIND" -le $# ]; then
  usage
fi

if ! command -v agent-box.sh > /dev/null; then
  fail "agent-box.sh not found in PATH"
fi

# Running git in the clones on the host is not safe, see agent-box-git.sh.
agents="$(realpath -m -- "$HOME/agents")"
if [[ "$(pwd -P)/" == "$agents/"* ]]; then
  fail "run this in your own repository, not in $agents"
fi

if ! clone="$(git remote get-url agent)"; then
  fail "no remote \"agent\", create a clone with agent-box-clone.sh first"
fi
if [ ! -d "$clone" ]; then
  fail "the clone does not exist: $clone"
fi

# The path in the sandbox does not contain any symlinks.
clone="$(realpath -- "$clone")"

# The sandbox is started in directory `$clone` and can thus access everything in that directory.
if [[ "$clone" != "$agents/"* ]]; then
  fail "the clone is not inside $agents: $clone"
fi

# This blocks plain git commands for the remote "agent", see agent-box-clone.sh.
# That script sets the same options when it creates the clone.
# We restore them here in case the git config was changed since then.
git config remote.agent.uploadpack 'echo "Blocked because git would run in the clone outside of the sandbox, use agent-box-pull.sh or agent-box-fetch.sh instead" >&2; false'
git config remote.agent.receivepack 'echo "Blocked because git would run in the clone outside of the sandbox, use agent-box-update.sh instead" >&2; false'
git config remote.agent.skipFetchAll true

# `git fetch` runs this command to send the commits, and adds the path of the clone at the end.
upload_cmd="cd ${clone@Q} \
  && agent-box.sh git upload-pack"

# Without `--prune`, the list would contain branches that the agent has deleted.
git fetch --prune --upload-pack="$upload_cmd" "$clone" "+refs/heads/*:refs/remotes/agent/*"

# Each line contains the name of a branch and the age of its last commit.
# The newest commit comes first.
# HEAD is left out because it only points to another branch.
branches="$(
  git for-each-ref --sort=-committerdate --exclude=refs/remotes/agent/HEAD \
    --format='%(refname:lstrip=3) (%(committerdate:relative))' refs/remotes/agent
)"
if [ -z "$branches" ]; then
  fail "the clone has no branches"
fi

if [ "$interactive" = true ]; then
  if ! line="$(dmenu -i -l 20 -p "Branch:" <<< "$branches")"; then
    fail "no branch selected"
  fi
else
  line="${branches%%$'\n'*}"
fi

# The name of a branch cannot contain a space.
branch="${line%% *}"

# dmenu also returns text that is not in the list.
if ! git show-ref --verify --quiet "refs/remotes/agent/$branch"; then
  fail "the clone has no branch \"$branch\""
fi

printf '%s\n' "$branch"
