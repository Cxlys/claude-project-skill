# Project setup

Instructions for the coding agent. The owner is the person who asked you to follow this file.
Set up the project they named, in the folder they named. If they gave no folder, ask.

## Ground rules

- Never overwrite or delete an existing file without asking. Show what you would change first.
- Ask about anything you can't learn from the project. Don't invent answers.
- Never write passwords, keys or personal data into project files.
- Ask before running `git init`, committing, pushing, installing dependencies, or adding hooks or `allow` permissions beyond the template's.

## Steps

1. **Look first.** If the folder has files, learn the language, how it runs, and how it is tested.
2. **Interview the owner.** Ask a few questions at a time, multiple-choice where possible. Skip what you already know.
   - What is this, and who is it for?
   - What does "done" look like for the first milestone? What is out of scope?
   - Which decisions are already made (language, tools, hosting)?
   - What must you never do, or always ask about first?
   - Will other agents or people work on this?
3. **Create the files.** Tell the owner that the template includes a Claude Code hook that runs the check in step 5 whenever Claude finishes a turn. Once they agree, run `sh "<folder containing this file>/setup/new-project.sh" "<project folder>"`. It never changes files listed as `KEPT`; propose edits to those yourself.
   `sh` comes with Git. On Windows, run these commands in Git Bash, or from PowerShell replace `sh` with `& "C:\Program Files\Git\bin\sh.exe"`.
4. **Fill them in** from the interview. Agree on one command that shows the project works, and record it in `AGENTS.md`. If there is no code yet, delete that line and add the task under "Next" in `docs/STATE.md`.
5. **Check.** From the project folder, run `sh scripts/check-docs.sh` and fix each `FAIL` until it prints `PASS`.
6. **Suggest, don't install.** Offer hooks, rules, skills or subagents only if this project needs them, with one line each on why.
7. **Report** what you created, assumed and skipped, with the check's output. Then stop.

## Adding another agent later

- Check how it loads `AGENTS.md`; some agents need a setting.
- If it needs the project's skills, keep one copy in `.agents/skills/` and link each into `.claude/skills/`. On Windows, check that Git handles the links first.
