# Tasks: Testing Guidelines Standard

**Input**: Design documents in this directory: `spec.md`, `plan.md`, `research.md`, `data-model.md`, and `quickstart.md`.

**Prerequisites**: `plan.md` and `spec.md` (required); `research.md`, `data-model.md`, and `quickstart.md` reviewed.

**Tests**: No automated application tests are requested. Tasks cover documentation review, links, examples, requirement traceability, and read-only merge compatibility.

**Organization**: Tasks are grouped by the three user stories in priority order. As all stories deliver parts of the same documentation-only feature, the shared documentation foundation precedes story work and the final cross-cutting checks follow it.

## Phase 1: Setup

**Purpose**: Confirm the documentation surfaces and planned scope before editing.

- [X] T001 [P] Inspect `docs/standards/testing.md`, `docs/standards/README.md`, and `.agents/skills/onyx-standards/SKILL.md` against `specs/013-testing-guidelines-standard/data-model.md` and record the existing critical-workflow bullet verbatim for preservation (FR-010, SC-001)
- [X] T002 [P] Review `specs/013-testing-guidelines-standard/quickstart.md` and identify available repository-approved documentation and Git validation commands (SC-001–SC-004)

## Phase 2: Foundational

**Purpose**: Establish the canonical topic and its navigation before completing independent guidance outcomes.

- [X] T003 Update `docs/standards/testing.md` with the cross-stack scope, observable-behaviour testing, practical alternatives to automation, and critical-workflow success and failure guidance (FR-001–FR-003, SC-002, SC-004)
- [X] T004 Update `docs/standards/README.md` to link the testing entry to `./testing.md` and `.agents/skills/onyx-standards/SKILL.md` to link the testing topic to `../../../docs/standards/testing.md` (FR-010, SC-001)

## Phase 3: User Story 1 - Select useful verification (Priority: P1) 🎯 MVP

**Goal**: Give contributors proportionate, behaviour-focused guidance for changes and clear alternative evidence when automation is impractical.

**Independent Test**: Review `docs/standards/testing.md` and confirm a contributor can choose relevant checks for a behaviour change, defect, refactor, or impractical-to-automate scenario and identify the required evidence.

- [X] T005 [US1] Complete the scope, observable outcome, critical workflow success/failure, practical TDD, defect regression, and refactor behaviour-preservation guidance in `docs/standards/testing.md` (FR-001–FR-004, SC-002, SC-004)
- [X] T006 [US1] Add unit, integration, contract, end-to-end, performance/resource, and manual verification selection guidance to `docs/standards/testing.md`, scaled to risk and without implying a universal coverage threshold (FR-005, FR-008, SC-002–SC-004)

## Phase 4: User Story 2 - Review repeatability and test scope (Priority: P2)

**Goal**: Help reviewers assess whether tests are meaningful, repeatable, appropriately isolated, and transparent when flaky.

**Independent Test**: Review `docs/standards/testing.md` and confirm guidance covers readable scenarios, deterministic independent execution, controlled dependencies, intended local/PR/CI/release use, and quarantine details.

- [X] T007 [US2] Add readable scenario, deterministic fixture, order independence, controlled time/randomness/shared state, test-double boundary, and isolated dependency-environment guidance to `docs/standards/testing.md` (FR-006, SC-002–SC-003)
- [X] T008 [US2] Document local, pull request, CI, and release check selection and require flaky-check quarantine records to state reason, owner, and restoration condition in `docs/standards/testing.md` (FR-007, SC-002–SC-003)
- [X] T009 [US2] Document accurate passed, failed, blocked, omitted, and manual outcome reporting and the use of coverage to find gaps without substituting percentages for test-quality review in `docs/standards/testing.md` (FR-008, SC-002–SC-004)

## Phase 5: User Story 3 - Trace planned evidence to acceptance criteria (Priority: P3)

**Goal**: Connect Spec Kit acceptance criteria, planned verification, implementation/evidence tasks, and reported results.

**Independent Test**: Review `docs/standards/testing.md` and verify a reviewer can trace acceptance criteria in a specification through the plan and tasks to implementation evidence and results.

