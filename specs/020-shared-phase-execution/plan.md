# Implementation Plan: Shared Phase Execution Foundation

**Branch**: `task/OK-28-implement-shared-onyxkit-build-context-and-phase-execution-framework` | **Date**: 2026-12-29 | **Spec**: [spec.md](./spec.md)

## Summary

Complete the shared lifecycle and phase contracts already partially introduced in the OK-27 baseline. Retain PowerShell 7 and the existing `OnyxKitLifecycle.psm1` module and thin skill wrappers. Define and implement the durable context schema, safe updates and migration/recovery rules, plus versioned handover/outcome contracts consumed by standalone phase skills and Build. Keep phase-specific behaviour, usage calculation and Jira report format owned by their existing components.

## Technical Context

**Language/Version**: PowerShell 7.3+ for lifecycle helpers and repository validation; Markdown/YAML/JSON for skill and contract assets.
**Primary Dependencies**: Git CLI, PowerShell built-ins, installed Spec Kit and Companion skills, existing Codex/Jira integrations. No new runtime package is justified by the baseline.
**Storage**: Versioned JSON under the worktree's absolute Git directory, outside tracked files; separate from bootstrapper metadata.
**Testing**: Existing PowerShell fixtures in `tests/onyxkit-build`; isolated temporary Git repositories and lifecycle files. Plan deterministic additions for interrupted writes, lock exclusion, schema migration, evidence invalidation and handover validation.
**Target Platform**: Windows with PowerShell 7.3+ (`pwsh`) and Git worktrees used by the repository's Codex workflow.
**Project Type**: Internal developer workflow, skill and automation assets.
**Performance Goals**: Local reads and writes bounded to a small per-issue JSON record; no remote dependency on the lifecycle read/write path. No numeric latency target is defined.
**Constraints**: Preserve the established PowerShell and skill interfaces, avoid secrets and private telemetry in public artefacts, use explicit external timeouts and bounded retries, keep phase-specific interfaces out of this change, and do not make Jira the private state store.
**Scale/Scope**: One lifecycle record and at most one active mutating phase per worktree; one issue-bound record per Jira key.

## Constitution Check

- **I. Boundaries**: Pass. Reuse one lifecycle module and define consumer contracts; defer adapters and abstractions until a real integration needs them.
- **II. Compatibility**: Pass with migration work required. Preserve Build and Companion invocation behaviour and explicitly version/translate persisted data.
- **III. Behaviour tests**: Pass when implementation adds deterministic file, concurrency, interruption, and contract tests. Live Jira is not needed for those cases.
- **IV. Integrity**: Pass only if write intent, atomic replacement, exclusive writer protection, revision checks, receipts, and recoverable partial outcomes are all specified and tested.
- **V. Observability**: Pass if lifecycle/attempt/operation IDs correlate safe diagnostics and reports while secret/private usage references stay local.
- **VI. Security**: Pass if issue text is untrusted input, repository/branch/base are verified before mutation, external data is validated, and lifecycle files stay outside tracked source.
- **VII. Documentation**: Pass if contracts, migration and operator recovery describe observed behaviour and limitations.

No constitution exception is proposed. Post-design gate: **PASS**, conditional on the stated implementation and verification obligations. Existing helpers establish useful baseline behaviour, but their presence alone does not demonstrate complete specification coverage.

## Research Summary

See [research.md](./research.md). Repository evidence supports extending the current file-backed, per-worktree design. It does not establish an authoritative retention duration or a safe migration mapping for records from older, undocumented formats.

## Design Overview

See [data-model.md](./data-model.md) and [contracts/](./contracts/). Treat context as authoritative private state; handovers and outcomes are explicit data-transfer contracts; public reports are derived and redacted. A phase may be considered complete only after the observed outcome and required evidence are validated and persisted. An external operation remains pending until authoritative readback confirms the effect.

### Baseline and Planned Gaps

