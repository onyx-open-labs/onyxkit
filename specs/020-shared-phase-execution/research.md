# Research: Shared Phase Execution Foundation

## Decision: Extend the current local lifecycle module and JSON state

**Rationale**: `.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1` already resolves lifecycle state under the absolute Git directory, separates it from tracked bootstrap metadata, checks issue/repository/branch identity, uses an exclusive lock, compares revisions, writes a same-directory temporary file, then replaces the destination. `tests/onyxkit-build/Test-LifecycleContext.ps1` exercises identity mismatch, stale revision rejection, branch kickoff recovery, active phase fencing and retention eligibility. Extending this implementation fits the Windows PowerShell/Git toolchain and avoids an additional store or service.

**Alternatives considered**: Tracked repository state would expose private execution metadata and create merge conflicts. A remote database adds an unavailable service dependency. A new storage library has no demonstrated need for these small local records.

## Decision: Separate authoritative context from phase handover and outcome contracts

**Rationale**: Existing phase wrappers call the shared procedure, and the module creates an attempt with a stable marker, phase, ordinal and requested route. A common handover and outcome shape lets Build and standalone workers exchange evidence without giving consumers ownership of context. A command exit or artefact presence is not enough to establish success.

**Alternatives considered**: Free-form handover prose is not reliably validated or resumed. Making every phase own a different context shape duplicates lifecycle rules and weakens compatibility.

## Decision: Treat external operations as intent followed by reconciliation

**Rationale**: The shared procedure already directs writers to persist intent before a service call, inspect authoritative state after uncertain results, and avoid duplicate effects. Existing fixtures cover stale revisions and Jira report marker reconciliation. The contract must preserve that pattern for branch, status, comment, commit, PR and merge receipts.

**Alternatives considered**: Blind retries can duplicate side effects; rollback can discard a confirmed external or local effect. Exactly-once delivery cannot be assumed across independent services.

## Decision: Preserve schema version 1 and fail closed on unknown versions

**Rationale**: Current constructors and readers use schema version 1. The reader rejects any non-v1 record. No earlier schema or converter is present in this repository. Additive fields are compatible only when absence has a defined default; semantic changes require a new version and explicit converter.

**Alternatives considered**: Guessing unknown fields or receipts could invent evidence. Deleting incompatible records would remove recovery state.

## Decision: Retain unresolved lifecycle records until retention is approved

**Rationale**: `.agents/skills/onyxkit-build/config/lifecycle.json` sets `retention.completedDays` to null. The archive-candidate helper only selects completed records after a configured number of days and requires completed attempts, confirmed comment IDs and confirmed receipts. No removal policy or compliance duration is recorded.

**Alternatives considered**: Choosing an arbitrary age could delete evidence too early or retain private metadata too long. The safe implementation is to preserve records and block automatic deletion until the policy owner approves a duration and recovery/archive rules.

## Decision: Use fingerprints to invalidate dependent review and validation evidence

**Rationale**: Review evidence already includes a revision and `Test-OnyxReviewEvidence` requires exact equality with the current revision. Convergence helpers compare task fingerprints. Extending this to artefacts and dependency links makes stale checks visible.

**Alternatives considered**: Timestamps do not prove content identity. A global revision alone invalidates too much and does not explain which source changed.

## Decision: Reuse installed commands, hooks and existing configuration

**Rationale**: `.specify/extensions.yml` registers mandatory Companion before/after Plan hooks; wrappers preserve installed `$speckit-*` entry points. Existing policy configures phase routes, status names, timeouts, retries, review gates and retention. Runtime model availability still requires a catalogue check.

**Alternatives considered**: Replacing Spec Kit or changing hook invocation would break established workflows and is outside OK-28.

## Verified limits and remaining decisions

- Local PowerShell helpers and fixture files show intended baseline behavior; they do not prove every write interruption, cross-process race or live integration case.
- The standards index, repository architecture, configuration and security, data migrations, contracts and compatibility, and testing guidance match the corresponding revisions on local `main`. The active Spec Kit constitution also matches local `main`.
- Exact retention duration and authorized archive/delete actor are not specified. A policy owner must select these before automatic retention is implemented.
- No converter for pre-schema-1 lifecycle records exists. Confirm whether such records exist before migration implementation; if found, provide an explicit source format and mapping.
- Jira transition, issue permissions, runtime model catalogue, native mention, and external repository capabilities depend on authenticated tools and must be verified at runtime.
