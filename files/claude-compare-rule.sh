#!/usr/bin/env bash
# Test how a rule changes the answers of Claude Code.
# Run this script inside the sandbox.
# It answers each question three times without the rule and three times with it.
# Every run uses the effort level `medium` and can search the web and open web pages.
#
# Usage: claude-compare-rule.sh <questions-file> <rule-file> [<output-directory>]
#
# - <questions-file>: contains one question per line.
# - <rule-file>: contains the rule, which is added to the end of the system prompt.
# - <output-directory>: receives the results and must be empty or missing.
#   The default is `out-<date>-<time>`, for example `out-2026.12.31-15.20.05`.
#
# All runs also read the usual instructions, such as /etc/claude-code/CLAUDE.md.
# If the rule is already there, the runs without the rule follow it too.
#
# The script saves these files in the output directory, here for the second run of the first question:
#
#   rule.txt             -> the rule
#   q1.txt               -> the question
#   q1-2-without.md      -> the answer without the rule
#   q1-2-without.jsonl   -> the complete log of the run without the rule
#   q1-2-with.md         -> the answer with the rule
#   q1-2-with.jsonl      -> the complete log of the run with the rule
#
# If a run fails, the script continues with the next one.
# It then creates an empty file such as `q1-2-with.failed.md` instead of `q1-2-with.md`.
set -eu

fail() {
  echo "claude-compare-rule.sh: $1" >&2
  exit 1
}

if (($# < 2 || $# > 3)); then
  echo "Usage: claude-compare-rule.sh <questions-file> <rule-file> [<output-directory>]" >&2
  exit 1
fi

if ! command -v claude > /dev/null; then
  fail "Claude Code is not installed, run sandbox-install-claude.sh first"
fi

questions_file=$1
rule_file=$2
output_dir=${3:-out-$(date +%Y.%m.%d-%H.%M.%S)}

for file in "$questions_file" "$rule_file"; do
  if [[ ! -f "$file" || ! -r "$file" ]]; then
    fail "cannot read file: $file"
  fi
done

# Results of an earlier run could belong to a different rule or to different questions.
mkdir -p "$output_dir"
if [[ -n "$(ls -A "$output_dir")" ]]; then
  fail "output directory is not empty: $output_dir"
fi
cp "$rule_file" "$output_dir/rule.txt"

# Ctrl-C sends the signal SIGINT to this script and to `claude`.
# `claude` handles SIGINT itself and is not killed by it.
# Bash then assumes that Ctrl-C was only meant for `claude` and would continue with the next run.
# This trap ends the whole script instead, with the usual exit status after Ctrl-C.
trap 'exit 130' INT

n=0
# `read` fails for a last line that does not end with a line break, but still sets `question`.
while IFS= read -r question || [[ -n "$question" ]]; do
  if [[ -z "$question" ]]; then
    continue
  fi
  n=$((n + 1))
  question_file="$output_dir/q$n.txt"
  printf '%s\n' "$question" > "$question_file"
  for run in 1 2 3; do
    for variant in without with; do
      rule_options=()
      if [[ "$variant" == with ]]; then
        rule_options=(--append-system-prompt-file "$output_dir/rule.txt")
      fi
      answer="$output_dir/q$n-$run-$variant"
      # The log shows whether the run failed, so the exit status is not needed.
      claude -p --effort medium --allowedTools "WebSearch,WebFetch" \
        --output-format stream-json --verbose "${rule_options[@]}" \
        < "$question_file" > "$answer.jsonl" || true
      # The log of an aborted run has no result, or a result with an error.
      if ! jq -e -s 'any(.type == "result" and .is_error == false)' "$answer.jsonl" > /dev/null; then
        touch "$answer.failed.md"
        echo "$answer: failed, see $answer.jsonl" >&2
        continue
      fi
      jq -r 'select(.type == "result") | .result' "$answer.jsonl" > "$answer.md"
      opened=$(jq -r 'select(.type == "assistant") | .message.content[] | select(.type == "tool_use" and .name == "WebFetch") | .input.url' "$answer.jsonl" | sort -u | wc -l)
      cost=$(jq -r 'select(.type == "result") | .total_cost_usd' "$answer.jsonl" | tail -1)
      echo "$answer: $opened pages opened, \$$cost"
    done
  done
done < "$questions_file"
