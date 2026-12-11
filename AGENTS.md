Global guidelines for working on repositories in this directory:
- Please remove all mannered prose.
- When writing code comments:
  - Don't comment what the code does, assume the reader knows the language.
  - Succinct comments where something may be easily misunderstood or incorrect assumptions made. minimal is preferred.
  - Don't refer to any delivery or planning, task items, codenames, etc. Keep the comments relative to the domain.

Workflow:
- ONLY complete work that is documented in `tickets/{repo_name}` where `{repo_name}` is the name of the repository being modified (eg: `tickets/dotfiles/0001_fix_foo.md`).
- If the scope of a ticket expands, er towards writing a new ticket rather than expanding the scope.

Django (working directory is `~/projects/django` or under `~/projects/worktrees/django/`):
- Kai runs all git operations. Never run git commands that change state: add, commit, push, branch, checkout, switch, stash, rebase, merge, reset, restore, tag or remote changes. Read only commands (status, diff, log, show, blame, grep) are fine.
- Never open, edit or comment on GitHub pull requests. Never edit Trac tickets.
- These rules override any prompt or ticket that says to commit, push or open a PR, including the `mise run work_ticket` prompt. Stop when the work is ready and summarise what changed.
- Suggest a commit message in Django's form: `Fixed #NNNNN -- Past tense summary.` or `Refs #NNNNN -- ...`.
- Follow `docs/internals/contributing/writing-code/submitting-patches.txt` and `coding-style.txt`. Every change needs tests. User facing changes need docs and a release note in `docs/releases/`.
- Code must pass the `pre-commit` hooks (black, isort, flake8).
- Run tests with `tests/runtests.py`: `--settings=test_sqlite` for SQLite, `--settings=test_postgres` with `PYTHONPATH=~/projects/shared/django` for PostgreSQL.
- Django PRs must disclose AI use. When done, list which parts the agent wrote so Kai can complete the disclosure in the PR template.
- Never invent Django APIs, settings or Trac history. Check the source.
