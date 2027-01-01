---
description: "Implementation tasks for Phase Usage and Cost Reporting"
---

# Tasks: Phase Usage and Cost Reporting

**Input**: [Specification](./spec.md), [plan](./plan.md), [research](./research.md), [data model](./data-model.md), [usage report contract](./contracts/usage-report.md), and [quickstart](./quickstart.md).

**Tests**: Deterministic acceptance fixtures required by FR-013 and FR-014; use synthetic prices, FX, session data and fixed UTC times.

**Organization**: Stories are grouped by priority and have independent validation checkpoints. Paths in code spans are repository-relative.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run alongside the indicated work without sharing changed files or depending on its result.
- **[Story]**: Maps the task to its specification user story.

## Phase 1: Setup

- [x] T001 Inspect existing readers, writers, policy-approved rate/FX evidence, retry handling and public report construction in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` and `.agents/skills/onyxkit-usage-reporting/SKILL.md`; identify reusable behavior and backward-compatible mapping before editing. Treat unverified rate sources and unsupported provider qualifiers as unavailable, without adding a feed.
- [x] T002 Run existing baseline checks in `tests/onyxkit-build/Test-LifecycleUsage.ps1` and `tests/onyxkit-build/Test-PhaseContract.ps1` from the repository root using PowerShell 7; distinguish baseline failures from feature regressions.

## Phase 2: Foundational

- [x] T003 In `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1`, extend the existing ignored local lifecycle serialization/reader path to associate usage with a stable attempt and preserve legacy records, existing fields and correlation on read/write. Implement [data-model.md](./data-model.md) fields `PhaseAttemptUsage.scope`, `PhaseAttemptUsage.phaseAttemptId`, `PhaseAttemptUsage.phase`, `PhaseAttemptUsage.attempt`, `PhaseAttemptUsage.status`, `PhaseAttemptUsage.requestedModel`, `PhaseAttemptUsage.actualModel`, `PhaseAttemptUsage.serviceTier`, `PhaseAttemptUsage.reasoningEffort`, `PhaseAttemptUsage.startedAt`, `PhaseAttemptUsage.finishedAt`, `PhaseAttemptUsage.cutoff`, `PhaseAttemptUsage.source`, and `PhaseAttemptUsage.sourceReference`. Missing evidence in old records must not become zero.

## Phase 3: User Story 1 — Understand a phase attempt (P1, MVP)

**Independent test**: Reconcile successful, failed and retried phase reports against unique eligible records, and verify late snapshots/publication and report retry do not change the original totals.

### Tests

- [x] T004 [US1] Add deterministic fixtures in `tests/onyxkit-build/Test-LifecycleUsage.ps1` for retained success/failure/retry, report retry, inclusive subsets, cumulative and post-cutoff observations, conflicts, and verified priced attempt metadata; confirm an expected regression before implementation (FR-001–003, FR-005–008).

### Implementation

- [x] T005 [US1] In `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1`, normalize verified telemetry before estimating: select the last valid in-cutoff cumulative observation, distinguish repeats and conflicting evidence, and retain source discrepancies without inflating totals. Implement [data-model.md](./data-model.md) fields `PhaseAttemptUsage.semantics`, `PhaseAttemptUsage.inputTokens`, `PhaseAttemptUsage.cachedInputTokens`, `PhaseAttemptUsage.outputTokens`, `PhaseAttemptUsage.reasoningTokens`, `PhaseAttemptUsage.totalTokens`, and `PhaseAttemptUsage.exclusions`.
- [x] T006 [US1] Reuse and narrowly extend `Get-OnyxUsageEstimate` in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` for verified model/tier/qualifier-specific dated rates and retained directional FX provenance; use AUD identity, preserve decimal precision and leave unsupported inputs unpriced. Implement [data-model.md](./data-model.md) entities `PriceRecord` and `ExchangeRateRecord` and fields `PhaseAttemptUsage.price`, `PhaseAttemptUsage.exchange`, `PhaseAttemptUsage.nativeCost`, and `PhaseAttemptUsage.estimatedAud`. When approved evidence expresses native units per AUD, retain the source direction and documented reciprocal transform; do not silently accept a wrongly declared rate.
- [x] T007 [US1] Integrate cutoff-bound capture, idempotent retention and attempt reporting with the existing lifecycle/report entry points in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` and `.agents/skills/onyxkit-usage-reporting/SKILL.md`. Implement the attempt portion of [PublicUsageReport](./data-model.md#publicusagereport) using the [report contract](./contracts/usage-report.md#phase-attempt-report), including a safe usage-scope label, attempt metadata, approved price/FX provenance, and the four-decimal **Estimated API-equivalent cost (AUD)** label. A report retry reuses the retained measurement and report operation; never queues a duplicate Jira comment.

**Checkpoint**: Run the US1 fixtures and reconcile reported counts and estimates to the retained attempt, including after an identical reporting retry.

## Phase 4: User Story 2 — Interpret incomplete measurements (P1)

**Independent test**: Compare measured zero with missing usage, missing/mismatched model or tier pricing, unsupported qualifiers and missing/invalid FX; tokens stay measurable when price alone is missing.

### Tests

- [x] T008 [US2] Add fixtures for measured zero, absent/partial counters, missing or mismatched rates, missing/invalid FX, AUD identity, directional conversion and four-decimal presentation without early rounding in `tests/onyxkit-build/Test-LifecycleUsage.ps1`; confirm any newly required behavior fails before implementing it (FR-004–007, FR-013).

### Implementation

- [x] T009 [US2] Complete the attempt estimator and public projection in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` so token and price availability remain separate, and partial inputs retain safe counted/missing evidence without fabricating a total or estimate. Implement [data-model.md](./data-model.md) fields `PhaseAttemptUsage.usageCoverage`, `PhaseAttemptUsage.costCoverage` and the safe projection of `PhaseAttemptUsage.exclusions`.