- [X] T010 [US3] Add Spec Kit guidance assigning observable acceptance criteria to the specification, verification approach and environments/dependencies to the plan, and test/evidence tasks alongside implementation tasks in `docs/standards/testing.md` (FR-009, SC-002–SC-004)
- [X] T011 [US3] Ensure the standards index and `onyx-standards` skill still resolve to the same canonical testing topic after the guidance updates (FR-010, SC-001)

## Phase 6: Polish & Cross-Cutting Validation

**Purpose**: Check requirement completeness, documentation quality, and compatibility with the independently planned OK-11 change.

- [X] T012 [P] Review every section of `docs/standards/testing.md` against FR-001–FR-009 and SC-002–SC-004, confirm the captured critical-workflow bullet remains unchanged, and check changed Markdown links and examples (FR-001–FR-009, SC-002–SC-004)
- [X] T013 [P] Verify both navigation targets from `docs/standards/README.md` and `.agents/skills/onyx-standards/SKILL.md` resolve to `docs/standards/testing.md` and run `git diff --check` (FR-010, SC-001–SC-004)
- [X] T014 Preview the merge of `feat/OK-12-testing-guidelines-standard` and `feat/OK-11-error-handling-standard` with read-only three-way `git merge-tree` checks in both argument orders; inspect each resulting `docs/standards/testing.md` for no conflict, the OK-11 error-handling cross-reference, and all OK-12 additions (FR-003, FR-010, SC-001–SC-004)

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies; T001 and T002 may run in parallel because both are read-only.
- **Foundational (Phase 2)**: Depends on Setup; T003 establishes the topic content and T004 establishes its navigation.
- **User Stories (Phases 3–5)**: Depend on the documentation surfaces being identified and updated. Complete in priority order P1 → P2 → P3 because the standard is one shared topic, though review of distinct sections can be parallel after the shared file edits are integrated.
- **Polish (Phase 6)**: Depends on all story guidance being present. T012 and T013 may run in parallel; T014 requires both branch tips and verifies the combined result without changing branches or worktrees.

### User Story Dependencies

- **User Story 1 (P1)**: Depends on foundational setup; MVP scope is T005–T006.
- **User Story 2 (P2)**: Depends on foundational setup; can be reviewed independently but shares `docs/standards/testing.md` with US1.
- **User Story 3 (P3)**: Depends on foundational setup; can be reviewed independently but shares `docs/standards/testing.md` with US1 and US2.

### Parallel Opportunities

- T001 and T002 are independent read-only setup tasks.
- T012 and T013 validate separate requirement/link concerns and may run in parallel after content is complete.
- Do not edit the same `docs/standards/testing.md` concurrently. T014 is read-only and must be run in both merge argument orders.

## Implementation Strategy

### MVP First

1. Complete Setup and Foundational phases.
2. Complete User Story 1 tasks T005–T006.
3. Review the US1 independent test and retain the critical-workflow success/failure requirement.
4. Complete US2 and US3, then run all Phase 6 checks.

### Incremental Delivery

Complete the shared topic and navigation, then add P1 verification guidance, P2 repeatability and scope guidance, and P3 Spec Kit traceability. Finish with requirement/link/example checks and both read-only merge previews.

## Notes

- Every task follows the required `- [ ] T### [P?] [US?] Description with file path` checklist shape; setup, foundational, and polish tasks intentionally have no story label.
- Story task labels map to `spec.md`; cited FR and SC identifiers make requirement traceability explicit.
- Tests are not requested for the documentation deliverable. Documentation, link, example, whitespace, and compatibility checks are specified instead.
- No data-model constrained fields, contracts, or runtime entities apply.

## Implementation Validation

- Reviewed FR-001 through FR-010 and SC-001 through SC-004 against the testing topic and its existing navigation links. The links resolve to the canonical topic and its constitution reference resolves to Principle III.
- Verified the critical-workflow bullet and neighbouring requirements against HEAD. Read-only three-way previews against OK-11 passed in both orders and retained the OK-11 error-handling cross-reference and all OK-12 guidance.
- `git diff --check` passed. The repository has no dedicated Markdown or link checker. The application build, runtime test suites, performance tests and coverage measurement do not apply to this Markdown-only change.
