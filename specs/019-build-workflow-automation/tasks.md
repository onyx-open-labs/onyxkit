# Tasks: OnyxKit Build Workflow Automation

**Scale note**. This work spans stage skills, private state, Jira reports, delivery and bootstrapper distribution. Test pending operations and revision-bound review before treating a phase as verified.

## Phase 1: Setup

**Wave 1 — sequential:**

- [x] **T001** Define distributable defaults for all 10 phases, policy, statuses, usage and review gates · .agents/skills/onyxkit-build/config/lifecycle.json

## Phase 2: Foundational

**⟶ Wait for Wave 1 to finish, then:**

**Wave 2 — independent (different files):**

- [x] **T002** [P] Implement deterministic invocation, routing, gates, versioned persistence and usage helpers · .agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1
- [x] **T003** [P] Define common preflight, journal, worker and verification procedure · .agents/skills/onyxkit-build/references/phase-execution.md
- [x] **T004** [P] Define exact transitions, native mentions, report templates and idempotent reconciliation · .agents/skills/onyxkit-build/references/jira-reporting.md

## Phase 3: User Story 1 - Start or resume work from a Jira issue

Files: tests/onyxkit-build/Test-LifecycleContext.ps1, .agents/skills/onyxkit-start-build/SKILL.md, .agents/skills/onyxkit-build/references/stages.md

**Goal**. Establish one verified issue branch and resume a partially completed kickoff.

**Independent Test**. Exercise clean starts, unsafe bases or branches, interrupted kickoff and ambiguous associations.

### Tests

**⟶ Wait for Wave 2 to finish, then:**

**Wave 3 — sequential:**

- [x] **T005** [US1] Test FR-001. Resolve an explicit issue and reject ambiguous branch association · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 3 to finish, then:**

**Wave 4 — sequential:**

- [x] **T006** [US1] Test FR-007. Reopen private context in another session without replaying a verified effect · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 4 to finish, then:**

**Wave 5 — sequential:**

- [x] **T007** [US1] Test FR-008. Reject dirty or diverged Git start and prove fetched base alignment · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 5 to finish, then:**

**Wave 6 — sequential:**

- [x] **T008** [US1] Test FR-009. Derive branch names for work types and reject unsafe names or duplicate starts · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 6 to finish, then:**

**Wave 7 — sequential:**

- [x] **T009** [US1] Test FR-010. Recover kickoff after branch creation and report its confirmed status · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 7 to finish, then:**

**Wave 8 — sequential:**

- [x] **T010** [US1] Test FR-031. Round-trip the versioned worktree lifecycle and reject invalid ownership · tests/onyxkit-build/Test-LifecycleContext.ps1

**⟶ Wait for Wave 8 to finish, then:**

**Wave 9 — sequential:**

- [x] **T011** [US1] Test FR-032. Preserve receipts after partial failure and invalidate stale review · tests/onyxkit-build/Test-LifecycleContext.ps1

### Implementation

**⟶ Wait for Wave 9 to finish, then:**

**Wave 10 — independent (different files):**

- [x] **T012** [P] [US1] Write the standalone StartBuild entry point · .agents/skills/onyxkit-start-build/SKILL.md
- [x] **T013** [P] [US1] Specify verified branch startup, context recovery and Jira kickoff in the shared stage operations · .agents/skills/onyxkit-build/references/stages.md

**Checkpoint**. Establish one verified issue branch and resume a partially completed kickoff.

## Phase 4: User Story 2 - Run a stage independently

Files: tests/onyxkit-build/Test-PhaseContract.ps1, .agents/skills/onyxkit-specify/SKILL.md, .agents/skills/onyxkit-clarify/SKILL.md, .agents/skills/onyxkit-plan/SKILL.md, .agents/skills/onyxkit-tasks/SKILL.md, .agents/skills/onyxkit-analyse/SKILL.md, .agents/skills/onyxkit-implement/SKILL.md, .agents/skills/onyxkit-converge/SKILL.md

**Goal**. Use the same runtime execution contract across the seven Spec Kit wrappers.

**Independent Test**. Verify dispatch and blocked prerequisites, a retryable report and corrective convergence.

### Tests

**⟶ Wait for Wave 10 to finish, then:**

**Wave 11 — sequential:**

- [x] **T014** [US2] Test FR-002. Reject a phase missing tools, artefacts, model or mention recipient · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 11 to finish, then:**

**Wave 12 — sequential:**

- [x] **T015** [US2] Test FR-003. Route distinct attempts to fresh agents and serialize mutations · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 12 to finish, then:**

**Wave 13 — sequential:**

- [x] **T016** [US2] Test FR-004. Block on unconfirmed active status and classify actual outcome · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 13 to finish, then:**

**Wave 14 — sequential:**

- [x] **T017** [US2] Test FR-005. Retain an unpublished attempt for report-only recovery · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 14 to finish, then:**

