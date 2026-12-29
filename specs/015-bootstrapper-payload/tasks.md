---
description: "Ordered implementation tasks for the curated OnyxKit bootstrapper payload"
---

# Tasks: Restrict OnyxKit Bootstrapper Payload

**Input**: [Design documents](./)

**Prerequisites**: [spec.md](./spec.md), [plan.md](./plan.md), [research.md](./research.md), [bootstrapper-cli.md](./contracts/bootstrapper-cli.md), and [quickstart.md](./quickstart.md)

**Organization**: Shared file changes are owned by the Foundational phase. Each user story then verifies its public action independently.

## Phase 1: Setup

**Purpose**: Prepare shared tooling and structure.

No setup changes are needed. The existing Windows PowerShell 5.1 bootstrapper and isolated test harness are the planned entry points.

---

## Phase 2: Foundational

**Purpose**: Establish the shared curated payload boundary and regression coverage that both user stories require.

**Wave 1 — regression scenarios:**

- [x] **T001** Add failure-first public-entry-point scenarios for clean initialization, update with an existing Spec Kit installation, excluded source sentinels, unrelated target files, and missing required payload in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

**⟶ Wait for Wave 1 to finish, then:**

- [x] **T002** Apply one curated source-path allowlist to archive staging, managed-path checks, and installation-state validation for both actions in `build/Start-OnyxKitBootstrapper.ps1`; preserve existing target files outside the allowlist, including paths recorded by older broad manifests.

**Checkpoint**: Shared regression cases and payload boundary are ready for story-level verification.

---

## Phase 3: User Story 1 — Initialise a project with the OnyxKit payload (Priority: P1)

**Goal**: A clean target receives only maintained Onyx and OnyxKit payload files.

**Independent Test**: Run the clean-target `-Init` path through the bootstrapper test harness and compare the complete added-file inventory with the allowlist.

Files: `build/Start-OnyxKitBootstrapper.ps1`; `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`

### Tests

- [x] **T003** Verify `-Init` applies only the designated maintained payload roots for FR-001 through the public bootstrapper scenario in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T004** Verify excluded source sentinels are absent after clean-target `-Init` for FR-002 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T005** Verify clean-target `-Init` does not add standard Spec Kit base skills, scripts, templates, or configuration for FR-003 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T006** Verify unrelated target project files remain unchanged during `-Init` for FR-005 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T007** Verify `-Init` reports success only after the eligible payload applies without changing excluded source or protected target content for FR-006 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T008** Verify the clean-target added-file inventory and installation record contain only eligible payload paths for FR-007 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

### Implementation

The shared implementation is owned by T002 in the Foundational phase so both stories use the same path boundary.

**Checkpoint**: Clean initialization is independently verified against the maintained payload and protected target content.

---

## Phase 4: User Story 2 — Update OnyxKit without disturbing Spec Kit (Priority: P1)

**Goal**: An update refreshes eligible OnyxKit content while preserving standard Spec Kit and unrelated project files.

**Independent Test**: Run the update scenario against a target with standard Spec Kit assets, an existing OnyxKit record, and unrelated project files; compare recorded paths and contents after the action.

Files: `build/Start-OnyxKitBootstrapper.ps1`; `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`

### Tests

- [x] **T009** Verify `-Update` refreshes only the designated maintained payload roots for FR-001 through the public bootstrapper scenario in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T010** Verify excluded source sentinels are absent after `-Update` for FR-002 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T011** Verify `-Update` does not install, replace, or remove standard Spec Kit base assets for FR-003 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T012** Verify every pre-existing standard Spec Kit file retains its path and contents during `-Update` for FR-004 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T013** Verify unrelated target project files remain unchanged during `-Update` for FR-005 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T014** Verify `-Update` reports success only after eligible content applies without changing excluded source or protected target content for FR-006 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.
- [x] **T015** Verify updated eligible files and preserved Spec Kit paths and hashes for FR-007 in `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`.

### Implementation

The shared implementation is owned by T002 in the Foundational phase so the update path cannot diverge from initialization eligibility.

**Checkpoint**: Update is independently verified to refresh the OnyxKit payload and preserve existing Spec Kit and unrelated target files.

---

## Phase 5: Polish

**Purpose**: Verify the complete feature against the measurable success criteria and quickstart scenarios.

**Wave 1 — final validation:**

- [x] **T016** Run the focused PowerShell 5.1 suite and confirm SC-001 through SC-004, including incomplete-source failure before target writes, against `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1` and `specs/015-bootstrapper-payload/quickstart.md`.

## Dependencies & Execution Order

- **Setup (Phase 1)**: No work; required project structure and tooling already exist.
- **Foundational (Phase 2)**: T001 adds fail-first regression scenarios; T002 waits for T001, then implements the shared allowlist in the bootstrapper.
- **User Story 1 (Phase 3)**: Begins after Phase 2; T003–T008 verify the clean-target `-Init` behavior and its FR-001, FR-002, FR-003, FR-005, FR-006, and FR-007 criteria.
- **User Story 2 (Phase 4)**: Begins after Phase 2 and follows User Story 1 for a single-file sequential workflow; T009–T015 verify `-Update` and its FR-001–FR-007 criteria.
- **Polish (Phase 5)**: Begins after both stories; T016 checks the full test suite against all four success criteria.

**Wave dependencies**: Phase 2 Wave 1 (T001) blocks T002. User Story 1 and User Story 2 tasks run sequentially because they exercise the shared test harness and bootstrapper. Polish T016 waits for both story checkpoints.

## Implementation Strategy

Complete the shared regression coverage and payload boundary first, then verify initialization and update as separate increments. Finish by running the complete focused suite against every measurable success criterion.
