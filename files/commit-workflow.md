# Commit workflow

- Commit new work on a new branch, unless I say otherwise or we are continuing the work of an existing branch.
  Name the branch after the change, for example `agent-box-compare-rule`.
- Do not commit before I have approved both the commit message and the diff in `crit`.
  Open both reviews at the same time.
- When we change an existing commit, keep one Crit review open until the commit is amended.
  - You can start it with `--base-branch` (and not with `--range`) to also show uncommitted changes.
  - If the commit is not the last one, you can use an interactive rebase that pauses at that commit and start the review there.
    Warn me before you start a rebase: it changes the hashes of that commit and all later ones.
    If they are already pushed, I need a force push.
