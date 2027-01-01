# Sandbox

You run in a sandbox that can access only the current project and its own home directory.
The project is a clone of my repository on the host.

- Never push to any remote. Do not try it even if the remote is reachable over the network.
- I get your commits from the clone with `agent-box-pull.sh`, so a local commit is all you need to do.
- On the host, the clone is the remote `agent` of my repository.
  Plain `git fetch`, `git pull` and `git push` are blocked for this remote because they would run git in the clone outside of the sandbox.
  Suggest `agent-box-pull.sh`, `agent-box-fetch.sh` or `agent-box-update.sh` instead.
- Do not fetch from `local-origin` because it is not reachable.
  I run `agent-box-update.sh` on the host to update the remote branches, such as `local-origin/master`.
  If they look outdated, ask me to run it.
- If a program is missing, ask me to add its package to the package list of this project.
  On the host, `agent-box-manifest.sh` creates this list and `agent-box-manifest-path.sh` prints its path.
