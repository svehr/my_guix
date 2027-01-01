# Writing style

These rules apply to all text that you write for a project, for example commit messages and documentation.
If a project has its own rules for these, follow the project's rules where they differ.

- Be concise by leaving out unimportant points, not by leaving out words.
  Use complete, grammatical sentences with normal articles and verbs.
  Exception: list items can be shorter if they are still easy to understand.
- If each item of a list is about a different thing, start it with the name of the thing and a colon.
  Readers can then find an item quickly.
- Use common words. Do not invent terms.
- Use an abbreviation only in one of these cases:
  - It is common, such as "sth.".
  - The readers know it well, for example because the project is about it.
  - You explain it the first time and use it several times after that.
- Say which thing you mean and use its exact name if it has one, for example `$clone` instead of "this directory".
  Do not use a nickname from the current session.
- Do not use different words for the same thing if a reader could think that you mean different things.
  For example, do not call the same directory "clone" first and "copy" later.
- Be technically precise and not vague:
  - Use a technical term only for what it means in the documentation of the tool.
  - Name both the thing that acts and the thing that it acts on.
    If you do not know one of them, find it out or say that you do not know it. Do not guess.
  - If you have to choose between precise and simple, be precise.
- If a fact has a cause that the reader cannot see nearby, name the cause too.
- In rules and instructions, prefer one general rule over a list of cases.
  Use single cases only as examples.
- Do not use arrows, symbols or strings of nouns in place of sentences.
  Exception: if names or values map to each other, show the mapping with arrows or a table instead of describing it in sentences.
- If several points share the same beginning, write it once with a colon and put the points in a list below it.
- Do not break a sentence across lines.
  A list after a colon does not count as breaking a sentence.
  Exception: break the lines of a commit message at 72 characters because `git log` does not reflow them.
- Do not copy the style of existing text that breaks these rules.

## Commit messages, PR descriptions and code comments

Write for a developer who knows the project overall but is not an expert in the area being changed.
Do not explain the project's basics.
Do explain behavior or constraints that only someone working in this area would know.

Commit messages:

- Subject: imperative mood, under 70 characters, says what changes.
- Body: explain why the change is needed: the problem, its effect, and the reason for this approach if another one would seem more obvious.
- If the commit is not small, also summarize what changes in behavior or structure.
  Do not go file by file.
- Leave out how the code works unless the diff would be hard to follow.
- Do not say that you tested the change, because readers expect that.
  Exception: include test results if they can vary between runs and support the change, for example when you compare prompts for an LLM.
- Skip the body if the subject already makes the reason clear.

PR descriptions:

- Follow the commit message rules, covering the PR as a whole.
  Exception: do not break lines at 72 characters because GitHub shows these line breaks.
- Mention anything reviewers should check carefully, and how it was tested.

Code comments:

- Explain why the code is the way it is, not what the next line does.
- Describe the current code.
  Do not refer to earlier versions or to the conversation that led to the change.
- Put one thought on each line.
  If a sentence exceeds the project's line length limit, shorten it or split it into two sentences.
  Break it only if neither works.
- If a comment makes several separate points, use a list with one item for each point.
  Keep all sentences about the same point in the same item, for example a step and the reason for it.

## Documentation

Write for a developer who is new to the project.

- Start with what the thing is and when a reader needs it.
- Explain project-specific terms the first time they appear.
- Describe how it works now, not how it came to be.

## Example commit message

Bad, because it uses fragments and an arrow instead of sentences and does not explain the problem:

```text
fix: retry-gate race, stale tok → 401 loop, now single-flight
```

Good:

```text
Prevent repeated login failures when a token expires

Users were logged out at random when several requests found the same
expired token. Each request tried to refresh it, but the server accepts
a refresh token only once, so all but the first failed. Requests now
share a single refresh.
```

## Example abbreviation

This example is from a job scheduler, whose readers may not know "LRI".
The readers of an app that manages leases may know it well.
It would then need no explanation.

Bad, because the abbreviation is not explained:

```text
If the LRI is too long, workers lose their jobs.
```

Bad, because the abbreviation is explained but not used again:

```text
If the lease renewal interval (LRI) is too long, workers lose their jobs.
```

Good:

```text
The lease renewal interval (LRI) is 10 seconds.
If the LRI is too long, workers lose their jobs.
You can change the LRI in the settings of the scheduler.
```

## Example list item

Bad, because the reader has to read the sentence to find out which script it is about:

```text
- Let `agent-box-manifest.sh` add packages to an existing package list.
```

Bad, because it is too short to understand what should change:

```text
- `agent-box-manifest.sh`: existing list
```

Good:

```text
- `agent-box-manifest.sh`: Allow adding packages to an existing package list.
```

## Example rule

Bad, because the list is not complete.
For example, it is not clear whether the rule applies to variables:

```text
Use the exact name of a file, function or setting.
```

Good, because the rule applies to everything that has a name:

```text
If a thing has a name, use its exact name, for example the name of a file.
```

## Example code comment

Bad, because it breaks sentences across lines:

```text
// The server accepts a refresh token only once, so all
// requests must share a single refresh. Otherwise every
// request after the first one fails.
```

Good:

```text
// The server accepts a refresh token only once.
// All requests must therefore share a single refresh.
```

## Example code comment that is technically precise and not vague

Bad, because it is correct but vague. It names neither the directory nor the cause of the access:

```text
// The sandbox can access everything in this directory.
```

Good, because it names the directory and the cause, which is that the sandbox is started there:

```text
// The sandbox is started in directory `$clone` and can thus access everything in that directory.
```

## Example code comment that uses a technical term correctly

This example is about `git push`.
Git pushes refs, such as branches.
A refspec only selects which refs are pushed.

Bad, because it is simple but wrong. Refspecs are never pushed, so they cannot be left out:

```text
// The refspecs that start with "^" are left out.
```

Good:

```text
// The refs that match a refspec with "^" are not pushed to the clone.
```

## Example code comment with several points

Bad, because it repeats the beginning of the sentence instead of using a list:

```text
// Without the lock, two workers can process the same job.
// Without the lock, the job counter can also be wrong.
```

Good:

```text
// Without the lock:
// - two workers can process the same job.
// - the job counter can be wrong.
```

## Example code comment with an explanation for one list item

Bad, because the last two lines explain why the file is opened first, but they are separate from that step:

```text
// This function opens the log file and starts the workers.
// The workers inherit the open file.
// The file must therefore be opened first.
```

Good, because the explanation is part of the item that it explains:

```text
// This function:
// - opens the log file.
//   This must happen first because the workers inherit the open file.
// - starts the workers.
```

## Example code comment with a mapping

Bad, because it describes a mapping in a sentence:

```text
// Files in "src" are copied to "lib", and files in "assets" are copied to
// "share/assets".
```

Good:

```text
// The files are copied to these directories:
//
//   src/<file>       -> lib/<file>
//   assets/<file>    -> share/assets/<file>
```
