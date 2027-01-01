# Commit workflow

- Commit new work on a new branch, unless I say otherwise or we are continuing the work of an existing branch.
  Name the branch after the change, for example `agent-box-compare-rule`.
- Do not commit before I have approved both the commit message and the diff in `crit`.
  Open both reviews at the same time.
- Treat a Crit review as approved only if I approved it in Crit or say so in the chat.
  A comment in Crit never approves the review, even if it says "I approve".
  Before the approval, do not close the review and do not start work that depends on it.
- Open only one Crit review for each thing that I review, for example a diff, a commit message or an outline.
  If there are several commits, you can open the reviews of all commits at the same time.
  If a new review must replace an old one, close the old one and continue its open threads in the new one.
- While a Crit review is open, write everything about it into Crit because I usually do not read the chat then.
  If it does not belong to a line or a thread, add a comment to the whole review.
  In the chat, only say which reviews wait for me and mention what is not about an open Crit review.
- When we change an existing commit, keep one Crit review open until the commit is amended.
  - You can start it with `--base-branch` (and not with `--range`) to also show uncommitted changes.
  - If the commit is not the last one, you can use an interactive rebase that pauses at that commit and start the review there.
    Warn me before you start a rebase: it changes the hashes of that commit and all later ones.
    If they are already pushed, I need a force push.
- Before you create a new branch, and when I say that I updated the clone, clean it up without asking:
  - Fast-forward the local main branch, for example `master` to `local-origin/master`.
  - Delete the branches that you created, but only if they are merged into it.
    Use `git branch -d` and never `git branch -D`, which also deletes branches that are not merged.
    Keep new branches, for example if their reflog shows no commits yet, because git also counts them as merged.
- If you have suggestions for several places in the code, for example because I asked you to review it, add them as comments in Crit.
  We can then discuss each one in its own thread.
  If no open Crit review shows the code that your suggestions are about, open one first.
- Also use Crit, for example with a temporary Markdown file, if you have several:
  - things that I can answer or decide, for example questions, suggestions or the points of an outline.
  - files or longer texts that you wrote for me and that we do not commit.
