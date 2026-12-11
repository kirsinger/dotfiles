# dotfiles

Configuration for this machine, applied with nix-darwin and home-manager (`./rebuild.sh`). Project tasks run through mise: `global.mise.toml` is linked to `~/projects/mise.toml`, and each project has its own config under `~/projects/shared/`.

## Ticket workflow

Agent work starts from a ticket. A ticket is a markdown file describing one piece of work, which becomes one branch, one worktree, one agent session and one PR.

### Layout

```
~/projects/
  knowledge/            planning repo, home of the planning session
    AGENTS.md           ticket format and authoring rules for the planner
    tickets/<repo>/     tickets, e.g. tickets/dotfiles/0007_fix_sort.md
    plans/              plans, e.g. plans/dotfiles__agent_agnostic_linear.md
  tickets -> knowledge/tickets
  shared/
    global.secrets.env  LINEAR_API_KEY, read only by ticket_push
  <repo>/               project checkouts
  worktrees/            one worktree per ticket branch
```

### Ticket format

```markdown
---
title: Fix column sort order
status: TO_DO
priority: 2
linear: KAI-42
plan: dotfiles__agent_agnostic_linear
pr:
session:
agent:
---
## Context
## Scope
## Acceptance criteria
## Out of scope
```

| Field | Values | Set by |
|---|---|---|
| `status` | `TO_DO`, `IN_PROGRESS`, `DONE` | planner, `work_ticket`, `ticket_sync` |
| `priority` | `1` blocking, `2` required, `3` nice to have | planner |
| `linear` | Linear issue key | `ticket_push` |
| `plan` | plan filename without `.md`, optional | planner |
| `pr` | PR URL | `ticket_sync` |
| `session` | agent session ID | `work_ticket` |
| `agent` | agent that owns the session, e.g. `claude` or `pi` | `work_ticket` |

The frontmatter is parsed with awk, so every field must be a single `key: value` line with no comments.

The branch, worktree and herdr workspace share one name. If the ticket has a Linear key, the name is the lowercase key plus the slug (`kai-42-fix-sort`), so Linear's GitHub integration links the PR. Otherwise it is the filename (`0007-fix-sort`).

### Linear

Linear is a one way mirror of the tickets. The markdown ticket is the source of truth: nothing is read back, and edits made in Linear are overwritten on the next push.

`ticket_push [ticket]` pushes one ticket, or with no argument every ticket whose repo directory exists under `~/projects`. A ticket without a `linear` field creates an issue, and the issue key is written back to the ticket. Later pushes update that issue. Fields map as follows:

| Ticket | Linear issue |
|---|---|
| `title` | title |
| body | description |
| `status` | the team's first workflow state of type `unstarted`, `started` or `completed` for `TO_DO`, `IN_PROGRESS` and `DONE` |
| `priority` | `1` High, `2` Medium, `3` Low |
| repo | label, created if missing |
| `plan` | project named after the plan's H1, created if missing and added to the team |

`LINEAR_TEAM_KEY` in `global.mise.toml` names the team. `LINEAR_API_KEY` lives in `~/projects/shared/global.secrets.env`, which `ticket_push` sources itself. It is not loaded through `[env]` and `bin/secret-names` lists it, so panes and agents never see it. If the key is unset or the API fails, `ticket_push` prints one line and exits 0, so `work_ticket` and `ticket_sync` carry on without Linear.

### Agents

`plan` and `work_ticket` start agents through adapters in `bin/`, which `home.nix` adds to `PATH`. An adapter is a script named `agent-<name>` that prints the shell command for one step:

```
agent-<name> start <session-id> <name> <prompt> [add-dir]
agent-<name> resume <session-id> [add-dir]
agent-<name> interactive <name>
```

The printed command unsets every variable that `bin/secret-names` lists (the names defined in `~/projects/shared/*.secrets.env`), so agents never see secrets. `agent-claude` also runs `mise deactivate` first so `ANTHROPIC_API_KEY` never reaches Claude, and passes the tickets directory with `--add-dir`. `agent-pi` ignores `add-dir`.

`AGENT` in `global.mise.toml` sets the default agent (`claude`). `--agent <name>` on `plan` or `work_ticket` overrides it. `work_ticket` records the agent in the ticket's `agent` field, and resuming always uses the recorded agent. Tickets with a session but no `agent` field resume with `claude`.

`AGENTS.md` is linked to `~/.claude/CLAUDE.md` and `~/.pi/agent/AGENTS.md`. The skills in `home/agents/skills/` are linked into `~/.claude/skills/` and `~/.pi/agent/skills/`.

### Weekly loop

1. **Plan.** `mise run plan` opens (or reuses) the `knowledge` herdr workspace running an agent session named `planning`. `--agent pi` starts pi instead of the default. Write tickets with it. `knowledge/AGENTS.md` tells it where tickets go and what they contain.
2. **Review.** `mise run tickets` lists open tickets by status and priority. `--repo X` filters by repo and `--all` includes DONE tickets.
3. **Start work.** `mise run work_ticket` picks the next ticket: the highest priority `TO_DO`, lowest number first. You can name one instead: `work_ticket dotfiles/0007`, `work_ticket 0007 --repo dotfiles` or a file path. `--agent pi` picks the agent. Each run:
   - pushes the ticket to Linear, so a new ticket gets its key before the branch is named,
   - creates the worktree in the ticket's repo,
   - opens a herdr workspace in the background (`--attach` switches to it),
   - starts the agent with a new session ID and a prompt pointing at the ticket,
   - sets the ticket to `IN_PROGRESS` and records the session ID and agent.

   Run it several times to start several agents. It works from any directory.
4. **Follow up.** The agent stays within the ticket and writes a new `TO_DO` ticket when the work grows. It opens a PR when the acceptance criteria are met. Run `mise run ticket_sync` to record PR links, mark tickets with merged PRs `DONE` and push every ticket to Linear.
5. **Clean up.** `mise run clean_worktrees` (run inside a project) removes merged or stale worktrees and closes their herdr workspaces.

### Resuming

If a ticket is `IN_PROGRESS` and its workspace has been closed, `mise run work_ticket <ticket>` reopens the workspace and resumes the recorded session with the recorded agent. If the workspace still exists, the task leaves it alone. Switch to it with `mise run dev <branch>`.

### Tasks

| Task | Purpose |
|---|---|
| `plan` | Open the planning session in `knowledge` |
| `tickets` | List tickets |
| `ticket_next` | Print the path of the next `TO_DO` ticket |
| `work_ticket` | Start or resume an agent on a ticket |
| `ticket_sync` | Fill in PR links, mark merged tickets `DONE` and push tickets to Linear |
| `ticket_push` | Mirror one or every ticket to Linear (hidden) |
| `dev` | Open a herdr workspace for a checkout or worktree without starting an agent |
| `kill_agent` | Close the herdr workspace for a worktree |
| `clean_worktrees` | Remove merged or stale worktrees and their workspaces |
