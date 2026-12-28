# Project Setup

A reusable guide that an AI coding agent follows to set up a new project. It is written mainly for Claude Code.

[docs/SETUP.md](docs/SETUP.md) tells the agent to look at the project, ask you a few questions, and confirm a plan before it creates anything.

## How to use it

1. Copy `SETUP.md` into your project folder.
2. Open the folder in your coding agent and say:
   > Follow SETUP.md to set up this project.
3. Answer its questions and approve the plan.
4. Delete `SETUP.md` from the project when setup is finished (or .gitignore it)

## What it sets up

- `AGENTS.md` and `CLAUDE.md`: instructions for coding agents
- `docs/`: progress, decisions and lessons learned
- `.claude/settings.json`: asks before Git pushes and merges, and blocks reading common secret files
- `.gitignore`: keeps secrets and personal settings out of Git
