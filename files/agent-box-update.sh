#!/usr/bin/env bash
# Send the branches of the current repository to its agent clone.
# The agent clone is the one that agent-box-clone.sh created from this repository.
# Run this script on the host, inside the original repository and not inside the clone.
#
# The branches get these names in the clone:
#
#   <remote>/<branch>    -> <remote>/<branch>
#     - all remotes except "agent", which is the clone itself
#   local <branch>       -> local-origin/<branch>
#
# Remote branches that no longer exist in the original repository are removed from the clone.
# The clone's own branches and files do not change.
#
# We send only the commits that the clone does not have yet (by using `git push`).
# This script runs git in the clone only inside the sandbox.
# The agent can change the git config of the clone, which can make git run any program.
# Running git in the clone on the host would therefore not be safe.
set -eu

fail() {
  echo "agent-box-update.sh: $1" >&2
  exit 1
}

if ! command -v agent-box.sh > /dev/null; then
  fail "agent-box.sh not found in PATH"
fi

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

# `git push` runs this command to receive the branches, and adds the path of the clone at the end.
# The HEAD of local-origin is hidden via `receive.hideRefs` because `--prune` would delete it.
receive_cmd="cd ${clone@Q} \
  && agent-box.sh git -c receive.hideRefs=refs/remotes/local-origin/HEAD receive-pack"

# We call `git push` with the following options:
# - `-c push.negotiate=false` stops git from also starting `git upload-pack` in the clone.
#   That program would run on the host and not in the sandbox.
# - `--force` also updates branches that were amended or rebased.
# - `--no-verify` skips the pre-push hook, which is meant for real remotes.
# - `--no-follow-tags` sends only branches, even if the git config asks for tags.
# - `--recurse-submodules=no` never pushes submodules, even if the git config asks for it.
#
# The refs that match a refspec with "^" are not pushed to the clone:
# - the branches of the remote "agent", because they come from the clone.
# - the HEAD of each remote, because it only points to another branch.
git -c push.negotiate=false push \
  --prune --force --no-verify --no-follow-tags --recurse-submodules=no \
  --receive-pack="$receive_cmd" "$clone" \
  "refs/remotes/*:refs/remotes/*" \
  "refs/heads/*:refs/remotes/local-origin/*" \
  "^refs/remotes/agent/*" \
  "^refs/remotes/*/HEAD"

echo "Updated the remote branches and local-origin/* in $clone"
