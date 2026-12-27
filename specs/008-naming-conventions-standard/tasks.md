---
description: "Implementation tasks for the Naming Conventions Standard"
---

# Tasks: Naming Conventions Standard

**Input**: [Design documents](./)

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

**Tests**: No automated test tasks are requested; this documentation feature is verified through content and link review.

**Organization**: Tasks are grouped by user story to enable independent implementation and review.

## Phase 1: Setup

**Purpose**: Confirm the documentation destinations and applicable guidance before editing.

- [X] T001 Review the feature requirements, design decisions, and existing standards structure in `specs/008-naming-conventions-standard/spec.md`, `specs/008-naming-conventions-standard/plan.md`, `docs/standards/README.md`, and `docs/standards/coding.md`

## Phase 2: Foundational

**Purpose**: No shared infrastructure is needed; the feature consists of three documentation files.

## Phase 3: User Story 1 - Find naming guidance (Priority: P1) MVP

**Goal**: Publish the companion standard and make it reachable from both existing standards entry points.

**Independent Test**: Follow the naming link in each entry point and confirm both resolve to `docs/standards/naming-conventions.md`.

- [X] T002 [US1] Create `docs/standards/naming-conventions.md` with the standard title, purpose, and authority language consistent with the constitution and standards index
- [X] T003 [P] [US1] Add a direct relative link to `./naming-conventions.md` in the topics list in `docs/standards/README.md` (depends on T002)
- [X] T004 [P] [US1] Add a direct relative link to `./naming-conventions.md` in the related standards section of `docs/standards/coding.md` (depends on T002)

**Checkpoint**: Both links identify the same published standard path.

## Phase 4: User Story 2 - Choose clear names within the project (Priority: P1)

**Goal**: Give ecosystem-aware guidance for terminology, intent, side effects, casing, paths, and test names.

**Independent Test**: Review the naming standard against the story acceptance scenarios and confirm its general guidance defers to supported ecosystem and repository conventions, while .NET examples are explicitly scoped.

- [X] T005 [US2] Add domain terminology, roles, predicates, operation intent and side effects, casing, repository paths, and behavior-focused test naming guidance to `docs/standards/naming-conventions.md` (depends on T002; coordinate edits to this file)
- [X] T006 [US2] Add ecosystem and repository convention precedence and label every .NET-specific project, namespace, identifier, and test convention as .NET guidance in `docs/standards/naming-conventions.md` (depends on T005; coordinate edits to this file)

**Checkpoint**: A reviewer can assess representative names and identify which conventions apply to the repository ecosystem.

## Phase 5: User Story 3 - Rename an externally referenced name safely (Priority: P2)

**Goal**: Define review and artifact-alignment steps for intentional changes to names consumers depend on.

**Independent Test**: Review the guidance for consumer/reference inventory, compatibility assessment, migration or alias decisions, and alignment of affected Spec Kit artifacts.

- [X] T007 [US3] Add consumer/reference inventory, compatibility assessment, and migration or alias decision guidance for deliberate public renames to `docs/standards/naming-conventions.md` (depends on T006; coordinate edits to this file)
- [X] T008 [US3] Add requirements for recording intentional public-name changes and compatibility implications in the owning specification or design artifact and aligning affected feature contracts and references in `docs/standards/naming-conventions.md` (depends on T007; coordinate edits to this file)

**Checkpoint**: A reviewer can trace a proposed public rename through consumers, compatibility choices, and relevant feature artifacts.

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Verify requirements, authority, examples, and discoverability links across all deliverables.

- [X] T009 Review `docs/standards/naming-conventions.md` against FR-001 through FR-007 and FR-009 in `specs/008-naming-conventions-standard/spec.md`, confirming MUST/SHOULD authority and ecosystem-scoped examples (depends on T005-T008)
- [X] T010 Verify the links in `docs/standards/README.md` and `docs/standards/coding.md` resolve with exact path casing to `docs/standards/naming-conventions.md`, and review the three changed documentation locations against FR-001 through FR-009 and SC-001 through SC-004 in `specs/008-naming-conventions-standard/spec.md` (depends on T003-T009)

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies.
- **Foundational (Phase 2)**: No tasks; no infrastructure prerequisite exists.
- **User Stories (Phase 3+)**: Depend on Setup. Stories 1 and 2 can proceed independently; Story 3 can proceed independently after Setup because its instructions extend the same standard without depending on the discovery links.
- **Polish (Phase 6)**: Depends on all user story tasks.

### User Story Dependencies

- **User Story 1 (P1)**: Starts after Setup; no dependency on other stories. T002, T003, and T004 target separate files and may run in parallel.
- **User Story 2 (P1)**: Starts after Setup; no dependency on other stories. T005 and T006 edit the same file and run sequentially after T002, or may be combined with T002 as one standard-authoring task group.
- **User Story 3 (P2)**: Starts after Setup; no dependency on other stories. T007 and T008 edit the same file and run sequentially after T002, or may be combined with the standard-authoring task group.

### Parallel Opportunities

- T003 and T004 can run in parallel with each other and with standard authoring after T002 establishes the target document.
- T005, T006, T007, and T008 share `docs/standards/naming-conventions.md`; keep them sequential or assign them as one coordinated authoring task to avoid conflicting edits.
- Story-level review may be performed independently after the standard and links exist; final T009 and T010 remain after all content tasks.

## Parallel Example: User Story 1

```text
After T002 establishes the target path:
Task: Add the naming topic link in docs/standards/README.md (T003)
Task: Add the naming companion link in docs/standards/coding.md (T004)
```

## Implementation Strategy

### MVP First (User Story 1)

1. Complete Setup.
2. Create the standard and add both links (T002-T004).
3. Independently verify both links reach the same target.

### Incremental Delivery

1. Complete the P1 discovery outcome.
2. Add and review the P1 ecosystem-aware naming guidance.
3. Add and review P2 public-name compatibility and artifact-alignment guidance.
4. Complete the cross-cutting requirements and link review.
