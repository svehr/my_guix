#!/usr/bin/env bash
# This `UserPromptSubmit` hook regularly tells Claude to suggest `/reflect` in a long session.
# Claude Code adds the text that this script prints to Claude's context.

max_prompts=25
max_minutes=120
# The script tells Claude to suggest `/reflect` when `max_prompts` or `max_minutes` is reached.
# Claude can still omit the suggestion, and the script does not notice that.
#
# Claude Code also runs this hook for turns that it starts on its own.
# `max_prompts` can therefore be reached before the user has typed that many prompts.
#
# Both limits count from the latest of these events:
# - the first prompt of the session
# - the last `/reflect`
# - the last time the script told Claude to suggest `/reflect`

input=$(cat)
session_id=$(jq -r '.session_id' <<<"$input")
prompt_text=$(jq -r '.prompt' <<<"$input")

state_dir="${REFLECT_STATE_DIR:-$HOME/.claude/reflect-state}"
state_file="$state_dir/$session_id"
mkdir -p "$state_dir"

# State files of old sessions are no longer needed.
find "$state_dir" -type f -mtime +30 -delete

now=$(date +%s)
start=$now
prompts=0
if [[ -f "$state_file" ]]; then
  # Bash evaluates these values as arithmetic below, so a manipulated state file can run commands.
  # We accept this because a program that can write to this file can also add hooks to ~/.claude/settings.json.
  read -r start prompts _ <"$state_file"
fi

prompts=$((prompts + 1))
minutes=$(((now - start) / 60))

# Claude runs the skill if `/reflect` is the first word of any line of the prompt.
# In bash, `^` matches only the start of the whole prompt and not the start of each line.
if [[ "$prompt_text" =~ (^|$'\n')/(anthropic-skills:)?reflect([[:space:]]|$) ]]; then
  start=$now
  prompts=0
elif ((prompts >= max_prompts || minutes >= max_minutes)); then
  echo "This session had $prompts prompts in the last $minutes minutes without a /reflect."
  echo "Answer the prompt first. Then suggest in one short sentence that the user can run /reflect. Do not run it yourself."
  start=$now
  prompts=0
fi

echo "$start $prompts" >"$state_file"
