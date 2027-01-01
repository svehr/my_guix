#!/usr/bin/env bash
# Add the agent's commits to your current branch and update the agent clone.
# Run this script on the host, inside the original repository and not inside the clone:
#
#   agent-box-pull.sh       use the branch with the most recent commit
#   agent-box-pull.sh -i    select the branch with dmenu
#   agent-box-pull.sh -f    replace your current branch if the branches have diverged
#
# If your current branch tracks a branch of the agent, the script always uses that branch.
# `git switch BRANCH` usually creates such a branch after you have run agent-box-fetch.sh.
#
# The script shows the commits and asks for confirmation before it changes your branch.
# Without `-f`, it only fast-forwards your branch, so your own commits are never lost.
#
# The clone is also updated if your branch cannot be changed.
# The agent can then rebase its branch onto your newest commits.
set -eu -o pipefail

fail() {
  echo "agent-box-pull.sh: $1" >&2
  exit 1
}

# The clone gets your newest commits, so that the agent can rebase its branch onto them.
fail_with_update() {
  # We are failing anyway.
  # Without `|| true`, `set -e` would end the script here if agent-box-update.sh fails.
  # You would then not see the message below.
  agent-box-update.sh || true
  fail "$1"
}

usage() {
  echo "usage: agent-box-pull.sh [-f] [-i]" >&2
  exit 1
}

# `read` fails if there is no input, for example after Ctrl-D.
confirm() {
  local answer
  read -r -p "$1 [y/N] " answer || answer=""
  # We fail if the answer is no, so that commands after this script do not run.
  # For example, `agent-box-pull.sh && git push` must not push in this case.
  if [[ "$answer" != [yY] ]]; then
    fail "nothing was changed"
  fi
}

# Print a title and the newest commits of a range such as "HEAD..agent/master".
show_commits() {
  local range="$1" title="$2"
  local max=5
  local count

  echo "$title"
  # Without `--no-pager`, git can open a pager such as `less` for a long list.
  # You would have to close the pager before you see the question.
  git --no-pager log --oneline --max-count="$max" "$range"

  # This prints only the number of commits in the range.
  count="$(git rev-list --count "$range")"
  if [ "$count" -gt "$max" ]; then
    echo "... and $((count - max)) older commits, show all with: git log --oneline $range"
  fi
}

force=false
interactive=false
fetch_options=()
while getopts "fi" option; do
  case "$option" in
    f) force=true ;;
    i)
      interactive=true
      fetch_options+=(-i)
      ;;
    *) usage ;;
  esac
done
if [ "$OPTIND" -le $# ]; then
  usage
fi

# agent-box-fetch.sh refuses to run in a clone.
# It must therefore run before any other git command, also before we check the current branch.
branch="$(agent-box-fetch.sh "${fetch_options[@]}")"

if ! current="$(git symbolic-ref --quiet HEAD)"; then
  fail "you are not on a branch, switch to the branch that should get the commits"
fi

# This is empty if the current branch does not track another branch.
upstream="$(git for-each-ref --format='%(upstream)' "$current")"
current="${current#refs/heads/}"

if [[ "$upstream" == refs/remotes/agent/* ]]; then
  branch="${upstream#refs/remotes/agent/}"
  if [ "$interactive" = true ]; then
    fail "-i is not possible because your branch $current tracks agent/$branch"
  fi
  if ! git show-ref --verify --quiet "$upstream"; then
    fail "your branch $current tracks agent/$branch, which no longer exists in the clone"
  fi
fi
theirs="refs/remotes/agent/$branch"

if git merge-base --is-ancestor "$theirs" HEAD; then
  echo "Your branch $current already has all commits of agent/$branch"
  agent-box-update.sh
  exit 0
fi

if git merge-base --is-ancestor HEAD "$theirs"; then
  echo "Your branch:  $current ($(git log -1 --format='%h %s'))"
  show_commits "HEAD..$theirs" "New commits from agent/$branch:"
  confirm "Fast-forward $current to agent/$branch?"
  change=(git merge --ff-only "$theirs")
else
  echo "Your branch $current and agent/$branch have diverged."
  show_commits "$theirs..HEAD" "Commits that are only in your branch $current:"
  show_commits "HEAD..$theirs" "Commits that are only in agent/$branch:"
  if [ "$force" = false ]; then
    fail_with_update "your branch $current was not changed because it and agent/$branch have diverged
Keep your commits:       ask the agent to rebase $branch onto local-origin/$current
Replace your branch:     run this script again with -f"
  fi
  confirm "Replace $current with agent/$branch and lose the commits that are only in $current?"
  # `--keep` stops instead of overwriting uncommitted changes.
  change=(git reset --keep "$theirs")
fi

# This can still fail, for example if it would overwrite uncommitted changes.
if ! "${change[@]}"; then
  fail_with_update "your branch $current was not changed, see the message of git above"
fi

agent-box-update.sh
