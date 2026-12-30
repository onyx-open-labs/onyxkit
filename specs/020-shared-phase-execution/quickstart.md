# Quickstart: Validate Shared Phase Execution

These checks use isolated temporary repositories and local fixture files. They do not post to Jira or change a real Git remote. The OK-28 baseline run passed the four existing suites (`Test-LifecycleContext.ps1`, `Test-PhaseContract.ps1`, `Test-OnyxKitBuild.ps1`, and `Test-LifecycleUsage.ps1`). Git initially refused the checkout due to a safe-directory ownership mismatch; the rerun used a process-scoped `GIT_CONFIG_COUNT` safe-directory setting, with no global Git configuration changed.

## Prerequisites

- Windows with PowerShell 7.3+ (`pwsh`) and Git on `PATH`.
- Repository checkout with the installed OnyxKit and Spec Kit skills.
- No authenticated Jira access is needed for deterministic helper/contract checks.

## Run the focused fixtures

From the repository root, run the context and shared phase contract checks:

```powershell
pwsh -NoProfile -File tests/onyxkit-build/Test-LifecycleContext.ps1
pwsh -NoProfile -File tests/onyxkit-build/Test-PhaseContract.ps1
```

Expected result: each prints its success line and exits zero. Existing fixtures exercise rejected identity and stale-writer cases, branch kickoff recovery, active phase fencing, retention eligibility, route availability, Build invocation modes and phase instruction contracts. The OK-28 additions validate candidate preservation under rejected writes, compatible additive v1 reads, report intent and readback recovery, correlated outcome criteria, required hook order and redacted consumer projections.

## Validate recovery and contract scenarios

1. Create a temporary lifecycle, save it, and hold the worktree lock from a second process. Expected: the second writer is rejected and the saved revision remains readable.
2. Interrupt a write before replacement and after replacement. Expected: readers see a complete old or new record; malformed state is preserved and blocks mutation.
3. Load a schema 1 fixture and migrate it. Expected: the converted record validates and reads back before use, with source fixture preserved. A newer schema or unknown legacy shape must fail without modification.
4. Prepare a pending external receipt, simulate timeout after service acceptance, and reconcile by stable marker. Expected: confirmed operation is retained and not repeated. Simulate no authoritative readback. Expected: operation remains blocked/pending.
5. Change an artefact fingerprint after recording validation and gate evidence. Expected: dependent evidence is stale and cannot satisfy the gate.
6. Return each outcome state with matching and mismatching attempt IDs; omit a mandatory hook; provide a failed criterion alongside `PASSED`. Expected: the parent accepts only matching, complete evidence and rejects or downgrades the invalid pass.
7. Exercise Build and Companion entry points with existing inputs and mandatory hooks. Expected: existing arguments remain accepted, hook order and feature attribution are retained, and lifecycle validation is shared.
8. Include synthetic secret and private telemetry markers in local context. Expected: they do not appear in generated public handovers/reports.

## Current deterministic evidence

The completed local run passed all seven focused scripts: lifecycle context, lifecycle version, lifecycle recovery, phase contract, phase outcome, Build, and lifecycle usage. The context fixture runs 100 rejected candidate-write cases, 100 complete atomic replacements with readback, and 100 stale-writer rejections. T027 adds 100 deterministic interruptions immediately before replacement and 100 immediately after replacement, using a test-only copy of the real module with an injection at its unique `File.Move` call. Each case rereads and checks the complete expected prior or new revision and verifies the confirmed Jira-comment receipt resolves to `reuse` with its saved reference. Two representative child-process exits at those same boundaries verify abrupt termination recovery; the pre-replacement exit retains the prior revision, while the post-replacement exit retains the new revision. The recovery fixture coordinates a separate PowerShell process holding the real worktree lock across 100 rejected admissions. The receipt fixture simulates a Jira create that succeeds while its response is lost, then confirms by marker readback and asserts exactly one create. These are deterministic local tests and issue no live Jira requests.

The restricted shell did not have Python on `PATH`; the approved owner shell had Python 3.11.9. The owner-shell Build suite ran the installed Companion `write-context.py` hook against copied scripts and isolated feature directories and verified start/finish order, failure handling and no overwrite of unrelated context. Live Jira/Git integration checks were not attempted because the task is limited to local fixtures and no isolated integration service was authorized.

## External integration checks

Run only in an explicitly authorized integration environment. Verify Jira permissions/status, route availability, comment marker reconciliation, branch/PR capability and notification recipient readback before enabling real writes. Record actual service outcomes and correlation IDs in private lifecycle state; redact them from public output as specified in [phase-outcome.md](contracts/phase-outcome.md).
