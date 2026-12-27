---
description: "Ordered implementation tasks for the Error-Handling Standard"
---

# Tasks: Error-Handling Standard

**Input**: [Design documents](./): [specification](./spec.md), [plan](./plan.md), [research](./research.md), [quickstart](./quickstart.md), and [standard consumption contract](./contracts/standard-consumption.md)

**Prerequisites**: plan.md and spec.md; research.md, quickstart.md, and contracts/standard-consumption.md

**Tests**: No automated test tasks are included because the specification requests a documentation-only standard. Use the representative scenario review and documentation checks in quickstart.md.

**Organization**: Tasks are grouped by the three specification user stories and ordered by their dependencies. This feature changes shared guidance rather than runtime components.

## Phase 1: Setup

**Purpose**: Project initialization

No setup tasks are required. The repository and documentation structure already exist.

## Phase 2: Foundational

**Purpose**: Blocking prerequisites for user stories

No foundational tasks are required. The feature uses existing Markdown standards and introduces no shared runtime or tooling prerequisite.

---

## Phase 3: User Story 1 - Handle a failure safely (Priority: P1) - MVP

**Goal**: Publish guidance for classifying failures, handling them at the right boundary, validating required configuration, and returning safe outcomes that preserve existing caller contracts.

**Independent Test**: Review an invalid-input/business-rejection scenario and an unexpected boundary failure. Identify the expected caller result, handling boundary, preserved cause, safe operator diagnostics, and startup behavior for unusable required configuration.

- [X] T001 [US1] Write `docs/standards/error-handling.md` scope, failure classification, boundary handling, cause preservation, and critical-configuration/startup guidance for FR-001 through FR-003.
- [X] T002 [US1] Add published API and CLI contract preservation, safe caller messages, stable codes and correlation where supported, sensitive-detail exclusions, and boundary logging guidance to `docs/standards/error-handling.md` for FR-004 and FR-005.

**Checkpoint**: Expected and unexpected failures have clear caller outcomes, reporting boundaries, and safe diagnostics.

---

## Phase 4: User Story 2 - Recover from dependency and partial-operation failures (Priority: P1)

**Goal**: Define bounded external-call recovery and safe handling of side effects, partial completion, jobs, and repeatedly failing work.

**Independent Test**: Review a transient dependency timeout and a partially completed job or message. Confirm explicit timeout and overall budget, bounded retry and cancellation behavior, duplicate-effect protection, visible progress, and a supported resume or investigation path.

- [X] T003 [US2] Add explicit external-call timeouts, cancellation propagation where supported, bounded transient-only retries, maximum attempts, backoff/jitter, overall budgets, and distinct exhausted-retry outcomes to `docs/standards/error-handling.md` for FR-006.
- [X] T004 [US2] Add duplicate-effect protection for unknown side-effect outcomes, partial-completion visibility, safe resume/retry, durable job or message status, supported dead-letter handling, bounded investigation, and unsafe-worker stop/restart guidance to `docs/standards/error-handling.md` for FR-007 and FR-008.

**Checkpoint**: Dependency and multi-step failure scenarios expose a bounded, safe recovery path.

---

## Phase 5: User Story 3 - Find and verify the shared guidance (Priority: P2)

**Goal**: Integrate the standard with existing discovery and related guidance, and explain how feature teams record and verify error obligations.

**Independent Test**: Follow the index and skill links to the standard; compare its logging and testing references with the related standards; verify that the standard directs feature-specific expectations to specifications/contracts, handling decisions to plans, and checks to tasks.

- [X] T005 [US3] Add success and material failure-path verification guidance, including applicable contracts, timeout/cancellation, retry exhaustion, duplicate prevention, partial failure, job recovery, sensitive-data exclusion, and correlation checks, to `docs/standards/error-handling.md` for FR-009.
- [X] T006 [P] [US3] Add a topic link to `docs/standards/error-handling.md` in `docs/standards/README.md` for FR-011.
- [X] T007 [P] [US3] Align `docs/standards/logging.md` with the new standard's reporting-boundary, safe structured context, correlation, and duplicate-reporting guidance for FR-005 and FR-011.
- [X] T008 [P] [US3] Align `docs/standards/testing.md` with verification of critical success and material failure paths, sensitive details, correlation, and documentation-only checks for FR-009 and FR-011.
- [X] T009 [P] [US3] Add `docs/standards/error-handling.md` to the relevant topic selection and external-failure, timeout, retry, and job guidance in `.agents/skills/onyx-standards/SKILL.md` for FR-011.
- [X] T010 [US3] Document where feature-specific caller-visible errors, timeout/recovery expectations, partial-success semantics, handling decisions, and verification work belong in `docs/standards/error-handling.md` for FR-010.

**Checkpoint**: Contributors can find the standard and trace feature-specific expectations and checks through the named guidance entry points.

---

## Phase 6: Polish and cross-cutting validation

**Purpose**: Verify requirement coverage, representative scenarios, links, and the documentation patch.

- [X] T011 Review `docs/standards/error-handling.md`, `docs/standards/README.md`, `docs/standards/logging.md`, `docs/standards/testing.md`, and `.agents/skills/onyx-standards/SKILL.md` against FR-001 through FR-011 and the representative acceptance scenarios in `specs/012-error-handling-standard/spec.md`; follow `specs/012-error-handling-standard/quickstart.md` and record any unavailable check.

## Dependencies and Execution Order

### Phase dependencies

- Setup and Foundational have no work for this documentation-only feature.
- User Story 1 establishes the standard in `docs/standards/error-handling.md`.
- User Story 2 extends that same standard after User Story 1.
- User Story 3 completes the standard and its integrations after User Stories 1 and 2.
- Polish validation follows all story tasks.

### User story dependencies

- **US1 (P1)**: No dependencies; establishes the normative guidance and MVP.
- **US2 (P1)**: Depends on US1 because both add ordered sections to `docs/standards/error-handling.md`.
- **US3 (P2)**: Depends on US1 and US2 so links and related guidance align with the completed standard.

### Parallel opportunities

- T006, T007, T008, and T009 edit separate files and can run in parallel after T001-T004 establish the standard's content.
- T005 and T010 edit the same standard file and should run in the listed order.
- T011 depends on all preceding tasks.

## Implementation Strategy

1. Complete US1 as the MVP: failure classification, boundary handling, startup behavior, and safe caller contracts.
2. Complete US2 to define timeout, retry, duplicate-effect, and partial-recovery obligations.
3. Complete US3 to finish verification and Spec Kit guidance, then integrate the index, logging and testing standards, and skill.
4. Run the documentation scenario, reference, requirement-coverage, and patch checks from `specs/012-error-handling-standard/quickstart.md`.

**Traceability**: US1 covers FR-001-FR-005; US2 covers FR-006-FR-008; US3 covers FR-009-FR-011. SC-001 is checked by T011's FR coverage review; SC-002 by the reference checks in T006/T009 and T011; SC-003 by T007/T008 and T011; SC-004 by the independent scenario reviews for US1 and US2 and the link/consistency review for US3.