**Wave 15 — sequential:**

- [x] **T018** [US2] Test FR-006. Block progress on a required human decision · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 15 to finish, then:**

**Wave 16 — sequential:**

- [x] **T019** [US2] Test FR-011. Route Specify to the installed command on the existing issue branch · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 16 to finish, then:**

**Wave 17 — sequential:**

- [x] **T020** [US2] Test FR-012. Block unanswered Clarify decisions and require explicit waiver · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 17 to finish, then:**

**Wave 18 — sequential:**

- [x] **T021** [US2] Test FR-013. Check Plan prerequisites and design evidence · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 18 to finish, then:**

**Wave 19 — sequential:**

- [x] **T022** [US2] Test FR-014. Reject absent or invalid Tasks output · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 19 to finish, then:**

**Wave 20 — sequential:**

- [x] **T023** [US2] Test FR-015. Keep Analyse read-only and block on critical findings · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 20 to finish, then:**

**Wave 21 — sequential:**

- [x] **T024** [US2] Test FR-016. Require current approved tasks and capture Implement validation failures · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 21 to finish, then:**

**Wave 22 — sequential:**

- [x] **T025** [US2] Test FR-017. Require Implement before corrective Converge and enforce the configured limit · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 22 to finish, then:**

**Wave 23 — sequential:**

- [x] **T026** [US2] Test FR-018. Reject stale convergence and failed required checks before In Review · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 23 to finish, then:**

**Wave 24 — sequential:**

- [x] **T027** [US2] Test FR-023. Reject missing configured model or unsupported effort · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 24 to finish, then:**

**Wave 25 — sequential:**

- [x] **T028** [US2] Test FR-024. Apply project configuration without weakening policy · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 25 to finish, then:**

**Wave 26 — sequential:**

- [x] **T029** [US2] Test FR-025. Verify a native recipient mention in a phase report · tests/onyxkit-build/Test-PhaseContract.ps1

**⟶ Wait for Wave 26 to finish, then:**

**Wave 27 — sequential:**

- [x] **T030** [US2] Test FR-026. Reuse a correlated Jira comment after uncertain write · tests/onyxkit-build/Test-PhaseContract.ps1

### Implementation

**⟶ Wait for Wave 27 to finish, then:**

**Wave 28 — independent (different files):**

- [x] **T031** [P] [US2] Expose the specify stage through the shared procedure · .agents/skills/onyxkit-specify/SKILL.md
- [x] **T032** [P] [US2] Expose the clarify stage through the shared procedure · .agents/skills/onyxkit-clarify/SKILL.md
- [x] **T033** [P] [US2] Expose the plan stage through the shared procedure · .agents/skills/onyxkit-plan/SKILL.md
- [x] **T034** [P] [US2] Expose the tasks stage through the shared procedure · .agents/skills/onyxkit-tasks/SKILL.md
- [x] **T035** [P] [US2] Expose the analyse stage through the shared procedure · .agents/skills/onyxkit-analyse/SKILL.md
- [x] **T036** [P] [US2] Expose the implement stage through the shared procedure · .agents/skills/onyxkit-implement/SKILL.md
- [x] **T037** [P] [US2] Expose the converge stage through the shared procedure · .agents/skills/onyxkit-converge/SKILL.md

**Checkpoint**. Use the same runtime execution contract across the seven Spec Kit wrappers.

## Phase 5: User Story 3 - Coordinate delivery and closure

Files: tests/onyxkit-build/Test-OnyxKitBuild.ps1, .agents/skills/onyxkit-gitflow/SKILL.md, .agents/skills/onyxkit-end-build/SKILL.md, .agents/skills/onyxkit-build/references/delivery.md, .agents/skills/onyxkit-build/SKILL.md

**Goal**. Use the same stages in all Build modes and preserve authorized review, merge and closure.

**Independent Test**. Exercise invocation, gate binding, Gitflow action scope, handover and EndBuild eligibility.

### Tests

**⟶ Wait for Wave 28 to finish, then:**

**Wave 29 — sequential:**

- [x] **T038** [US3] Test FR-019. Require a valid and authorized Gitflow action · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 29 to finish, then:**

**Wave 30 — sequential:**

- [x] **T039** [US3] Test FR-020. Reject protected actions without authorization and reuse a matching PR · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 30 to finish, then:**

**Wave 31 — sequential:**

- [x] **T040** [US3] Test FR-021. Block EndBuild for stale acceptance or unverified integration · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 31 to finish, then:**

**Wave 32 — sequential:**

- [x] **T041** [US3] Test FR-022. Recover final publication separately after a confirmed Done · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 32 to finish, then:**

**Wave 33 — sequential:**

- [x] **T042** [US3] Test FR-033. Route Build via the shared stages through authorized closeout · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 33 to finish, then:**

