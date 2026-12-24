# Agent Guide

This repository is the source of First Python Notebook, a step-by-step tutorial
that teaches data analysis with Python and Jupyter. It is not a Python library.
The lesson text is in `docs/src/`, the notebooks students run in the browser are
in `jupyterlite/`, and the Sphinx site is built with the `sphinx-palewire-theme`.

## Teaching material rules

Students follow this tutorial and type the code in it. Do not change the lesson
text, the code samples, the commands the lesson teaches, the data file or the
notebooks unless the task is specifically about them. Ruff, codespell and the
pre-commit hooks are set up to skip those paths. If a tool wants to rewrite
them, change the tool settings, not the lesson.

## Repository structure

- `docs/src/`: Lesson pages (Markdown) and `conf.py` for Sphinx.
- `jupyterlite/`: Notebook files students use in the browser.
- `scripts/`: Development helpers (worktree setup and cleanup, suppression check).
- `.github/workflows/`: Test build, documentation deploy, CodeQL and Scorecard.
- `Makefile`: Common commands.

## Development workflow

```sh
make bootstrap   # Install locked dependencies (also links agent skills)
make serve       # Preview the site with live reload
make check       # Fast, non-mutating Ruff, ty, zizmor and suppression checks
make verify      # check plus a full site build
```

Use `make format` or `make hooks` only when changes to files are intended.

## Publishing

A push to `main` runs the documentation workflow, which uploads the built site
to Amazon S3. That publishes the tutorial to the public. Never merge to `main`,
dispatch workflows, or touch the AWS secrets without explicit approval from a
person.

## Lint and type suppressions

`make check` runs `make suppression-check`, which compares every `# noqa`,
`# ty: ignore[...]` and `# type: ignore` comment with
`scripts/suppression_baseline.json`. Never add a suppression just to pass a
check. Fix the code first. If one is truly needed, name the rule and the reason,
for example `# noqa: S603 - fixed argument list`, and get a reviewer to agree
before running the script with `--write-baseline --allow-growth`.

## Agent skills

Skills live in `.github/skills/<name>/SKILL.md`. `make link-skills` links
`.claude/skills` to that folder so Claude Code finds them. This repository
ships `code-review` and `work-safely`.

## Worktrees and parallel agents

Start new work from the remote copy of `main`, never from a stale local branch:

```sh
git fetch origin main
git worktree add -b my-branch ../first-python-notebook-my-branch origin/main
cd ../first-python-notebook-my-branch
make bootstrap
```

- Edit only the current checkout. Do not touch sibling worktrees.
- Do not run `git stash`, `git reset`, `git clean` or `git checkout -- .`. Stashes
  are shared by every worktree. Make a temporary commit instead.
- After a pull request merges, remove its worktree and branch.
  `make prune-worktrees` lists what is safe to remove.

## Change guidelines

- Keep new Python code small. Write Google-style docstrings for every function,
  with `Args`, `Returns`, `Raises` and an `Examples` section, and use short type
  hints (`list`, `X | None`).
- Do not commit `.env` files, credentials, `docs/_build/` or `_dist/`.
- Ask a person before publishing, tagging, releasing or deploying anything.
