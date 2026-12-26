#!/usr/bin/env bash
# Run a command (default: bash) in a Guix container that can see only
# the current directory and a separate, persistent sandbox home.
#
#   agent-box.sh                        interactive shell
#   agent-box.sh claude                 run an agent installed in the sandbox
#
# Extra packages for a project: create a list with agent-box-manifest.sh.
# agent-box-manifest-path.sh prints where that list is.
set -eu

if ! command -v agent-box-manifest-path.sh > /dev/null; then
  echo "agent-box.sh: agent-box-manifest-path.sh not found in PATH" >&2
  exit 1
fi

conf="$HOME/.config/agent-box"
box="$HOME/.local/share/agent-box/home"
dir="$(pwd -P)"

# Refuse to share $HOME itself or any parent of it.
home="$(cd "$HOME" && pwd -P)"
if [[ "$home/" == "${dir%/}/"* ]]; then
  echo "agent-box.sh: cd into a project directory first" >&2
  exit 1
fi

mkdir -p "$box"

# The command to run in the container; without arguments, a shell.
cmd=("$@")
if [ $# -eq 0 ]; then
  cmd=(bash)
fi

# Package lists: the common one, plus the project's own if it exists.
manifests=(-m "$conf/base.scm")
extra="$(agent-box-manifest-path.sh)"
if [ -f "$extra" ]; then
  manifests+=(-m "$extra")
fi

# The command to be run when starting the container
# - Set HOME and PATH environemnt variables
# - Set up npm for `npm install --global PACKAGE`
# - Run the command given as arguments (will basically be `sh $cmd`)
# (single quotes to only expand the variables when the command is run)
run_cmd='export HOME=/home/agent; export PATH="$HOME/.local/bin:$PATH"; mkdir -p "$HOME/.local/npm-global"; export npm_config_prefix="$HOME/.local/npm-global"; export PATH="$npm_config_prefix/bin:$PATH"; exec "$@"'

# -C container, -N network, -F normal /lib, /bin... for prebuilt binaries
# The sandbox home is mounted at /home/agent and not at $HOME, because the
# project is usually inside $HOME and the one mount could hide the other.
# The second "sh" is only a placeholder: it becomes $0 of run_cmd.
exec guix shell -C -N -F \
  --share="$box=/home/agent" \
  --preserve='^(TERM|COLORTERM)$' \
  "${manifests[@]}" \
  -- sh -c "$run_cmd" sh "${cmd[@]}"
