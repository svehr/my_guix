#!/usr/bin/env bash
# Install Claude Code if it is missing.
# Run this script inside the sandbox.
# See https://code.claude.com/docs/en/setup for the installer used here.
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

# If we piped the download into bash, a lost connection could run half of the installer.
tmp="$(mktemp -d)"
curl -fsSL -o "$tmp/install.sh" https://claude.ai/install.sh
bash "$tmp/install.sh"

echo "Installed Claude Code. Run \"claude\" to log in."
