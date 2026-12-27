---
description: "Actionable task list for the Clean Code Standard feature"
---

# Tasks: Clean Code Standard

**Input**: [Design documents](./)

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [quickstart.md](./quickstart.md)

**Tests**: No runtime tests apply. The specification asks for documentation walkthroughs and local Markdown link review; verification tasks below cover those checks.

**Organization**: Tasks are grouped by user story. Setup and foundational phases have no tasks because the plan adds no runtime code, dependencies, infrastructure, or interfaces.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization

No setup tasks are required for this documentation-only feature.

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared prerequisites for user stories

No foundational tasks are required; the existing standards structure and discovery paths are in place.

## Phase 3: User Story 1 - Apply shared coding guidance (Priority: P1) - MVP

**Goal**: Expand the coding topic into stack-neutral, actionable guidance for clear responsibilities, intent, dependencies, abstractions, boundaries, values, errors, and async work.

**Independent Test**: Walk through a small behaviour change and refactor in a documented stack. Confirm the topic distinguishes shared requirements from recommendations and labels stack-specific examples.

- [X] T001 [US1] Expand the baseline and recommended-practice sections in `docs/standards/coding.md` with cohesive responsibilities, intent-revealing names, explicit dependencies and side effects, proportionate abstractions, and directions to consuming-repository instructions and adopted standards.
- [X] T002 [US1] Add boundary guidance in `docs/standards/coding.md` for validation, required and absent values, contracts, failure behaviour, and asynchronous work; label the existing C# example as applicable only to .NET projects.

**Checkpoint**: The topic gives contributors stack-neutral guidance for ordinary changes and makes example applicability clear.

## Phase 4: User Story 2 - Make focused, compatible changes (Priority: P2)

**Goal**: Help contributors preserve observable behaviour during refactors and assess intentional contract or persistent-data changes.

**Independent Test**: Walk through a behaviour-preserving refactor and a separately identified public-contract change; confirm the guidance identifies expected behaviour, compatibility work, verification, and reporting limits.

- [X] T003 [US2] Add focused-change and compatibility guidance to `docs/standards/coding.md`, covering preserved observable behaviour during refactoring and assessment of compatibility, migration impact, recovery, and affected documentation for intended contract or persistent-data changes.
- [X] T004 [US2] Add verification guidance to `docs/standards/coding.md` for deterministic behaviour-focused checks, practical defect regression tests, and accurate reporting of passed, failed, blocked, omitted, or impractical automation with alternative evidence.

**Checkpoint**: A reader can distinguish an intended behaviour change from a refactor and describe suitable evidence for each.

## Phase 5: User Story 3 - Find the standard and related guidance (Priority: P3)

**Goal**: Preserve discovery through the standards index and Onyx standards skill, link to relevant local specialist topics, and explain Spec Kit artifact roles.

**Independent Test**: Follow coding links from the index and skill, follow specialist links from the coding topic, and confirm Spec Kit roles are stated accurately.

- [X] T005 [US3] Add or confirm resolving links in `docs/standards/coding.md` to the existing repository architecture, testing, error handling, logging, security and configuration, and contracts and compatibility topics.
- [X] T006 [P] [US3] Confirm the Coding entry in `docs/standards/README.md` resolves to `docs/standards/coding.md`; correct the entry only if needed.
- [X] T007 [P] [US3] Confirm the coding and refactoring route in `.agents/skills/onyx-standards/SKILL.md` resolves to `docs/standards/coding.md`; correct the route only if needed.
- [X] T008 [US3] Add guidance to `docs/standards/coding.md` identifying `spec.md` as requirements and acceptance criteria, `plan.md` as design boundaries and standards decisions, and `tasks.md` as implementation and verification work for Spec Kit projects.

**Checkpoint**: Contributors can reach the topic from both existing entry points, follow relevant specialist guidance, and identify Spec Kit artifact responsibilities.

## Phase 6: Polish and Cross-Cutting Verification

**Purpose**: Validate the delivered documentation against the feature criteria.

- [X] T009 Run the local Markdown link check from `specs/007-clean-code-standard/quickstart.md` against `docs/standards/coding.md`, `docs/standards/README.md`, and `.agents/skills/onyx-standards/SKILL.md`; resolve broken local links.
- [X] T010 Walk through the focused refactor, intended contract change, blocked-check, Spec Kit artifact, and stack-applicability scenarios in `specs/007-clean-code-standard/quickstart.md`; confirm the published guidance supports each without adding project-specific requirements.

## Dependencies & Execution Order

### Phase Dependencies

- Setup and foundational phases require no work for this documentation-only feature.
- User stories are sequenced in priority order because US1, US2, and US3 refine the same coding topic in `docs/standards/coding.md`.
- The index and skill entry-point tasks T006 and T007 can run in parallel with each other and with coding-topic work because they touch separate files.
- Polish verification follows all story tasks.

### User Story Dependencies

- **User Story 1 (P1)**: Starts immediately; no dependencies.
- **User Story 2 (P2)**: Follows US1 because both edit `docs/standards/coding.md`.
- **User Story 3 (P3)**: Follows US2 for coding-topic edits. T006 and T007 are independently parallelizable checks of existing entry points.

### Parallel Opportunities

- T006 and T007 can run in parallel because they inspect different files.
- T001 and T002, T003 and T004, and T005 and T008 share `docs/standards/coding.md` and should be completed sequentially to avoid edit conflicts.

## Parallel Example: User Story 3

```text
Task: T006 Confirm the Coding entry in docs/standards/README.md resolves to docs/standards/coding.md
Task: T007 Confirm the coding route in .agents/skills/onyx-standards/SKILL.md resolves to docs/standards/coding.md
```

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete T001 and T002 in `docs/standards/coding.md`.
2. Walk through a small behaviour change and refactor in a repository with a documented stack.
3. Confirm shared guidance and the stack-specific example are distinguishable.

### Incremental Delivery

1. Complete US1 for the shared coding baseline.
2. Add US2 guidance for focused changes, compatibility, and verification.
3. Add US3 specialist links and Spec Kit artifact roles while confirming both existing discovery paths.
4. Complete T009 and T010 against the quickstart scenarios.
