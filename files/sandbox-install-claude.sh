#!/usr/bin/env bash
# sandbox-install-claude.sh
#
# Run inside the sandbox. Installs if missing:
# - Claude Code: https://code.claude.com/docs/en/setup
set -eu

fail() {
  echo "sandbox-install-claude.sh: $1" >&2
  exit 1
}

if [ "$HOME" != /home/agent ]; then
  fail "this must be run inside the sandbox"
fi

if command -v claude > /dev/null; then
  echo "Claude Code is already installed."
  exit 0
fi

# Download the installer completely before running it.
tmp="$(mktemp -d)"
curl -fsSL -o "$tmp/install.sh" https://claude.ai/install.sh
bash "$tmp/install.sh"

echo "Installed Claude Code. Run \"claude\" to log in."
