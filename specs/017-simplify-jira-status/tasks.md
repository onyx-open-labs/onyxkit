# Tasks: Simplify Jira status updates in OnyxKit Build

**Input**: Design documents in this feature directory (`spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`)

**Organization**: Ordered by user story. The plan has one shared workflow instruction file and one regression test file; each is owned by one phase, then each story gets its own acceptance check.

## Phase 1: Setup

**Wave 1:**
- [x] **T001** Add failing regression scenarios for active work, review pauses, resume, final handover, redundant transitions, and failed transitions · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`

## Phase 2: Foundational

**⟶ Wait for Wave 1 to finish, then:**
- [x] **T002** Update shared phase-start, pause, resume, and closeout Jira status instructions; preserve phase names and reporting, check current status, verify Jira's returned destination, and report failures as blockers · `.agents/skills/onyxkit-build/SKILL.md`

## Phase 3: User Story 1 - See active build work (Priority: P1)

**Goal**: Active work in each named phase is visible as In Progress.

**Independent Test**: Start or resume Specify, Plan, Tasks, Implement, and Converge through the documented workflow entry points and confirm the issue is In Progress; repeat while already In Progress and confirm no transition is requested.

### Tests

- [x] **T003** [US1] Verify active work starts or resumes in Specify, Plan, Tasks, Implement, and Converge with In Progress before phase work begins · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T004** [US1] Verify starting or resuming while already In Progress requests zero Jira transitions · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T005** [US1] Verify the workflow retains the Specify, Plan, Tasks, Implement, and Converge phase names · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`

**Checkpoint**: Active work is visibly In Progress across all five phases, and an already-matching status causes no transition.

## Phase 4: User Story 2 - See work waiting for review or blocked (Priority: P1)

**Goal**: Review pauses and blocker pauses are visible as In Review, and resumed work returns to In Progress.

**Independent Test**: Pause at a review gate and for a blocker, repeat while already In Review, then resume active work and confirm the visible status for each outcome.

### Tests

- [x] **T006** [US2] Verify a review-gate pause and a blocker pause each set In Review · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T007** [US2] Verify active work resumes as In Progress after a review pause or blocker · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T008** [US2] Verify pausing while already In Review requests zero Jira transitions · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T009** [US2] Verify an unavailable destination or failed transition reports the actual status as a blocker and does not claim success · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`

**Checkpoint**: Pauses are visibly In Review, resumed work is In Progress, and transition failures surface the actual status without claiming success.

## Phase 5: User Story 3 - Hand finished build work over for final approval (Priority: P1)

**Goal**: Build completion hands work over in In Review while final approval remains separate.

**Independent Test**: Complete the build handover and confirm In Review, not Done; repeat when already In Review and confirm no transition is requested.

### Tests

- [x] **T010** [US3] Verify completed build work hands over in In Review for final approval · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T011** [US3] Verify build completion alone does not move the issue to Done · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`
- [x] **T012** [US3] Verify final handover while already In Review requests zero Jira transitions · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`

**Checkpoint**: Finished build work remains In Review for final approval and never moves to Done solely on build completion.

## Phase 6: Polish

**⟶ Wait for the story checks to finish, then:**
- [x] **T013** Run the PowerShell regression suite and verify its scenarios cover Success Criteria SC-001 through SC-005 · `tests/onyxkit-build/Test-OnyxKitBuild.ps1`

## Dependencies & Execution Order

- **Setup → Foundational → User Stories 1, 2, and 3 → Polish**.
- Setup Wave 1 creates the regression scenarios. Foundational waits for T001 and updates the shared workflow skill. Each P1 story check waits for T002 and T001; checks within a story and across stories are independent. Polish waits for T003–T012.
- The shared skill and test script are each edited in one phase only. The story phases execute distinct scenarios against those shared files without taking ownership of them.

## Requirement Coverage

| Requirement | Task |
|---|---|
| FR-001 | T001, T002, T003 |
| FR-002 | T001, T002, T006 |
| FR-003 | T001, T002, T007 |
| FR-004 | T001, T002, T010 |
| FR-005 | T001, T002, T011 |
| FR-006 | T001, T002, T004, T008, T012 |
| FR-007 | T001, T002, T005 |
| FR-008 | T001, T002, T009 |
