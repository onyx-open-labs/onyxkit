# Data Model: Naming Conventions Standard

This documentation feature introduces no persisted data, runtime entities, schemas, migrations, or state transitions. The following concepts are documentation subjects from the feature specification, not application data models.

## Naming standard

- **Purpose**: Explain domain and intent naming, side effects, ecosystem conventions, path casing, test naming, public-name compatibility, and review expectations.
- **Location**: `docs/standards/naming-conventions.md`.
- **Authority**: Must preserve the consuming constitution and standards adoption model; branch changes remain proposals until merged.
- **Relationships**: Linked from the standards index and coding standard.

## Externally referenced name

- **Examples**: API identifier, CLI command or option, configuration key, schema field, event, serialized field, or documented path.
- **Review constraints**: Identify consumers and references; assess compatibility; decide whether migration or alias support is appropriate; align affected tests, documentation, specifications, and feature contracts.

## Feature contract

- **Purpose**: Active Spec Kit specification and any applicable feature contract artifacts record intended names and compatibility decisions.
- **Change rule**: When an intentional public-name decision changes, update the artifact that owns the affected requirement or design decision and keep related artifacts consistent.
