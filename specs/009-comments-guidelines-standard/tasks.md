---
description: "Dependency-ordered implementation tasks for the comments guidelines standard"
---

# Tasks: Comments Guidelines Standard

**Input**: [Design documents](./)

**Scale note**: This change covers one standard and two navigation pages. The three tasks can be assigned independently by file.

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [quickstart.md](./quickstart.md)

**Tests**: No automated test tasks are requested for this static documentation change. Validate content and local links directly, and run any applicable repository documentation check.

**Organization**: Tasks are grouped by user story and ordered into dependency waves. Each planned Markdown file has one owner phase.

## Phase 1: Setup

**Purpose**: No shared project setup is needed for this documentation-only change.

## Phase 2: Foundational

**Purpose**: No runtime infrastructure or shared prerequisite is needed.

## Phase 3: User Story 1 — Publish consistent comments guidance (Priority: P1, MVP)

**Files**: `docs/standards/comments-guidelines.md`, `docs/standards/README.md`, `docs/standards/documentation-ai.md`

### Tests

No test files are needed. The specification requests direct documentation and link validation rather than automated tests.

### Implementation

**Wave 1 — independent (different files):**

- [X] **T001** [P] [US1] Write the standard with comment purpose and placement, API contract detail, traceable TODOs and workarounds, stale-comment maintenance, tests/scripts/configuration/examples guidance, sensitive-value prohibition, .NET-scoped XML documentation, and Spec Kit artifact placement in `docs/standards/comments-guidelines.md` (FR-001–FR-008)
- [X] **T002** [P] [US1] Add a standards index entry linking to the new standard in `docs/standards/README.md` (FR-009)
- [X] **T003** [P] [US1] Add a relevant link to the new standard in `docs/standards/documentation-ai.md` (FR-009)

## Final Phase: Polish & Cross-Cutting Validation

**Purpose**: Verify requirements, link targets, and alignment across the completed documentation.

**Wave 1 — independent validation:**

- [X] **T004** Validate the three owned documents against FR-001–FR-010 and each Jira acceptance criterion; verify all new or changed local Markdown links resolve to intended existing files and run the repository-approved documentation check, recording any unavailable check in the implementation report in `specs/009-comments-guidelines-standard/quickstart.md` (SC-001–SC-004)

## Dependencies & Execution Order

T001–T003 have no dependencies and can proceed in parallel; T004 depends on all three. Setup and Foundational have no work. User Story 1 plus T004 is the MVP.
