---
description: "Dependency-ordered tasks for the Logging Guidelines Standard"
---

# Tasks: Logging Guidelines Standard

**Input**: Design documents in `specs/011-logging-guidelines-standard/`

**Prerequisites**: `spec.md`, `plan.md`; supporting decisions in `research.md`, `data-model.md`, and `quickstart.md`

**Tests**: No automated code tests were requested. Verification tasks below are documentation review and local-reference checks from the specification and quickstart.

**Organization**: Tasks are grouped by user story and priority. The feature is documentation-only; no runtime setup, foundational infrastructure, contracts, or data entities are required.

## Phase 1: Setup

**Purpose**: Confirm the source requirements, design decisions, target paths, and validation scenarios before authoring.

- [X] T001 Review `specs/011-logging-guidelines-standard/spec.md`, `plan.md`, `research.md`, `data-model.md`, and `quickstart.md` alongside `docs/standards/README.md`, `.agents/skills/onyx-standards/SKILL.md`, `docs/standards/logging.md`, and `.specify/memory/constitution.md` to establish the approved scope and existing conventions

## Phase 2: Foundational

No shared infrastructure or runtime prerequisite is needed. User story work can begin after T001.

---

## Phase 3: User Story 1 - Apply consistent operational logging (Priority: P1) - MVP

**Goal**: Publish actionable, searchable, correlated and safe guidance for operational diagnostic records.

**Independent Test**: Review representative service, worker, CLI, script, and automation events against `docs/standards/logging.md`; verify structured content, stable names and field meanings, severity, available correlation, bounded indexed dimensions, non-duplicative exception reporting, and sensitive-data protection are addressed.

### Implementation for User Story 1

- [X] T002 [US1] Write scope and authority, structured event fields and stable naming, severity, correlation propagation, bounded indexed dimensions, exception reporting, and data-protection guidance in `docs/standards/logging.md`, covering FR-001 and FR-003 through FR-009

**Checkpoint**: The core standard can be used to assess operational event shape, searchability, correlation, and safety independently of production audit controls.

---

## Phase 4: User Story 2 - Operate diagnostics, audit and command output safely (Priority: P2)

**Goal**: Define applicable production and audit handling while preserving established CLI output and exit behaviour.

**Independent Test**: Review `docs/standards/logging.md` for conditional production levels, sinks, collection, access, redaction, retention, sampling, diagnostic sink-failure handling, audit fields and policy-controlled delivery behavior, plus diagnostic stream separation from machine-readable CLI output.

### Implementation for User Story 2

- [X] T003 [US2] Add logically separate audit-event guidance, applicable production collection and retention controls, sampling and sink-failure handling, and CLI output compatibility guidance to `docs/standards/logging.md`, covering FR-010 through FR-012 and preserving the policy and capability boundaries in `specs/011-logging-guidelines-standard/plan.md`

**Checkpoint**: Applicable operational controls and output compatibility can be reviewed without assuming every project has a collector, audit obligation, or deployed component.

---

## Phase 5: User Story 3 - Specify and verify logging behaviour (Priority: P3)

**Goal**: Make the standard discoverable and give Spec Kit authors traceable documentation and verification guidance.

**Independent Test**: Trace a logging-related feature through the `spec.md` or contract, `plan.md`, and `tasks.md` guidance in `docs/standards/logging.md`; verify a reviewer can identify proportionate representative-event, field-stability, correlation, redaction, and applicable collection or audit checks. Confirm both discoverability links point to `docs/standards/logging.md`.

### Implementation for User Story 3

- [X] T004 [US3] Add Spec Kit requirements, design, task, and representative verification guidance to `docs/standards/logging.md`, including reporting of unexecuted checks and limits, covering FR-013 and FR-014
- [X] T005 [P] [US3] Link `docs/standards/logging.md` from the topic list in `docs/standards/README.md`, covering the index requirement in FR-002
- [X] T006 [P] [US3] Keep the Logging topic row linked to `docs/standards/logging.md` in `.agents/skills/onyx-standards/SKILL.md`, covering the skill discoverability requirement in FR-002
- [X] T007 [US3] Review `docs/standards/logging.md`, `docs/standards/README.md`, and `.agents/skills/onyx-standards/SKILL.md` against FR-001 through FR-015 and SC-001 through SC-005; resolve omissions and verify each changed local reference resolves to its intended repository file

**Checkpoint**: The standard, both entry-point links, requirement coverage, and documentation-level evidence are ready for review.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: T001 reads the approved design and existing project conventions; no implementation work precedes it.
- **Foundational (Phase 2)**: No foundational work is required for this documentation-only feature.
- **User Story 1 (Phase 3)**: T002 depends on T001 and creates the standard's core content.
- **User Story 2 (Phase 4)**: T003 depends on T002 because it extends the same standard document.
- **User Story 3 (Phase 5)**: T004 depends on T003 because it completes the same standard document. T005 and T006 can proceed in parallel after the target path is established by T002. T007 depends on T004, T005, and T006.

### User Story Dependencies

- **US1 (P1)**: Begins after T001; no dependency on another user story.
- **US2 (P2)**: Follows US1 to extend the same standard file.
- **US3 (P3)**: Follows US2 for the standard's Spec Kit section; its two separate discoverability links can be edited in parallel once T002 establishes the target path.

### Parallel Opportunities

- T005 and T006 touch different files and can run in parallel after T002.
- Other standard-content tasks edit the same file and remain sequential.

## Parallel Example: User Story 3

```text
Task: T005 Link docs/standards/logging.md from docs/standards/README.md
Task: T006 Keep the Logging link in .agents/skills/onyx-standards/SKILL.md
```

## Implementation Strategy

### MVP First (User Story 1)

1. Complete T001 to confirm source requirements and current document conventions.
2. Complete T002 to publish the core event and data-safety guidance in `docs/standards/logging.md`.
3. Review the US1 independent test criteria before adding later-story content.

### Incremental Delivery

1. Add the applicable audit, production, and CLI guidance with T003.
2. Add Spec Kit guidance with T004.
3. Update both entry points with T005 and T006, in parallel when practical.
4. Complete T007 to verify coverage, consistency, and changed local references.
