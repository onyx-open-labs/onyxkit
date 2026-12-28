---
description: "Implementation tasks for the README Guidelines Standard"
---

# Tasks: README Guidelines Standard

**Input**: [Design documents](./) — `spec.md`, `plan.md`, `research.md`, and `quickstart.md`

**Prerequisites**: `plan.md` and `spec.md` (required); `research.md` and `quickstart.md` (available)

**Tests**: No automated test tasks are included because the specification does not request TDD or new automated tests. Documentation coverage and changed-link checks are included as validation work.

**Organization**: Tasks are grouped by user story. The two stories can be implemented independently in distinct documentation files, then verified together.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel because the task edits a different file and has no unfinished task dependency.
- **[Story]**: Maps implementation tasks to the user stories in `spec.md`.
- Every task names its exact repository path.

## Phase 1: Setup

**Purpose**: No project initialization is needed for this documentation-only change; the existing repository and Spec Kit feature structure are in place.

## Phase 2: Foundational

**Purpose**: No shared runtime, data, tooling, or infrastructure prerequisite blocks the documentation stories.

## Phase 3: User Story 1 - Create a useful project README standard (Priority: P1) — MVP

**Goal**: Publish cross-project-type guidance for repository overview, safe configuration, supported first use, navigation, applicable operations/support, and accuracy checks.

**Independent Test**: Review `docs/standards/readme-guidelines.md` against FR-001–FR-009 and FR-011. Confirm that a small library or script can remain concise, capability-specific guidance is conditional, secrets use approved setup methods, and concrete instructions are checked against repository evidence.

- [X] T001 [P] [US1] Create `docs/standards/readme-guidelines.md` covering repository purpose and audience, architecture links, prerequisites and first-use steps with expected results, applicable build/test/run guidance, configuration status/defaults and secret safety, repository and agent-instruction navigation, conditional deployment/health/ownership/support/security guidance, repository-grounded accuracy checks, and Spec Kit artifact boundaries.

**Checkpoint**: The standard exists at the specified path and independently covers all standard-content requirements.

## Phase 4: User Story 2 - Navigate maintained project guidance (Priority: P2)

**Goal**: Link readers to the standard from both required guidance locations and direct README-impact assessment to the documentation-maintenance skill.

**Independent Test**: Follow the README-standard link in each required guidance file and confirm both resolve to `docs/standards/readme-guidelines.md`; confirm README-impact assessment names `onyx-docs-maintenance` alongside the standard.

- [X] T002 [P] [US2] Add the README Guidelines Standard to the topic list in `docs/standards/README.md` with a relative link that resolves to `docs/standards/readme-guidelines.md`.
- [X] T003 [P] [US2] Link `docs/standards/documentation-ai.md` to `docs/standards/readme-guidelines.md` and state that README-impact assessment uses it alongside the `onyx-docs-maintenance` skill.

**Checkpoint**: Both navigation references and the maintenance workflow direction are present.

## Final Phase: Polish & Cross-Cutting Validation

**Purpose**: Verify requirements traceability, link targets, consistency, and delivery evidence across the completed documentation.

- [X] T004 Review `docs/standards/readme-guidelines.md`, `docs/standards/README.md`, and `docs/standards/documentation-ai.md` against FR-001–FR-012 and all Jira acceptance criteria; verify every changed local link resolves with matching path case and record any unavailable command/example checks or missing maintainer inputs in the implementation report.

## Dependencies & Execution Order

### Phase Dependencies

- **Setup**: No tasks; repository initialization is already complete.
- **Foundational**: No tasks; there is no shared infrastructure prerequisite.
- **User stories**: T001, T002, and T003 edit separate files and can start after review of the design documents. US2 does not depend on US1 implementation; its links may target the planned standard path.
- **Polish**: T004 depends on T001, T002, and T003.

### User Story Dependencies

- **User Story 1 (P1)**: No dependency on US2; delivers the standard content and is the suggested MVP scope.
- **User Story 2 (P2)**: No dependency on US1 implementation; delivers the two references and maintenance direction independently.

### Parallel Opportunities

- T001, T002, and T003 can run in parallel because each edits a distinct file and none relies on unfinished changes in another.
- T004 is sequential after all three content tasks because it checks cross-file links and combined requirement coverage.

## Parallel Example: Documentation Stories

```text
Task: T001 — create docs/standards/readme-guidelines.md
Task: T002 — update docs/standards/README.md
Task: T003 — update docs/standards/documentation-ai.md
```

## Implementation Strategy

### MVP First

1. Complete T001 for the P1 standard-content outcome.
2. Review it against the US1 independent test and FR-001–FR-009 plus FR-011.
3. Complete T002 and T003 for navigation and maintenance integration.
4. Complete T004 before reporting the documentation change ready for convergence.

### Incremental Delivery

Complete US1 and US2 as separate documentation increments, then run the cross-file traceability and link validation in T004. No application build or test is required by `quickstart.md`.

## Requirement Traceability

| Requirement | Task(s) |
|---|---|
| FR-001–FR-009, FR-011 | T001 |
| FR-010 | T002, T003, T004 |
| FR-012 | T001, T003, T004 |
| SC-001–SC-004 | T004 (with target content created by T001–T003) |
| Jira AC: references resolve | T002, T003, T004 |
| Jira AC: useful, concise, capability-aware content | T001, T004 |
| Jira AC: repository accuracy, secret handling, verification limits | T001, T004 |
| Jira AC: configured agent instructions and Spec Kit navigation | T001, T004 |
