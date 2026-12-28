---
description: "Dependency-ordered implementation tasks for the OnyxKit PowerShell Bootstrapper"
---

# Tasks: OnyxKit PowerShell Bootstrapper

**Input**: Design documents in this feature directory: `spec.md`, `plan.md`, `research.md`, `data-model.md`, and `quickstart.md`.

**Prerequisites**: `plan.md` and `spec.md`; `research.md`, `data-model.md`, and `quickstart.md` inform the implementation and verification.

**Tests**: Verification tasks are required by FR-014 and the plan. Use the repository's standalone PowerShell test style, isolated Git fixtures, and a controllable source boundary; do not add a test framework dependency.

**Organization**: Tasks are grouped by user story. The single production script is shared across stories, so its implementation tasks are sequential. The isolated test harness is a foundational prerequisite.

## Phase 1: Setup

**Purpose**: Establish the planned utility and focused verification locations.

- [X] T001 Create the bootstrapper test directory and standalone test entry point following the existing test-script conventions in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T002 Define disposable Git target and controlled source fixtures, deterministic payload revisions, and injectable failure points in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Build deterministic public-entry-point checks before implementing story behavior.

- [X] T003 Add test helpers for target snapshots, SHA-256 comparisons, redirected input, captured output, and `.git` metadata checks in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T004 Add fixture controls for pinned `main`/`develop` resolution, archive payload validation, link entries, and injected write or rollback failures in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

**Checkpoint**: The harness can create and inspect isolated repositories and control source and filesystem outcomes.

---

## Phase 3: User Story 1 - Initialise a repository (Priority: P1) 🎯 MVP

**Goal**: Initialise an existing writable local Git repository with the complete documented payload from one resolved source revision, without changing unrelated files or Git metadata.

**Independent Test**: From the script's public `-Init` entry point and interactive Initialise choice, verify a valid complete install, one reported source SHA, exact mapped payload, required-only directory creation, and unchanged unrelated files and `.git` metadata.

### Tests for User Story 1

- [X] T005 [US1] Cover valid `-Init`, interactive Initialise dispatch, target validation, pinned `main` resolution and reported SHA, and exact payload destinations in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T006 [US1] Cover invalid or missing Git targets, unresolved `main` with `develop` fallback, unresolved source, incomplete or unsafe pinned payload, and zero target changes on retrieval or validation failure in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T007 [US1] Cover initialisation destination collisions, complete conflict reporting before writes, and preservation of unrelated files and `.git` metadata in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

### Implementation for User Story 1

- [X] T008 [US1] Add the reference banner and opt-in logging lifecycle, `-Init`/`-Update` parameter validation, target Git-root and writability checks, one-time `main` resolution with `develop` fallback only on resolution failure, pinned archive staging, payload mapping validation, and initialise conflict preflight in `build/Start-OnyxKitBootstrapper.ps1`.
- [X] T009 [US1] Implement staged initialise writes, required-directory creation, file backups, atomic installation record publication, compensating rollback, and actionable failure or residual-recovery reporting in `build/Start-OnyxKitBootstrapper.ps1`.

**Checkpoint**: User Story 1 scenarios pass independently through both switch and interactive selection.

---

## Phase 4: User Story 2 - Update an existing installation (Priority: P1)

**Goal**: Refresh unchanged managed files from a single source revision while preserving local edits, conflicts, unrelated files, and Git metadata.

**Independent Test**: Initialise a fixture, change its source revision, edit one managed file, and verify eligible assets update while the local edit remains intact and is reported before writes; verify identical repeats are no-ops and missing or invalid installation state is handled conservatively.

### Tests for User Story 2

- [X] T010 [US2] Cover update dispatch, missing-installation refusal, valid installation record parsing, changed-source refresh, revision reporting, and identical repeat-run no-op behavior in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T011 [US2] Cover per-target baseline hashes, local-edit and invalid-state conflicts, all-conflicts-before-writes reporting, preservation of conflict files, and continued conflict recognition on a later update in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T012 [US2] Cover failures during replacement and state publication, successful rollback, rollback failure residual paths and recovery guidance, and unchanged unrelated files and `.git` metadata in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

### Implementation for User Story 2

- [X] T013 [US2] Implement update state validation, prior-baseline conflict detection, no-op detection, eligible-file refresh, and manifest preservation for unresolved conflict files in `build/Start-OnyxKitBootstrapper.ps1`.
- [X] T014 [US2] Complete transaction rollback and recovery reporting across payload replacement and installation-record publication failures in `build/Start-OnyxKitBootstrapper.ps1`.

**Checkpoint**: User Story 2 tests pass independently, including local edit, repeat-run, and write-failure scenarios.

---

## Phase 5: User Story 3 - Choose or cancel an action (Priority: P2)

