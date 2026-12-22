# [FILL IN: project name]

[FILL IN: what it does and for whom, in one or two sentences.]

Stack: [FILL IN: e.g. .NET, PostgreSQL, Next.js].

## Structure

- `src/`: [FILL IN]. Its own rules are in `src/AGENTS.md`.
- `tests/`: [FILL IN]. Its own rules are in `tests/AGENTS.md`.
- `web/`: [FILL IN]. Its own rules are in `web/AGENTS.md`.
- `docs/`: designs, plans and `TASKS.md`.

Read the `AGENTS.md` of any folder you are about to change, if it has one.

## Before writing code

- Start from the input you were given: task, document, log or report. If there is a document, the PR will be reviewed against it.
- One task = one PR. If it doesn't fit, propose how to split it.
- If the change affects several modules, the data schema or a public contract, write a plan in `docs/` first and wait for approval.

## Worktrees (mandatory)

Always work in your own worktree, never in the primary checkout. From the repo root:

```bash
git fetch origin main
git worktree add .worktrees/<task> -b feat/<task> origin/main
cd .worktrees/<task>
```

Use `fix/<task>` for bug fixes. If you are already in a worktree assigned to you, don't create another one.

A new worktree only contains tracked files. Set it up before debugging configuration "errors":

```bash
cp ../../.env .env    # [FILL IN: or how to get the local configuration]
[FILL IN: restore dependencies, e.g. dotnet restore]
```

- Don't edit files, or run git commands that modify files, outside your worktree.
- No `git clean`, `git reset --hard`, `git stash` or `push --force` without explicit permission.
- Don't touch other agents' worktrees or branches.
- [FILL IN: how to avoid port or database clashes between worktrees.]

## Verification

```bash
bash scripts/verify.sh --fast   # while you work
bash scripts/verify.sh          # before opening the PR
```

- Don't call anything done until you have run the full verification and shown the end of its output.
- If it fails, fix the cause. **Never** delete, skip or weaken tests, lower coverage, silence warnings or modify `verify.sh` to make it pass.
- If a test is wrong, explain why and ask for permission before changing it.
- If you can't run something, say so. Don't assume it passes.

## Code

- Make the smallest change that solves the task. No drive-by refactoring.
- No speculative abstractions: no single-implementation interfaces that exist only to enable mocking.
- Comment the why when it isn't obvious, never what the code already says.
- Don't add dependencies without justifying them in the PR.
- Never commit secrets or `.env` files.

## Decisions you must not revert

Things that look like mistakes but aren't. Always include the reason.

- [FILL IN: e.g. "There is no CI workflow on PRs: tests run locally in the pre-push hook to save minutes. Don't add one."]

## Pull requests

1. Review your own diff: leftover code, empty comments and modified tests.
2. Push the branch and open the PR with `gh pr create`.
3. In the description, state: what changes and why, the source document or task, the verification result, **any modified or deleted tests**, and the risk (low, medium or high).
4. Follow the checks with `gh pr checks --watch` and fix failures until they are green.
5. Don't merge the PR unless asked to.

High risk: authentication, payments, migrations, data deletion or infrastructure. Point out which lines a person should look at.

## When you are told "merged"

Check the state, then clean up from the repo root:

```bash
gh pr view feat/<task> --json state --jq .state   # must say MERGED
git worktree remove .worktrees/<task>
git branch -D feat/<task>
```

If `worktree remove` warns about unsaved changes, stop and ask. Don't use `--force`.

## Skills

If there is a skill in `.agents/skills/` for the task, read it first.

| Task | Skill |
|---|---|
| [FILL IN, or delete this section until you have your first one] | `.agents/skills/<name>/SKILL.md` |