| Baseline evidence | OK-28 design work still required |
| --- | --- |
| Module creates schema-v1 context, issue/repository/branch/base identity, mode, attempts, receipts and reviews. | Specify field invariants, immutable identity, artefact fingerprints/dependencies and what counts as a terminal lifecycle. |
| Save uses a per-directory exclusive lock, checks current revision/lifecycle identity, writes a same-directory temp file and replaces the destination. | Specify atomic-write interruption outcomes, stale writer handling, cross-process behaviour, malformed record recovery, and deterministic migration/compatibility rules. |
| Attempt helper enforces one open attempt in its record and blocks another attempt while a prior report ID is missing. | Enforce one active mutating attempt across issue records/worktree and define complete handover/outcome validation and required hook evidence. |
| Policy includes timeouts, read-attempt limit, review gates, route profiles and null completed-record retention; fixtures cover selected helper behaviour. | Define intent/readback reconciliation for every side effect, evidence invalidation, retention blockers and tests beyond current selected fixtures. |
| Shared instructions define preflight, worker delegation, parent ownership and report reconciliation. | Make invocation payload/result shape explicit and ensure standalone wrappers and Build use the same validated contract without changing their external interfaces. |

This plan describes intended design and verification obligations; it does not claim those gaps are implemented by the current baseline.

### Compatibility and Migration

Keep `onyxkit-build` arguments and installed Companion hooks intact. Keep schema version 1 readable as the compatibility baseline. New fields are additive and defaultable where absence has an unambiguous meaning. For an unsupported future version or malformed record, stop and preserve the file for inspection. For a known older shape, migrate by writing a separately validated new record atomically while preserving the source until successful readback; never infer missing Jira/Git receipts or approval evidence. Existing records from other installations or formats require an explicit mapping before migration.

### Recovery, Atomicity, and Retention

Use a per-worktree exclusive lock, optimistic revision/lifecycle identity check, same-directory temporary file, flush/close then atomic replace, and readback validation. A lock conflict or stale revision is a rejection requiring reread and reconciliation. On interrupted replacement, accept only a fully parseable old or new revision; quarantine/retain malformed state and stop. Persist intent before an external write, inspect the service after uncertain responses, and retry only when verified incomplete. Keep the lifecycle until all receipts and reporting obligations are reconciled. Retention duration is unresolved; the current default `completedDays: null` means indefinite retention. No deletion job or automatic pruning is included until the owner sets and approves a duration and archive/recovery policy.

### Execution and Evidence

Resolve identity and phase prerequisites before mutation; verify active Jira status before SDD work. Route through the configured model/effort only when present in the runtime catalogue; a supported substitute needs approval and both requested and actual route evidence. Serialize repository-mutating phase agents per worktree. Bind artefacts and review decisions to content fingerprints/revisions; a changed input invalidates dependent evidence. Preserve existing command and hook order. Report all terminal outcomes with observed evidence and next action; `SKIPPED` requires explicit policy permission.

### Verification Approach

Extend existing PowerShell fixture tests through ordinary helper and skill entry points. Cover exact identity mismatches; lock contention and stale revision; interrupted temp write and replace; unsupported/malformed version; old-to-new migration and rollback preservation; route unavailable/approved alternate; hook order and failure; no replay of confirmed receipts; invalidation after artefact changes; redaction; and Build/Companion compatibility. Use temporary worktrees and fake external adapters. Reserve live Jira/Git integration for authorized integration runs, with no external writes in unit fixtures.

## Project Structure

```text
.agents/skills/onyxkit-build/
├── scripts/OnyxKitLifecycle.psm1       # shared policy, context and evidence helpers
├── references/phase-execution.md       # shared worker and parent execution procedure
├── references/stages.md                # phase prerequisites and outcomes
└── config/lifecycle.json               # validated defaults/overrides
.agents/skills/onyxkit-build/SKILL.md   # Build parent entrypoint, preserved
.agents/skills/onyxkit-{specify,clarify,plan,tasks,analyze,implement,converge}/SKILL.md
                                        # standalone thin wrappers, preserved
.agents/skills/speckit-*/SKILL.md       # installed Spec Kit command contracts, preserved
tests/onyxkit-build/                    # isolated PowerShell behavioural fixtures
specs/020-shared-phase-execution/
├── contracts/                          # versioned handover and outcome contracts
├── data-model.md
├── quickstart.md
├── research.md
└── plan.md
```

**Structure Decision**: Extend the existing skill, reference, module, configuration and fixture directories. Do not add a new service or tracked runtime-state directory. Contracts live with this feature's design and are later distributed alongside the shared skill assets through the existing bootstrapper.

## Complexity Tracking

No constitution violations or new runtime dependencies are proposed.
