---
description: "Implementation tasks for OnyxKit Constitution (OK-1)"
---

# Tasks: OnyxKit Constitution

**Input** — [Design documents](./)

**Prerequisites** — [Plan](./plan.md), [specification](./spec.md), [research](./research.md), [data model](./data-model.md), [command contract](./contracts/onyx-constitution.md) and [quickstart](./quickstart.md).

**Tests** — FR-010 requires disposable-project verification. Automate the deterministic setup and file checks. Use the real Codex workflow to verify prompt routing and semantic governance outcomes. Record any blocked verification with its cause.

## Format

Each task starts with a checkbox and sequential ID. `[P]` marks tasks that can run alongside named tasks on different files once their stated prerequisites are complete. Story labels match the specification.

## Path Conventions

Paths in code spans are relative to the OnyxKit source root unless a task says they belong to the consuming project. The canonical base is `docs/constitution/constitution.md`; the live constitution sits in the consuming project.

## Phase 1 — Setup

- [X] T001 [P] Provision a disposable Windows fixture using the pinned Spec Kit build, Codex integration and PowerShell script mode from `specs/001-onyx-constitution/quickstart.md`. Record tool versions and the result of initialisation. Use a minimal fixture for deterministic checks if Specify is unavailable and record the pending native run.
- [X] T002 [P] Verify the checked-in `docs/constitution/constitution.md` against [`Shared Onyx base.Identity`, `Shared Onyx base.Content` and `Shared Onyx base.Relationship`](./data-model.md#shared-onyx-base). Use the verified file as the source for both installed template copies.

## Phase 2 — Foundational

- [X] T003 Add deterministic contract tests for initial installation, identical reinstall, conflicting files, an unsafe destination, rollback of files created on a failed install, and successful Spec Kit resolution of the installed base in `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1`. Check the live constitution state in each setup trial.
- [X] T004 Extend `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` with publisher tests for valid creation and replacement, stale snapshots or base, and publication failure. Assert the prior state remains intact on failure.
- [X] T005 [P] Implement `build/Initialize-OnyxKit.ps1` with the project and installed-workflow checks, fixed managed paths, precedence reporting, collision preflight and repeat-safe installation from the [setup contract](./contracts/onyx-constitution.md#initialise-an-existing-spec-kit-project). Copy the base and runtime assets, preserve the live constitution, and roll back only assets created by a failed invocation.
- [X] T006 [P] Implement `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1` for complete local writes only, using [`Project constitution.Identity`](./data-model.md#project-constitution) for the target and snapshot. Validate resolved paths, recheck the original snapshot and base immediately before publication, and surface a stale state or write failure without replacing valid content.
- [X] T007 [P] Establish the Codex skill and shared read-only preflight in `.agents/skills/onyxkit-constitution/SKILL.md`. Recognise the documented prompt and native skill invocation, verify the consuming project and installed Spec Kit workflow, and compare resolved template content and version with [`Shared Onyx base.Identity` and `Shared Onyx base.Content`](./data-model.md#shared-onyx-base). Stop before handoff if the comparison or prerequisite checks fail.

**Checkpoint** — Complete T005–T007 and rerun the T003–T004 fixture checks before testing a story through the installed skill. T005 can be developed against fixture asset sources before the native runtime assets are installed.

## Phase 3 — User Story 1 · Create a project constitution (P1)

**Goal** — Create a project constitution with the seven inherited principles, governance and confirmed project facts or explicit confirmation items.

**Independent test** — In a freshly initialised consuming project, run the documented prompt against the untouched scaffold. In a separate fixture, run explicit skill selection with the output file absent. Compare the resulting document to the shared base and supplied facts, including one missing detail.

### Tests

- [X] T008 [P] [US1] Add the creation input and expected headings, metadata and confirmation checks to `tests/onyxkit-constitution/fixtures/create.md` for the native Codex acceptance run. Cover both missing output and an untouched core scaffold.

### Implementation

- [X] T009 [US1] Implement creation in `.agents/skills/onyxkit-constitution/SKILL.md`. Distinguish missing output, verified untouched scaffold and authored content. Use the installed Spec Kit entry point in the current session, validate its draft against [`Project constitution.Identity`, `Project constitution.Governance fields` and `Project constitution.Project decision`](./data-model.md#project-constitution) and [`Shared Onyx base.Content` and `Shared Onyx base.Relationship`](./data-model.md#shared-onyx-base), then route its final write through the publisher. Report the path, versions and outstanding decisions.
- [X] T010 [P] [US1] Document the pinned Windows, PowerShell and Codex compatibility, setup, both invocation forms and the output location in `README.md`, using the command contract and the creation steps in `specs/001-onyx-constitution/quickstart.md`.
- [X] T011 [US1] Run the creation cases from `tests/onyxkit-constitution/fixtures/create.md` using the steps in `specs/001-onyx-constitution/quickstart.md` and the setup documented in `README.md`. Verify seven principles, governance, base version and the recorded or flagged project fields.

## Phase 4 — User Story 2 · Amend a constitution and repeat safely (P2)

**Goal** — Apply compatible amendments while retaining applicable decisions and authorised exceptions, and preserve exact bytes on repeat.

**Independent test** — Start from a seeded authored constitution, apply a compatible desired-state amendment, confirm the resulting version and date, and repeat the same request. Run the repeat check for creation as well.

### Tests

- [X] T012 [P] [US2] Create `tests/onyxkit-constitution/fixtures/amend.md` with an authored baseline, an applicable decision, an authorised exception with a fixture approval reference, a past amendment date, and a compatible desired-state request. Exercise stale or missing scaffold provenance and define the expected record, version increment and repeated outcome.
- [X] T013 [P] [US2] Add a fixture with an authored constitution and existing amendment metadata to `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1`. Check that an identical candidate produces an unchanged result and leaves the digest and modification time intact.

### Implementation

- [X] T014 [US2] Implement compatible amendment in `.agents/skills/onyxkit-constitution/SKILL.md` through the installed Spec Kit workflow. Apply [`Project constitution.Governance fields`, `Project constitution.Project decision`, `Project constitution.Authorised exception` and `Project constitution.Amendment record`](./data-model.md#project-constitution). Retain required local records, record the rationale and impact durably, and explain the increment and merge-based adoption.
- [X] T015 [US2] Add desired-state comparison before version, date or review-report changes in `.agents/skills/onyxkit-constitution/SKILL.md`, following the [state transitions](./data-model.md#state-transitions). Ask for a stable target when a relative amendment is ambiguous. End a repeat without publishing, and send only meaningful validated changes through the guarded publisher.
- [X] T016 [US2] Verify amendment, repeat after amendment and repeat after creation in Codex using `tests/onyxkit-constitution/fixtures/amend.md` and `specs/001-onyx-constitution/quickstart.md`. Compare digests on both repeats and record evidence of preserved local records, durable amendment fields, version, date and merge-based adoption.

## Phase 5 — User Story 3 · Resolve blockers before updating governance (P3)

**Goal** — Identify missing prerequisites and unresolved policy conflicts while preserving the prior constitution state.

**Independent test** — Remove each prerequisite separately, once with an authored constitution and once with an absent output. Restore both and submit a mixed amendment containing an unauthorised weakening. Compare hashes or absence and check that the result identifies each blocker and the policy approval route.

### Tests

- [X] T017 [P] [US3] Create `tests/onyxkit-constitution/fixtures/blockers.md` with native-workflow and unresolved-base scenarios, a mixed amendment with an unapproved policy weakening, and expected result and preservation checks for each trial.
- [X] T018 [P] [US3] Extend `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` with disposable fixture checks for missing prerequisites during setup, existing override collisions and a fallback resolver returning the generic template. Exercise target-file absence and preservation alongside the fixture’s prerequisite states.

### Implementation

- [X] T019 [US3] Complete the prerequisite outcomes in `.agents/skills/onyxkit-constitution/SKILL.md`. Identify the missing native workflow, missing resolver, missing Onyx base or fallback mismatch, report the recovery action, and finish before drafting or writing.
- [X] T020 [US3] Add the governance and scope gates in `.agents/skills/onyxkit-constitution/SKILL.md` before mutable handoff. Check proposed changes against the verified base and [`Project constitution.Authorised exception`](./data-model.md#project-constitution). Report the affected rule and applicable technical lead or authorised policy owner, hold the entire conflicted request, and defer unrelated implementation.
- [X] T021 [US3] Run the Codex blocker and scope trials in `tests/onyxkit-constitution/fixtures/blockers.md` and `specs/001-onyx-constitution/quickstart.md`. Verify blocker specificity, approval routing, byte or absence preservation, and absence of unrelated edits.

## Phase 6 — Polish and Cross-Cutting Concerns

- [X] T022 [P] Review `build/Initialize-OnyxKit.ps1`, `.agents/skills/onyxkit-constitution/SKILL.md` and `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1` against the constitution gates in `specs/001-onyx-constitution/plan.md`. Verify safe diagnostics, path boundaries, stale-state handling, approval evidence and installed workflow compatibility.
- [X] T023 [P] Reconcile the supported environment, public invocation, outcomes and recovery steps in `README.md` and `specs/001-onyx-constitution/quickstart.md` with the implemented contract. Record the release-readiness status of `docs/standards/README.md` and `.agents/skills/onyx-standards/SKILL.md`, referencing available standards or a documented approved exception when applicable.
- [X] T024 Run `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` and the full `specs/001-onyx-constitution/quickstart.md` from a clean fixture with the final `README.md`. Record the actual versions, base, results and any blocked trials in the quickstart. Claim release compatibility only after the required verification and readiness checks are satisfied.

## Dependencies and Execution Order

- **Setup** — T001 and T002 can run together. Complete the setup assessment before foundational implementation.
- **Foundation** — T003 and T004 share one runner and are sequential. They define the tests for T005 and T006. T005–T007 can be developed together once the fixtures and contract are fixed. Exercise them together before moving to story acceptance.
- **US1** — T008 and T010 can proceed alongside each other after the foundation. T009 follows the creation fixture. T011 follows T008–T010.
- **US2** — T012 and T013 can run in parallel after the foundation and after T004 establishes the shared test runner. T014 and T015 edit the same skill as US1, so integrate them after T009. Run T016 after T014–T015. The amendment test uses a seeded constitution, so it does not depend on successful creation in the same project.
- **US3** — T017 and T018 can run in parallel once T013 has finished editing the shared runner. Integrate T019 and T020 after T015 to keep skill edits sequential. T021 follows both gates and can start with its own fixture.
- **Polish** — T022 and T023 can run in parallel after story integration. T024 follows both.

## Parallel Examples

| Story | Work that can run together |
| --- | --- |
| US1 | T008 defines expected creation outcomes in `tests/onyxkit-constitution/fixtures/create.md`. T010 writes the usage instructions in `README.md`. |
| US2 | T012 prepares the authored baseline in `tests/onyxkit-constitution/fixtures/amend.md`. T013 extends the deterministic test runner. |
| US3 | T017 prepares negative Codex scenarios in `tests/onyxkit-constitution/fixtures/blockers.md`. T018 extends the deterministic test runner after T013. |

## Implementation Strategy

### MVP First

Finish the foundation and US1. Demonstrate creation from the documented setup in a disposable project, including a missing project detail that becomes a confirmation item. Keep this as a demonstration until the amendment and blocker checks have passed.

### Incremental Delivery

Add US2 and verify retention, versioning and byte-for-byte repeat safety. Add US3 and verify each blocker in isolation. Run the cross-cutting review and full release verification after the three stories are integrated.

## Notes

- The fixture Markdown files supply prompts, seeded inputs and verification expectations for Codex runs. The PowerShell runner covers deterministic behaviour.
- Coverage follows FR-001–FR-004 in setup and US1, FR-005–FR-007 in US2, FR-008–FR-009 in US3, and FR-010 in documentation and T024.

## Phase 7: Convergence

- [ ] T025 CRITICAL — Obtain the adopted Onyx standards index at `docs/standards/README.md` and standards skill at `.agents/skills/onyx-standards/SKILL.md`, or document the formally approved exception. Apply the applicable checks to OK-1 and record the release-readiness decision in `specs/001-onyx-constitution/quickstart.md` per Constitution Applicable Engineering Standards and the plan's Constitution Check (missing)
- [X] T026 CRITICAL — Preserve a safe, actionable failure category when `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1` cannot publish the constitution. Distinguish access or sharing failures from other I/O failures using project-relative diagnostics and verify that the failure leaves the prior file intact in `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` per Constitution IV and T006 (partial)
- [X] T027 — Apply required project-detail checks during amendment in `.agents/skills/onyxkit-constitution/SKILL.md`. Preserve established facts and use permitted evidence or explicit confirmation items for missing ownership, standards and versions, architecture, toolchain, and operational constraints. Extend `tests/onyxkit-constitution/fixtures/amend.md` with an authored constitution missing required fields and verify the outcome in Codex per FR-004 and T014 (partial)

