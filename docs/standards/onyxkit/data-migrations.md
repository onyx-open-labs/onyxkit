# Data Lifecycle and Migrations

Follow [the Onyx Base Constitution](../../constitution/constitution.md#ii-clear-code-and-focused-changes) for changes to persistent data. Apply its requirements for consistent state and diagnosable [failures](../../constitution/constitution.md#iv-safe-failure-and-data-integrity).

## Requirements

- Address compatibility, migration impact and recovery when changing persistent data.
- Preserve consistent state and make any partial failure visible without exposing sensitive data or implementation details.
- Verify the change proportionately to its impact. Use the project's applicable privacy, retention and operational requirements when planning how data is migrated, retained or deleted.

## Recommended practice

Identify the affected readers, writers and stored representations. Exercise the migration using representative starting data and check the result through the consuming workflow. Where deployment can be interrupted or mixed versions can coexist, test the relevant restart and compatibility paths. Define safe recovery for failed or irreversible steps and record any required operator actions.
