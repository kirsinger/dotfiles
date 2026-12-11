---
name: dev-env
description: How to work with Kai's local dev environment through mise tasks — creating, listing and cleaning git worktrees, and listing tickets. Use when you need to manage worktrees or find the next ticket.
---

# Dev environment tasks

Tasks are defined in `~/projects/mise.toml` (all projects) and in each project's own `mise.toml`. Run them with `mise run <task>` from inside the project. `mise tasks ls` lists what applies to the current directory.

Each checkout has its own `.venv`. Under Claude Code, a SessionStart hook applies the checkout's mise env to your Bash commands. Secrets (API keys) are deliberately absent from your env. Tasks and `mise exec -- <cmd>` still receive them, so don't try to read or export them.

## Worktrees

- `mise run list_worktrees`
- `mise run add_worktree <branch>` creates the worktree under `~/projects/worktrees/` and runs the project's `worktree_setup`.
- `mise run clean_worktrees --list` prints stale (unused > 14 days) and merged worktrees as JSON. `--remove a,b` removes named ones, which needs the user's approval. Prefer the `/tidy` flow.
- `mise run remove_worktree <name>` needs approval.

## Tickets

Tickets live in `~/projects/knowledge/tickets/<repo>/` (`~/projects/tickets` links there). `knowledge/AGENTS.md` describes the format.

- `mise run tickets [--repo X] [--all]` lists open tickets by status and priority. `--all` includes DONE.
- `mise run ticket_next [--repo X]` prints the path of the highest-priority TO_DO ticket.
- `mise run work_ticket [ticket]` and `mise run ticket_sync` start agents and change ticket fields. Leave them to the user.
