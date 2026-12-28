#!/usr/bin/env bash
# sandbox-install-crit.sh
#
# Run inside the sandbox. Installs what is missing:
# - Crit: https://github.com/tomasz-tomczyk/crit
# - Crit plugin for Claude Code (skipped if Claude Code is not installed)
set -eu

fail() {
  echo "sandbox-install-crit.sh: $1" >&2
  exit 1
}

if [ "$HOME" != /home/agent ]; then
  fail "this must be run inside the sandbox"
fi

if command -v crit > /dev/null; then
  echo "Crit is already installed."
else
  url=https://github.com/tomasz-tomczyk/crit/releases/latest/download
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/crit" "$url/crit-linux-amd64"
  curl -fsSL -o "$tmp/checksums.txt" "$url/checksums.txt"

  expected="$(grep ' crit-linux-amd64$' "$tmp/checksums.txt" | cut -d ' ' -f 1)"
  actual="$(sha256sum "$tmp/crit" | cut -d ' ' -f 1)"
  if [ "$actual" != "$expected" ]; then
    fail "wrong checksum for Crit, not installed (expected: $expected, actual: $actual)"
  fi

  mkdir -p "$HOME/.local/bin"
  install -m 755 "$tmp/crit" "$HOME/.local/bin/crit"
  echo "Installed Crit."
fi

# - no_open: don't try to open a browser, there is none in the sandbox
# - no_update_check: don't look for a new version at every start
# - share_targets: websites that a review can be uploaded to. The empty list
#   turns sharing off. Without this setting, Crit offers its public site crit.md.
config="$HOME/.crit.config.json"
if [ ! -e "$config" ]; then
  cat > "$config" <<'EOF'
{
  "port": 7777,
  "no_open": true,
  "no_update_check": true,
  "share_targets": []
}
EOF
  echo "Created $config."
fi

if ! command -v claude > /dev/null; then
  echo "Claude Code is not installed, skipped the Crit plugin."
  echo "Run this script again after sandbox-install-claude.sh."
  exit 0
fi

plugins="$(claude plugin list)"
if [[ "$plugins" == *crit@crit* ]]; then
  echo "The Crit plugin is already installed."
else
  marketplaces="$(claude plugin marketplace list)"
  if [[ "$marketplaces" != *tomasz-tomczyk/crit* ]]; then
    claude plugin marketplace add tomasz-tomczyk/crit
  fi
  claude plugin install crit@crit
  echo "Installed the Crit plugin. Restart Claude to use it."
fi