**Wave 34 — sequential:**

- [x] **T043** [US3] Test FR-034. Accept positional and named Build arguments and retain the saved mode · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 34 to finish, then:**

**Wave 35 — sequential:**

- [x] **T044** [US3] Test FR-035. Pause manual mode after every stage · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 35 to finish, then:**

**Wave 36 — sequential:**

- [x] **T045** [US3] Test FR-036. Pause semi mode at default and additional gates · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 36 to finish, then:**

**Wave 37 — sequential:**

- [x] **T046** [US3] Test FR-037. Stop auto at verified engineering handover or a mandatory blocker · tests/onyxkit-build/Test-OnyxKitBuild.ps1

**⟶ Wait for Wave 37 to finish, then:**

**Wave 38 — sequential:**

- [x] **T047** [US3] Test FR-038. Record selected mode and revalidate review and backlog dependencies · tests/onyxkit-build/Test-OnyxKitBuild.ps1

### Implementation

**⟶ Wait for Wave 38 to finish, then:**

**Wave 39 — independent (different files):**

- [x] **T048** [P] [US3] Expose standalone Gitflow · .agents/skills/onyxkit-gitflow/SKILL.md
- [x] **T049** [P] [US3] Expose standalone EndBuild · .agents/skills/onyxkit-end-build/SKILL.md
- [x] **T050** [P] [US3] Define authorized delivery and closeout evidence · .agents/skills/onyxkit-build/references/delivery.md
- [x] **T051** [P] [US3] Replace inline lifecycle stages with shared Build coordination · .agents/skills/onyxkit-build/SKILL.md

**Checkpoint**. Use the same stages in all Build modes and preserve authorized review, merge and closure.

## Phase 6: User Story 4 - Reconcile usage and install updates

Files: tests/onyxkit-build/Test-LifecycleUsage.ps1, .agents/skills/onyxkit-usage-reporting/SKILL.md, build/Start-OnyxKitBootstrapper.ps1, tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1

**Goal**. Report independently validated tokens and AUD estimates and distribute all assets.

**Independent Test**. Run cost, aggregation and bootstrapper fixtures for upgrades and partial measurements.

### Tests

**⟶ Wait for Wave 39 to finish, then:**

**Wave 40 — sequential:**

- [x] **T052** [US4] Test FR-027. Attribute scoped attempt and orchestration telemetry independently · tests/onyxkit-build/Test-LifecycleUsage.ps1

**⟶ Wait for Wave 40 to finish, then:**

**Wave 41 — sequential:**

- [x] **T053** [US4] Test FR-028. Preserve measured zero and exclude overlapping counters · tests/onyxkit-build/Test-LifecycleUsage.ps1

**⟶ Wait for Wave 41 to finish, then:**

**Wave 42 — sequential:**

- [x] **T054** [US4] Test FR-029. Calculate a verified dated AUD estimate and leave missing inputs unpriced · tests/onyxkit-build/Test-LifecycleUsage.ps1

**⟶ Wait for Wave 42 to finish, then:**

**Wave 43 — sequential:**

- [x] **T055** [US4] Test FR-030. Reconcile unique attempts through the declared cutoff with separate coverage · tests/onyxkit-build/Test-LifecycleUsage.ps1

### Implementation

**⟶ Wait for Wave 43 to finish, then:**

**Wave 44 — independent (different files):**

- [x] **T056** [P] [US4] Extend authoritative reporting guidance for lifecycle attribution · .agents/skills/onyxkit-usage-reporting/SKILL.md
- [x] **T057** [P] [US4] Distribute the new standalone skill roots · build/Start-OnyxKitBootstrapper.ps1
- [x] **T058** [P] [US4] Verify the installer includes new skill payload and preserves local conflicts · tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1

**Checkpoint**. Report independently validated tokens and AUD estimates and distribute all assets.

## Phase 7: Polish

**⟶ Wait for Wave 44 to finish, then:**

**Wave 45 — sequential:**

- [x] **T059** Document standalone invocations, project policy, authorization, migration and recovery · README.md

**⟶ Wait for Wave 45 to finish, then:**

**Wave 46 — sequential:**

- [x] **T060** Run available local test suites and report live connector coverage against AC-01 through AC-23 · specs/019-build-workflow-automation/validation.md

## Dependencies & Execution Order

Setup precedes Foundational. Each story starts after its prerequisites are available, with its test waves before its implementation wave. Stories 1 and 2 establish context and phase execution for Story 3. Story 4 depends on the shared helpers and stage assets. Polish follows the story wave joins.

## Phase 8: Convergence

- [ ] T061 Verify the remaining delegated Codex, Jira and Git hosting acceptance cases in an authorized disposable environment and capture observed evidence per SC-001 and NFR-008 (partial) · specs/019-build-workflow-automation/validation.md
