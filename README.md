# Project Setup

A reusable guide that an AI coding agent follows to set up a new project. It is written mainly for Claude Code, using [cursor/pstack](https://github.com/cursor/plugins/tree/main/pstack)'s no-prose command to help trim down the excess fat and move anything replicable into shell commands. 

[SETUP.md](SETUP.md) tells the agent to look at the project, ask you a few questions, and get your approval before it creates anything. The scripts in [setup/](setup/) then create the files and check them.

## How to use it

1. Clone this repository somewhere permanent. Keep `SETUP.md` and the `setup` folder together.
2. Open your coding agent and say, using your own paths:
   > Create the project in `C:/path/to/my-project` and follow `C:/path/to/claude-project-skill/SETUP.md`.
3. Answer its questions and approve the plan.

You need Git. On Windows, the scripts run in Git Bash, which comes with Git for Windows.

## What it sets up

- `AGENTS.md` and `CLAUDE.md`: instructions for coding agents
- `docs/`: progress, decisions and, when needed, lessons learned
- `scripts/check-docs.sh`: checks that those files are filled in and correctly formatted
- `.claude/settings.json`: stops Claude Code reading `.env` files, and runs the check whenever Claude finishes a turn
- `.gitignore`: keeps `.env` files and personal settings out of Git
- `.gitattributes`: keeps the script's line endings intact

Existing files are never overwritten. Missing lines are added to `.gitignore` and `.gitattributes`.

## Credits

Adapted from ideas in the [Agentic Engineering Playbook](https://github.com/mikenseer/agentic-engineering-playbook) and the [Agent-Agnostic Repository Guide](https://gist.github.com/davidgibsonp/337be9b80b3f03eccd188235c287bb05).

`SETUP.md` was streamlined with the `no-prose` skill from [pstack](https://github.com/cursor/plugins/tree/main/pstack), a plugin for coding agents.
