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
# This script runs git in the clone only inside the sandbox.
# The agent can change the git config of the clone, which can make git run any program.
# Running git in the clone on the host would therefore not be safe.
set -eu -o pipefail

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

# The following command runs inside the sandbox.
# It reads a git bundle from stdin to update the agent clone.
fetch_cmd='
  bundle="$(mktemp)"
  cat > "$bundle"
  git fetch --prune "$bundle" \
    "+refs/remotes/*:refs/remotes/*" \
    "+refs/heads/*:refs/remotes/local-origin/*"
'

# The bundle leaves out:
# - the branches of the remote "agent", because they come from the clone.
# - the HEAD of each remote, because it only points to another branch.
git bundle create --quiet - \
  --branches --exclude="agent/*" --exclude="*/HEAD" --remotes |
  (cd "$clone" && agent-box.sh sh -e -c "$fetch_cmd")

echo "Updated the remote branches and local-origin/* in $clone"