**Goal**: Offer Initialise, Update, and Cancel when no action switch is supplied, with switch and interactive paths sharing behavior.

**Independent Test**: Exercise each interactive choice; compare Initialise and Update outcomes with their switch-driven behavior and verify Cancel leaves target state unchanged. Verify redirected input works with either switch and is rejected safely without one.

### Tests for User Story 3

- [X] T015 [US3] Cover interactive Initialise, Update, Cancel, invalid or exhausted prompt input, redirected `-Init` and `-Update`, and no-switch redirected-input rejection in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T016 [US3] Cover simultaneous switches failing before target or source access and verify prompt, help, completion, opt-in logging, and safe failure output contracts in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

### Implementation for User Story 3

- [X] T017 [US3] Implement the Initialise/Update/Cancel prompt and shared action dispatch, no-prompt switch path, redirected-input rejection without a switch, and user-facing OnyxKit help and completion text in `build/Start-OnyxKitBootstrapper.ps1`.
- [X] T018 [US3] Preserve the reference script's session correlation, opt-in JSON/text logging and failure latches while adapting event names and redacting sensitive source or exception details in `build/Start-OnyxKitBootstrapper.ps1`.

**Checkpoint**: All public action paths produce the same behavior and cancellation leaves the target untouched.

---

## Final Phase: Polish & Cross-Cutting Concerns

**Purpose**: Verify requirements, compatibility, documentation, and failure behavior across the complete utility.

- [X] T019 [P] Add a test-to-requirement and acceptance-scenario coverage summary covering FR-001 through FR-014 and all three user stories in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [X] T020 Update the implemented fixture controls, exact test command, observed Windows PowerShell 5.1 host prerequisites, and any remaining runtime limitations in `specs/014-powershell-bootstrapper/quickstart.md`.
- [X] T021 Run the focused test suite under Windows PowerShell 5.1 and record outcomes for interactive, redirected, conflict, repeat-run, source-failure, write-failure, rollback, and logging scenarios in `specs/014-powershell-bootstrapper/quickstart.md`.
- [X] T022 Run `git diff --check` and review `build/Start-OnyxKitBootstrapper.ps1`, `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`, and `specs/014-powershell-bootstrapper/quickstart.md` against applicable standards; record any unsupported check as a verification limitation in `specs/014-powershell-bootstrapper/quickstart.md`.

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies; establishes the focused test entry point and fixtures.
- **Foundational (Phase 2)**: Depends on Setup; provides reusable deterministic harness support and blocks story verification.
- **User Story 1 (Phase 3)**: Depends on Foundational; provides the initial payload path and common script flow.
- **User Story 2 (Phase 4)**: Depends on User Story 1's source staging, payload mapping, and installation record.
- **User Story 3 (Phase 5)**: Depends on the shared switch action paths from User Stories 1 and 2.
- **Polish (Final Phase)**: Depends on all stories; verifies complete acceptance coverage and PowerShell 5.1 behavior.

### User Story Dependencies

- **User Story 1 (P1)**: MVP; no story dependency.
- **User Story 2 (P1)**: Depends on User Story 1's manifest and managed-file baseline.
- **User Story 3 (P2)**: Depends on both action paths so the prompt can dispatch to their established behavior.

### Parallel Opportunities

- Tasks T003-T007, T010-T012, and T015-T016 all update one test file and should be integrated sequentially by one worker.
- T019 and T020 can be prepared independently after implementation behavior is stable; runtime validation T021 and final review T022 follow.

### Within Each User Story

- Write the story's focused behavior checks before implementing that story.
- Keep production script changes ordered because each story extends the same single entry point and lifecycle.
- Run the story's independent test criteria before moving to the next story.

## Parallel Example: Cross-cutting final tasks

```text
Task T019: Add the coverage summary in tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1
Task T020: Update runtime commands and limitations in specs/014-powershell-bootstrapper/quickstart.md
```

These tasks touch separate files and can proceed independently once implementation behavior is stable.

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete setup and foundational fixture work.
2. Complete User Story 1 and validate interactive and unattended initialisation independently.
3. Add User Story 2 to support safe repeat updates and local conflict preservation.
4. Add User Story 3 to complete interactive choices and switch contracts.
5. Run the complete FR-014 suite on Windows PowerShell 5.1 and review remaining standards checks.

### Incremental Delivery

1. Establish isolated fixtures and source controls.
2. Deliver and verify initialisation as the MVP.
3. Add and verify update semantics, baseline tracking and rollback.
4. Add and verify interactive action selection and cancellation.
5. Complete cross-cutting compatibility, documentation and focused validation.

## Phase 6: Convergence

- [X] T023 Decode Git's worktree root as UTF-8 independently of the console code page and verify a non-ASCII repository path on Windows PowerShell 5.1 per FR-006, FR-013, and US1 acceptance scenario 1 (partial).
