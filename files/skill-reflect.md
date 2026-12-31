---
name: reflect
description: Reviews how the user and Claude worked together in this session, to improve the user's instructions for Claude, the user's habits and how both of them work. Use only when the user asks to reflect or asks for feedback on how they work with Claude.
---

Review how the user and Claude worked together in this session.
Do not review the work itself, for example the code.
The goal is to improve the user's instructions for Claude, the user's habits and how both of them work.

## Step 1: Ask the user

Ask the user in one short message what worked well, what did not, and whether anything surprised them.
Say that they can answer "skip", then wait for the answer.
Leave out this step if the user already gave this feedback together with the request to reflect.

## Step 2: Review the session

Cover:

- The user: what slowed the work down or made the result worse, for example a requirement that the user gave late. Also what the user did that helped.
- Claude: where Claude misunderstood the user, wasted the user's time or broke one of the user's instructions, including mistakes that the user did not mention. Also what Claude did that worked well.

How to choose the points:

- Go through the whole session and collect all points before you choose.
- Give at most five points in total for the user and Claude together, with the most useful one first. A point can be something to improve or something to keep.
- Support each point with a specific moment from this session, and say what to do differently or what to keep.
- Say that something worked well only if the session or the user's answer shows it.
- Name the points that you left out in one short line.
- If you have nothing useful to say, say that. Do not invent points.
- Say if you can no longer see parts of the session, for example because it was compacted.

## Step 3: Suggest changes

The user's instructions for Claude are one text with two sections:

- `# Communication`: rules for how Claude replies to the user.
- `# Habits that I want to learn`: habits of the user that Claude reminds the user of.

The user keeps the same text in two places: an instruction file of Claude Code and the instructions in the settings of claude.ai.
If the text is not in your context, ask the user to paste it.

Suggest what to add, change, combine or delete in both sections.

How to suggest changes:

- If something worked well and is not covered yet, suggest an instruction or a habit that keeps it.
- Change or combine existing entries where possible, instead of adding new ones.
- Start a suggestion with "Unsure:" if it is based on something that happened only once or if you do not know whether it would help.
- If a change would make Claude less willing to disagree with the user, point that out.
- If it is unclear whether a new rule changes Claude's answers and `claude-compare-rule.sh` is installed, suggest testing the rule with it. Suggest the questions too. Do not run the script before the user approves it because one question can be costly since we run it several times.
- Show each change as a diff. Do not change or save anything before the user approves it.

After the user approved changes:

1. In Claude Code, find the file that contains the text and update it. If you cannot write to the file or it is generated from another file, tell the user what to change and where.
2. Show the complete new text in one code block, so that the user can copy it.
3. Tell the user which of the two places they still have to update.
