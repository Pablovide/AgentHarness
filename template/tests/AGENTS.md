# Tests

Complements the root `AGENTS.md`.

- Fix a bug with a test that fails before the fix and passes after it.
- Check observable behavior, not internal details.
- Use real dependencies where practical: `[FILL IN: e.g. PostgreSQL with Testcontainers]`. Mocks only at external boundaries.
- Deterministic tests: no fixed waits, no ordering between them, no data shared across worktrees.
- Don't use `Skip`, `.skip`, `.only` or empty assertions.
- Architecture tests protect the system's boundaries. Don't relax them to let a change through.
- Mark slow tests with `[Trait("Category", "Integration")]` so `verify.sh --fast` leaves them out.
