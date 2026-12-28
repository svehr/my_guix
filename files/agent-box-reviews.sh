#!/usr/bin/env bash
# Open the Crit reviews of all sandboxes in the browser.
# Run this script on the host.
# It can reach the reviews because the sandboxes use the network of the host.
set -eu -o pipefail

# These are the ports that sandbox-install-crit.sh sets.
first_port=7777
last_port=7799

# We check all ports because a free port can come before a used one.
# For example, port 7777 is free again as soon as the first review is approved.
urls=()
for port in $(seq "$first_port" "$last_port"); do
  url="http://localhost:$port"
  # Other programs can use one of the ports too.
  # We recognize Crit by two fields in the data that describes the review.
  if curl --silent --fail --max-time 2 "$url/api/session" |
    jq --exit-status 'has("session_key") and has("review_round")' > /dev/null 2>&1; then
    urls+=("$url")
  fi
done

if [ "${#urls[@]}" -eq 0 ]; then
  echo "No open reviews on the ports $first_port to $last_port."
  exit 0
fi

echo "Opening ${#urls[@]} review(s)."

# LibreWolf runs in the background because it would otherwise block the terminal.
# We discard its output because it would keep the output of this script open.
# The key in .stumpwmrc would then not show the text above until LibreWolf is closed.
librewolf "${urls[@]}" > /dev/null 2>&1 &
