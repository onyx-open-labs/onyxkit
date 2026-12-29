# Tasks: Bootstrapper Constitution Setup

**Input**: [Design documents](./)

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`

**Tests**: Include focused behavior tasks and the planned fresh-project verification because the specification explicitly requires those checks and the plan names the existing standalone PowerShell suite.

**Organization**: Tasks are grouped by user story and ordered into independent waves and explicit join points.

## Phase 1: Setup

**Purpose**: No project or dependency setup is needed; the existing bootstrapper and test harness are the planned entry points.

## Phase 2: Foundational

**Purpose**: No shared infrastructure change is required before the user stories.

## Phase 3: User Story 1 — Install constitution workflow assets (Priority: P1)

**Goal**: One bootstrapper initialization makes all four required constitution workflow assets available.

**Independent Test**: In a standard Spec Kit target, run `Start-OnyxKitBootstrapper.ps1 -Init` and verify the constitution skill, publisher, shared base and template override are installed.

**Files**: `build/Start-OnyxKitBootstrapper.ps1`; `.specify/templates/overrides/constitution-template.md`; `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`

### Tests

**Wave 1 — independent (different files):**

- [X] **T001** [US1] Add isolated bootstrapper assertions that one `-Init` installs the skill, `scripts/Publish-Constitution.ps1`, `docs/constitution/constitution.md`, and `.specify/templates/overrides/constitution-template.md`, that missing required entries fail validation, and that an existing or absent `.specify/memory/constitution.md` remains unchanged or absent without an automatic workflow run · `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`

### Implementation

**⟶ Wait for Wave 1 to finish, then:**

- [X] **T002** [US1] Add the publisher and template override to the curated payload and required-entry inventory while keeping standard Spec Kit core files and the live constitution out of scope · `build/Start-OnyxKitBootstrapper.ps1`; `.specify/templates/overrides/constitution-template.md`

**Checkpoint**: The focused bootstrapper suite proves all four workflow assets are included through the single initialization action.

## Phase 4: User Story 2 — Invoke constitution setup only when requested (Priority: P2)

**Goal**: Bootstrap provisions workflow files while preserving the target's live constitution and requiring explicit invocation.

**Independent Test**: Capture an existing live constitution, bootstrap, and verify byte-for-byte preservation and no automatic workflow run; inspect the installed skill's supported manual invocation.

**Files**: `.agents/skills/onyxkit-constitution/SKILL.md`

### Tests

**Wave 1 — independent (different files):**

- [X] **T003** [US2] Verify the installed skill accepts manual `onyx.constitution` invocation or explicit `$onyxkit-constitution` selection after bootstrap · `.agents/skills/onyxkit-constitution/SKILL.md`

### Implementation

No skill change is planned; the installed skill already supports both manual invocations.

**Checkpoint**: Existing and absent live constitution states remain unchanged after bootstrap, and the installed workflow is available for a maintainer's manual request.

## Phase 5: User Story 3 — Follow the supported setup instructions (Priority: P3)

**Goal**: The README documents standard Spec Kit initialization, one bootstrapper invocation and an optional manual constitution step.

**Independent Test**: Follow the README in an isolated freshly initialized Spec Kit project; verify assets, standard Spec Kit file preservation, unchanged live constitution and installed manual command availability.

**Files**: `README.md`; `specs/016-bootstrapper-constitution-setup/quickstart.md`

### Tests

**Wave 1 — independent (different files):**

- [X] **T004** [P] [US3] Prepare a fresh-project verification checklist covering the README command order, all four installed assets, preservation of standard Spec Kit files, unchanged live constitution and supported manual invocation · `specs/016-bootstrapper-constitution-setup/quickstart.md`

### Implementation

**⟶ Wait for Wave 1 to finish, then:**

- [X] **T005** [US3] Update setup instructions to show standard Spec Kit initialization first, one `Start-OnyxKitBootstrapper.ps1 -Init`, and an optional manually invoked `onyx.constitution` or `$onyxkit-constitution`; remove the separate initializer requirement · `README.md`

**Checkpoint**: A fresh target can follow the documented steps and access the workflow without changing its live constitution automatically.

## Phase 6: Polish & Cross-Cutting Concerns

**Files**: `specs/016-bootstrapper-constitution-setup/validation.md`

**Wave 1 — independent (different files):**

- [X] **T006** Validate the focused PowerShell suite and fresh-project checklist against SC-001 through SC-004, recording actual environment and outcomes · `specs/016-bootstrapper-constitution-setup/validation.md`

## Dependencies & Execution Order

- Phase 1 and Phase 2 have no implementation tasks; Phase 3 is the MVP and precedes Phase 4 and Phase 5 because each later story relies on the installed workflow assets.
- Phase 3: T001 → T002.
- Phase 4: T003; it depends on Phase 3's payload.
- Phase 5: T004 → T005; it depends on Phases 3 and 4 so documentation matches verified behavior.
- Phase 6: T006 follows all stories and checks the complete acceptance flow.

## Parallel Opportunities

- Only independent tasks within a wave are marked `[P]`. The setup, preservation, fresh-project, and final checks each have a join point before dependent implementation or review.

## Implementation Strategy

### MVP First

Complete T001 and T002, then validate User Story 1. Continue with preservation behavior and the README fresh-project flow to complete the remaining acceptance criteria.
