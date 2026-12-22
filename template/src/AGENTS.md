# Backend: modules and vertical slices

Complements the root `AGENTS.md`.

## Organization

- Each use case lives in its own file, inside its module: `[FILL IN: e.g. Modules/Orders/Features/CancelOrder.cs]`.
- A new feature is mostly new code. If you have to edit many shared files, stop and rethink the approach: you will collide with other agents.
- Follow the shape of an existing use case: `[FILL IN: path to a good example]`.

## Module boundaries

- A module only uses another module's public contracts, never its domain or its database.
- Each module owns its tables. Don't query or join another module's tables.
- [FILL IN: how modules communicate, e.g. integration events.]

## Rules

- Expected errors: [FILL IN: e.g. a Result type]. Exceptions are only for unexpected failures.
- Migrations: [FILL IN: command]. Only one task in progress at a time may touch a given module's migrations.
- Zero compiler warnings.
