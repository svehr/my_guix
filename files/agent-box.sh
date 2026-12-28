#!/usr/bin/env bash
# Run a command in a sandbox, which is a Guix container.
# Of your files, the sandbox can access only the current directory.
# It has its own home directory, which is kept between runs and shared by all projects.
#
#   agent-box.sh                        start an interactive shell (`bash`)
#   agent-box.sh claude                 run an agent installed in the sandbox
#
# To add packages for a project, create a package list with agent-box-manifest.sh.
# agent-box-manifest-path.sh prints the path of that list.
set -eu

if ! command -v agent-box-manifest-path.sh > /dev/null; then
  echo "agent-box.sh: agent-box-manifest-path.sh not found in PATH" >&2
  exit 1
fi

conf="$HOME/.config/agent-box"
box="$HOME/.local/share/agent-box/home"
dir="$(pwd -P)"

# The sandbox can access everything in the current directory.
# In $HOME or one of its parents, that would include all your personal files.
home="$(cd "$HOME" && pwd -P)"
if [[ "$home/" == "${dir%/}/"* ]]; then
  echo "agent-box.sh: cd into a project directory first" >&2
  exit 1
fi

mkdir -p "$box"

cmd=("$@")
if [ $# -eq 0 ]; then
  cmd=(bash)
fi

# Every project gets the packages in ~/.config/agent-box/base.scm.
# A project can also have its own package list, which agent-box-manifest.sh creates.
# agent-box-manifest-path.sh prints the path of that list.
manifests=(-m "$conf/base.scm")
extra="$(agent-box-manifest-path.sh)"
if [ -f "$extra" ]; then
  manifests+=(-m "$extra")
fi

if [ ! -d "$conf/claude-config" ]; then
  echo "agent-box.sh: $conf/claude-config is not a directory" >&2
  exit 1
fi
# Guix Home installs this directory as a link to the store, and we mount the directory itself.
claude_config="$(readlink -f "$conf/claude-config")"

# This command runs in the sandbox:
# - It sets HOME and adds ~/.local/bin to PATH.
# - It sets up npm so that `npm install --global PACKAGE` works.
#   By default, npm would write to the Guix store, which is read-only.
#   We therefore use a directory in the sandbox home instead.
# - It runs the command that it gets as arguments.
#
# The single quotes are needed so that the variables are expanded only in the sandbox.
run_cmd='
  export HOME=/home/agent
  export PATH="$HOME/.local/bin:$PATH"

  mkdir -p "$HOME/.local/npm-global"
  export npm_config_prefix="$HOME/.local/npm-global"
  export PATH="$npm_config_prefix/bin:$PATH"

  exec "$@"
'

# We call `guix shell` with the following options:
# - `-C` runs the command in a container.
# - `-N` gives the container access to the network.
# - `-F` provides the usual directories such as /lib and /bin, which prebuilt programs need.
# - `--share` mounts the sandbox home at /home/agent and not at $HOME.
#   The project is usually inside $HOME, so one mount could hide the other.
# - `--expose` mounts the instructions and settings of Claude Code read-only at /etc/claude-code.
#   They are not in the manifest because `-F` would then create a link to them.
#   Claude Code shows a warning in /status if it reaches managed-settings.json through a link.
# - `--preserve` keeps the variables that tell programs what the terminal supports.
#
# The second "sh" is only a placeholder because `sh -c` uses this argument as $0.
exec guix shell -C -N -F \
  --share="$box=/home/agent" \
  --expose="$claude_config=/etc/claude-code" \
  --preserve='^(TERM|COLORTERM)$' \
  "${manifests[@]}" \
  -- sh -c "$run_cmd" sh "${cmd[@]}"
