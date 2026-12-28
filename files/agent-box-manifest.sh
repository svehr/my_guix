#!/usr/bin/env bash
# Create the package list that agent-box.sh uses for the current directory.
# Run this script on the host, in the project directory:
#
#   agent-box-manifest.sh python node gcc:lib
set -eu

if ! command -v agent-box-manifest-path.sh > /dev/null; then
  echo "agent-box-manifest.sh: agent-box-manifest-path.sh not found in PATH" >&2
  exit 1
fi

if [ $# -eq 0 ]; then
  echo "usage: agent-box-manifest.sh PACKAGE..." >&2
  exit 1
fi

# The names are written into a Scheme file that Guix evaluates.
# We therefore accept only characters that cannot end the string and add code.
# The forms name@version and name:output are allowed.
for package in "$@"; do
  if [[ ! "$package" =~ ^[A-Za-z0-9][A-Za-z0-9@:._+-]*$ ]]; then
    echo "agent-box-manifest.sh: not a package name: $package" >&2
    exit 1
  fi
done

file="$(agent-box-manifest-path.sh)"

if [ -e "$file" ]; then
  echo "agent-box-manifest.sh: already exists, edit it instead: $file" >&2
  exit 1
fi

mkdir -p "$(dirname "$file")"
{
  echo "(specifications->manifest"
  echo " (list"
  printf '  "%s"\n' "$@"
  echo " ))"
} > "$file"

echo "Created $file"
