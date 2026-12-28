# Project setup

Instructions for the coding agent. The owner is the person who asked you to follow this file.
Set up the project they named, in the folder they named. If they gave no folder, ask.

## Ground rules

- Never overwrite or delete an existing file without asking. If a target file already exists, show what you would change first.
- Ask about anything you can't learn from the project. Don't invent answers.
- Create a file or folder only when it has real content. No empty placeholders.
- Never write passwords, keys or personal data into any file listed here.
- Don't commit, push, or install dependencies until the owner agrees.

## Target structure

```text
my-project/
├── AGENTS.md            # shared instructions, for any agent
├── CLAUDE.md            # imports AGENTS.md, plus Claude-only notes
├── CLAUDE.local.md      # personal notes, gitignored (optional)
├── .gitignore
├── .gitattributes       # keeps script line endings intact
├── scripts/
│   └── add-decision.sh  # the only way to add to DECISIONS.md
├── docs/
│   ├── STATE.md         # done, in progress, next, blocked
│   ├── DECISIONS.md     # what was decided, and why
│   └── LESSONS.md       # when needed: reusable do/avoid rules
└── .claude/
    ├── settings.json    # permissions and hooks
    ├── rules/           # when needed: instructions for certain files
    ├── skills/          # when needed: <skill-name>/SKILL.md
    └── agents/          # when needed: specialized subagents
```

## Steps

1. **Look first.** If the folder has files, read enough to learn the language, how it runs, and how it is tested.
2. **Interview the owner.** Ask a few questions at a time, multiple-choice where possible. Skip what you already know.
   - What is this, and who is it for?
   - What does "done" look like for the first milestone? What is out of scope?
   - Which decisions are already made (language, tools, hosting)?
   - What must you never do, or always ask about first?
   - Will other agents or people work on this?
3. **Confirm the plan.** List the files you will create and wait for a yes.
4. **Create the files** from the templates below. Fill in every `<placeholder>` or delete its line.
5. **Set up Git.** If there is no repository, ask before running `git init`. Add the `.gitignore` entries below either way.
6. **Agree on a check.** Find or propose one command that shows the project works. Record it in `AGENTS.md`. If there is no code yet, list it under "Next" in `docs/STATE.md`. If the project has a build step, offer to create a single build command that runs the check first and stops if it fails. Use the project's own tooling where possible, otherwise a `build.sh` script. Record it in `AGENTS.md` as the only way to build.
7. **Suggest, don't install.** Offer extras such as hooks, rules, skills or subagents only if this project needs them, with one line each on why.
8. **Verify and report.** Confirm that the files exist, no placeholders remain, and local files are ignored (`git check-ignore`, if there is a repository). List what you created, assumed and skipped. Then stop.

## Templates

### AGENTS.md

Keep it under 50 lines. Include only what agents need and the project files don't already show.

~~~markdown
# <Project name>

<One sentence: what this is and who it is for.>

## Working here
- When you say something works, show the command and its result.
- Report failures, assumptions, and anything you skipped.

## Project memory
- Read: start with docs/STATE.md. Check docs/LESSONS.md (if present) before starting work on a topic it covers. Scan the headings and read only the relevant sections.
- Save: only what would change future work and isn't obvious from the code.
- STATE.md: progress. Rewrite it to fit one screen after meaningful work.
- Before each commit, update docs/STATE.md if progress, next steps or blockers changed.
- DECISIONS.md: choices, newest last. Add entries only with the command under "Adding a decision". Don't open, search or edit the file unless the owner directly asks. Permission covers that one time only.
- Before changing the design or tools, ask the owner whether to check DECISIONS.md first.
- LESSONS.md: general do/avoid rules, grouped by topic. Each has why, evidence, source and date. Create the file with the first lesson, and update a similar entry before adding another.
- At each milestone: move lasting lessons out of STATE.md, merge duplicates, and remove outdated lessons.

## Adding a decision
When a choice about design, tools or scope is agreed, record it straight away. Run this in Bash (Git Bash on Windows, not PowerShell) from the project folder. It creates the file if needed and adds today's date. Use single quotes, and "none" for anything that doesn't apply.

