## agent-box

### Files

#### Main Scripts

- `agent-box.sh`
  - Start the actual sandbox
  - Should only be used in `~/agents` directory
- `agent-box-clone.sh`
  - Clone a project to the `~/agents` directory
  - Add remote `agent` pointing to the clone in the `~/agents` directory
  - In the clone the local remote is called `local-origin`
- `agent-box-update.sh`
  - Update the agent clone
- `agent-box-manifest.sh`
  - Add some packages to the sandbox

#### Helpers

- `agent-box-base.scm`
  - Base "manifest" (i.e. packages available in the sandbox)
- `agent-box-git.sh`
  - `git` wrapper that prevents being run from `~/agents` directory
  - It only considers the PWD and does not try to parse the options to git (e.g. `-C`)
- `agent-box-manifest-path.sh`
  - Returns the path to the project specific manifest file

### How-To

#### Clone & sandbox a git repository
```sh
cd PATH/TO/SOME/PROJECT
agent-box-clone.sh
cd ~/agents/PROJECT
agent-box-manifest.sh package1 package2 package3
agent-box.sh
# Install some packages if necessary (npm should be set up already for global installtion by `agent-box.sh`)
npm install --global pnpm
npm install -g --allow-scripts=pnpm
```

#### Work on the sandboxed clone

```sh
cd ~/agents/PROJECT
agent-box.sh claude
# ... do some stuff
# commit the changes to BRANCH
```

#### Fetch changes from the clone
```sh
cd PATH/TO/SOME/PROJECT
git fetch agent BRANCH
```

#### Update the clone
```sh
cd PATH/TO/SOME/PROJECT
agent-box-update.sh
```
