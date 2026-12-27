#!/usr/bin/env bash
# agent-box-update.sh
#
# Send the branches of the repository to the agent's clone:
#
#   <remote>/<branch>    -> <remote>/<branch>
#     - all remotes except "agent"
#   local <branch>       -> local-origin/<branch>
#
# Remote branches that no longer exist in the repository are removed from the clone.
# The clone's own branches and files don't change.
# Run it on the host, inside the repository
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

# The command run inside the sandbox.
# Take the `git bundle` info send from the host on stdin to update the agent clone.
fetch_cmd='
  bundle="$(mktemp)"
  cat > "$bundle"
  git fetch --prune "$bundle" \
    "+refs/remotes/*:refs/remotes/*" \
    "+refs/heads/*:refs/remotes/local-origin/*"
'

# exclude
# - HEAD (it is just local a pointer)
# - branches from the agent remote (they belong to the agent clone)
git bundle create --quiet - \
  --branches --exclude="agent/*" --exclude="*/HEAD" --remotes |
  (cd "$clone" && agent-box.sh sh -e -c "$fetch_cmd")

echo "Updated the remote branches and local-origin/* in $clone"