```bash
bash scripts/add-decision.sh 'decision' 'caused by' 'why' 'alternatives rejected, and why' 'affects' 'replaces'
```

## Commands
- Run: `<command>`
- Check: `<command>`
- Build: `<command>` (always use this exact command; it runs the check first)

## Rules
- <Rule, with its reason.>
- Don't weaken or skip a test to make it pass.
- Never store passwords, keys or personal data in the repository.

## Ask first
- Adding dependencies, deleting data, deploying, or changing anything to do with sign-in, money or personal data.
- <Project-specific items.>
~~~

### CLAUDE.md

~~~markdown
@AGENTS.md

## Claude only
- Project skills live in .claude/skills/<skill-name>/SKILL.md.
~~~

### docs/STATE.md

One screen. Rewrite it instead of adding to it; Git keeps the history.

~~~markdown
# State
Updated: <YYYY-MM-DD>

## Milestone
- Done when: <result>
- Out of scope: <items>

## Done
- <Recent results that still matter>

## In progress
- <Item, and where it was left>

## Next
- <The next thing to do, and why>

## Blocked
- <Item: what it is waiting for>
~~~

### docs/DECISIONS.md

Newest last. Never change old entries. If a decision changes, add a new entry that names the one it replaces. Don't write this file by hand, even during setup. The script below creates it and adds each entry. During setup, create the script first, then run it once for each decision the owner has already made. If there are none, the first decision will create the file later.

### scripts/add-decision.sh

Copy it exactly. On Windows it needs Git Bash. Also add `*.sh text eol=lf` to `.gitattributes`, so Git doesn't break the script's line endings.

~~~bash
#!/usr/bin/env bash
# Adds one entry to the end of docs/DECISIONS.md without reading it.
set -euo pipefail

if [ "$#" -ne 6 ]; then
  echo "Usage: add-decision.sh DECISION CAUSED_BY WHY ALTERNATIVES AFFECTS REPLACES" >&2
  exit 1
fi

cd "$(dirname "$0")/.."
file="docs/DECISIONS.md"
mkdir -p docs
[ -f "$file" ] || echo "# Decisions" > "$file"

printf '\n## %s: %s\n- Caused by: %s\n- Why: %s\n- Alternatives: %s\n- Affects: %s\n- Replaces: %s\n' \
  "$(date +%F)" "$@" >> "$file"
echo "Added to $file"
~~~

### docs/LESSONS.md

Don't create this during setup unless there is already a real lesson. Group entries by topic so agents can read only what they need. Write general rules, not a log of what happened.

~~~markdown
# Lessons

## <Topic, e.g. Database>
- Do: <what works>. Avoid: <what doesn't>.
  - Why: <what went wrong, and its cause>
  - Evidence: <commit, test or command result>
  - Source: <agent or person>, <YYYY-MM-DD>
~~~

### .claude/settings.json

A starting point. Ask before adding `allow` rules or hooks.

~~~json
{
  "permissions": {
    "ask": [
      "Read(./docs/DECISIONS.md)",
      "Bash(git push *)",
      "Bash(git merge *)",
      "Bash(gh pr merge *)",
      "PowerShell(git push *)",
      "PowerShell(git merge *)",
      "PowerShell(gh pr merge *)"
    ],
    "deny": [
      "Edit(./docs/DECISIONS.md)",
      "Read(./.env)",
      "Read(./.env.local)",
      "Read(./.env.*.local)",
      "Read(./.env.production)"
    ]
  }
}
~~~

### .gitignore entries

~~~gitignore
CLAUDE.local.md
.claude/settings.local.json
.env
.env.*
!.env.example
~~~

## Adding another agent later

- `AGENTS.md` and `docs/` can stay as they are. Check how the new agent loads `AGENTS.md`; some need a setting.
- If it needs the project's skills, move them to `.agents/skills/` and link each one into `.claude/skills/`. Don't keep two copies. On Windows, check that Git handles the links correctly first.
- Leave `.claude/settings.json`, `rules/` and `agents/` alone. They are Claude-specific.