**Checkpoint**: Run US2 fixtures and compare independent usage and cost coverage and labels for every availability case.

## Phase 5: User Story 3 — Reconcile the lifecycle (P2)

**Independent test**: Reconcile a fixed multi-session collection of expected scopes containing a failure and its retry, EndBuild, separately attributable and overlapping parent observations, missing or unpriced attempts, and post-cutoff activity.

### Tests

- [x] T010 [US3] Add multisession lifecycle fixtures in `tests/onyxkit-build/Test-LifecycleUsage.ps1` covering unique failed/retried attempts and EndBuild, missing/unpriced attempts, identical and conflicting duplicates, overlapping parent and true parent-only usage, post-cutoff publication and sum-before-rounding. Assert telemetry absence does not block progress or closeout through the existing workflow entry point; confirm newly required cases before implementation (FR-009–011, FR-013–014).

### Implementation

- [x] T011 [US3] Reuse and narrowly extend `Measure-OnyxLifecycleUsage` in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` to reconcile expected unique attempt and orchestration scopes across sessions through the explicit closure cutoff. Implement [data-model.md](./data-model.md) entities `OrchestrationUsage` and `LifecycleUsageSummary` and shared fields `PhaseAttemptUsage.overlaps` and `PhaseAttemptUsage.exclusions`. Retain missing parent-only coverage for overlapping counters without unsupported subtraction; reject conflicts before any completeness claim.
- [x] T012 [US3] Integrate the closure projection and collection order in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` and `.agents/skills/onyxkit-usage-reporting/SKILL.md`. Implement the lifecycle portion of [PublicUsageReport](./data-model.md#publicusagereport) and [report contract](./contracts/usage-report.md#lifecycle-report), including counted/missing/unpriced/overlapping scopes or safe counts, two independent completeness labels, precise aggregation before display, and no progress or closure blocker solely for missing telemetry.

**Checkpoint**: Run US3 fixtures and reconcile both coverage summaries to expected scopes at the closure cutoff.

## Phase 6: User Story 4 — Preserve privacy and existing reporting (P2)

**Independent test**: Scan rendered attempt and lifecycle outputs for injected private markers, compare baseline Build output fields and destination, and exercise verified and ambiguous fallback scenarios.

### Tests

- [x] T013 [P] [US4] Extend `tests/onyxkit-build/Test-PhaseContract.ps1` with Build report compatibility and attempt/closeout privacy assertions against public output; inject private IDs, transcript/raw payload and path markers into the inputs (FR-002, FR-012).
- [x] T014 [P] [US4] In `tests/onyxkit-build/Test-LifecycleUsage.ps1`, extend existing isolated fallback cases as needed for missing runtime data, intended first completed child turn, unrelated/ambiguous child, and unavailable evidence (FR-015); run new regressions before integration.

### Implementation

- [x] T015 [US4] Check and complete the allowlist boundary of [PublicUsageReport](./data-model.md#publicusagereport) in `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1`, including safe provenance and existing Build output. Keep private scope/session/thread IDs, transcript/prompt content, raw data, secrets and filesystem paths local; retain compatibility in serialization, destination and public fields.
- [x] T016 [US4] Wire and document runtime-first, attributable session-log fallback in `.agents/skills/onyxkit-usage-reporting/SKILL.md` using the existing `.agents/skills/onyxkit-build/scripts/Get-PhaseTokenUsage.ps1` invocation and attribution constraints; report unavailable when neither source qualifies and preserve existing Build behavior. Do not introduce a separate fallback or billing subsystem.

**Checkpoint**: Both US4 suites pass without a live user session store, provider calls or Jira publication.

## Phase 7: Polish & Cross-Cutting Concerns

- [x] T017 Run the validation matrix in `specs/021-phase-usage-cost-reporting/quickstart.md` using `pwsh -NoProfile -File tests/onyxkit-build/Test-LifecycleUsage.ps1` and `pwsh -NoProfile -File tests/onyxkit-build/Test-PhaseContract.ps1`; record pass/fail/blocked/omitted evidence against every FR-013/014 scenario and SC-001–007.
- [x] T018 Review `.agents/skills/onyxkit-usage-reporting/SKILL.md` and the scoped implementation against `specs/021-phase-usage-cost-reporting/contracts/usage-report.md` and `docs/standards/onyxkit/README.md` topics for compatibility, integrity, deterministic tests and privacy. Verify examples/links, supported older records, and no new integration or static live rates in the diff.

## Dependencies & Execution Order

- **Phase graph**: Setup (T001–T002) → Foundation (T003) → US1 (T004–T007) → US2 (T008–T009) → US3 (T010–T012) → US4 (T013–T016) → Polish (T017–T018).
- **Story dependencies**: US1 establishes capture, calculation and projection. US2 extends the same attempt path with separate availability semantics. US3 consumes both for lifecycle totals. US4 validates and completes privacy/fallback against both report forms; US1 must already enforce its public allowlist.
- **Within each story**: Add or extend appropriate fixtures first; before changing behavior, show missing cases fail for the intended reason (retain existing passing coverage where already implemented). Complete record/estimator or aggregate changes before report integration. Finish each independent checkpoint before advancing.
- **Parallel opportunities**: US4 fixture tasks T013 and T014 edit separate suites and can run together before T015 and T016. In US1, US2 and US3, the ordered test-first dependency and overlapping module edits make write tasks serial; a read-only contract review can run alongside T004, T008 or T010 respectively.

## Implementation Strategy

1. **MVP**: Complete Setup and Foundation, then independently validate US1 for an attributable, cutoff-bound attempt with both a successful and a failed/retried example.
2. **Incremental delivery**: Add US2 availability semantics, US3 cross-session reconciliation, then US4 compatibility and fallback evidence. Validate each story separately without changing Jira workflow.
3. **Final verification**: Run both focused suites and account for every quickstart fixture, then review compatibility, privacy and documentation without publishing any test report.

## Phase 8: Convergence

- [x] T019 Normalize each selected cumulative snapshot as a complete observation: missing counters must remain unavailable instead of inheriting stale top-level values, and conflicting snapshots at the same timestamp must be rejected or explicitly reconciled; add deterministic fixtures for both cases per FR-003, FR-004, FR-008 (partial).
- [x] T020 Make repeated phase-usage capture idempotent across Save/Read lifecycle serialization and dictionary ordering while preserving rejection of genuinely conflicting evidence; add a save-read-retry fixture per FR-008 (partial).
- [x] T021 Reconcile lifecycle token and cost coverage by expected scope identity, report measured-but-unpriced and priced-without-token evidence without negative counts or false completeness, and add independent-coverage fixtures per FR-010 (partial).
