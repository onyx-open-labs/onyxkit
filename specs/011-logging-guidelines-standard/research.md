# Research: Logging Guidelines Standard

**Date**: 2026-12-27

## Decision: Keep the change documentation-only

- **Rationale**: OK-10 asks for one shared standard and two links. The specification does not change application behavior, APIs, schemas, storage or dependencies.
- **Alternatives considered**: Adding example logger implementations or platform-specific configuration was rejected because it would prescribe implementation choices outside the requested shared guidance.

## Decision: Keep existing platform and policy authority

- **Rationale**: The specification and constitution make adopted exporter schemas, project infrastructure, classification and approved audit policies authoritative. The standard can define common outcomes while allowing applicable implementations to vary.
- **Alternatives considered**: Selecting a collector, exporter schema, retention period or universal audit-delivery policy was rejected because project capabilities and approved policy differ.

## Decision: Treat the standard as the single source of detailed guidance

- **Rationale**: `docs/standards/README.md` is the standards index and `.agents/skills/onyx-standards/SKILL.md` already selects the logging topic path. The new standard should hold the policy; both entry points should direct readers there.
- **Alternatives considered**: Duplicating the content in the index or skill was rejected because copies can drift.

## Decision: Use documentation-level validation

- **Rationale**: The feature changes no executable behavior. Review requirement coverage, safe wording, references, CLI compatibility guidance, and representative success/degradation/failure verification guidance.
- **Alternatives considered**: Adding code tests, runtime dependencies or a new documentation checker was rejected as disproportionate and outside the specified scope. If no repository Markdown/link checker is available, report that limit and use direct local-reference checks.

## Sources reviewed

- Jira OK-10 requirements and proposed standard, retrieved during the workflow transition.
- `specs/011-logging-guidelines-standard/spec.md` and `checklists/requirements.md`.
- `.specify/memory/constitution.md`, `docs/standards/README.md`, and applicable repository architecture, testing and documentation guidance.
- `.agents/skills/onyx-standards/SKILL.md` and the installed Spec Kit Plan workflow.

No unresolved `NEEDS CLARIFICATION` items remain.
