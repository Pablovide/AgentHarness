# AGENTS.md template for running coding agents in parallel

Based on the workflow Milan Jovanović describes in his newsletter issue "My Coding Workflow With AI Agents" and on his public [modular-monolith](https://github.com/m-jovanovic/modular-monolith) repository. The text and scripts are original; anything added to his workflow is listed at the end.

## The idea

1. **Concrete input**: a task that fits in one PR, a CI log, or a written plan.
2. **Isolation**: one agent = one branch = one worktree under `.worktrees/`.
3. **Real verification**: the agent runs a local command until it passes, and shows the output.
4. **Rules live in the repo, not in the prompt**: `AGENTS.md`, skills and hooks.
5. **Risk-based review**, then worktree cleanup after the merge.

## What's inside

`template/` mirrors the layout the files get in your project:

```text
template/
├── AGENTS.md            General rules. The only essential file
├── CLAUDE.md            One line that imports AGENTS.md
├── src/AGENTS.md        Backend and vertical slice rules
├── tests/AGENTS.md      Testing rules
├── web/AGENTS.md        Frontend rules
├── docs/TASKS.md        Task list the agents pick from
├── scripts/verify.sh    Single verification command (.NET and Node)
└── .githooks/
    ├── pre-commit       Blocks direct commits on main
    └── pre-push         Runs verify.sh before every push
```

`src/`, `tests/` and `web/` rules are installed only if your project already has that folder. Rename them by hand if your layout differs.

## Usage

```bash
git clone https://github.com/Pablovide/AgentHarness.git
bash AgentHarness/install.sh /path/to/your/repo
```

On Windows, run it from Git Bash. The installer never overwrites a file, adds `.worktrees/` to `.gitignore`, forces LF line endings for the scripts and points `core.hooksPath` at `.githooks`. Then:

1. Search for `[FILL IN` and complete or delete each placeholder.
2. Run `bash scripts/verify.sh` and check that it passes.
3. Commit from a branch: the hook already blocks `main`.

You can also copy just `template/AGENTS.md` and `template/CLAUDE.md` by hand.

## Short prompts

```text
Pick the next free task from docs/TASKS.md.
fix CI: <run url>
Review <area> and propose a plan in docs/. Don't write any code yet.
/goal scripts/verify.sh exits with code 0, its output is shown, and no test was deleted, skipped or weakened
merged
```

`/goal` depends on the tool. In Claude Code a model evaluates the goal but doesn't run the tests, which is why the goal asks for the output.

## Growing it

Start with just `AGENTS.md` and `verify.sh`. Add a rule when an agent actually gets something wrong, not before. After a week, ask:

```text
What repetitive tasks have I asked you to do in this project? Suggest which ones to turn into skills under .agents/skills/.
```

## Limits

- A worktree **is not a sandbox**: an agent can still run commands in another folder. For unattended work, use a container or a separate machine.
- Hooks can be bypassed with `--no-verify`. Protect `main` on GitHub too.
- Every worktree has its own copy of the build output: watch disk, CPU and RAM.

## Development

`bash test/install.test.sh` installs the template into a throwaway repo and checks the files and hooks. CI runs it together with ShellCheck on every push and pull request.

## Added on top of Milan's workflow

`verify.sh` failing when it finds nothing to verify, the task states in `TASKS.md`, checking that the PR is merged before deleting the branch, and the installer.

## License

[MIT](LICENSE)
