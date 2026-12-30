# Data Model: Shared Phase Execution Foundation

Persistent state is private, issue-bound and versioned. Repository file paths below describe logical fields; the canonical file remains under the absolute Git directory (`onyxkit/lifecycle/<ISSUE>.json`). JSON field names follow the current PowerShell module's camelCase representation.

## Lifecycle context

| Field | Type | Rules |
| --- | --- | --- |
| `schemaVersion` | integer | Required; current baseline is `1`. Unknown versions are preserved and block mutation. |
| `revision` | integer | Monotonic optimistic concurrency token, incremented on each successful atomic save. |
| `lifecycleId` | 32-char lowercase hex | Stable unique identity; never reused for another issue lifecycle. |
| `issueKey`, `issueUrl` | string | Canonical key and verified HTTPS Jira URL must identify the same issue and authorized site. |
| `repository` | string | Canonical verified remote identity. |
| `branch` | string | Valid Git branch bound to this lifecycle. |
| `baseSha` | 40- or 64-char lowercase hex | Verified integration base used to establish the issue branch. |
| `mode`, `modeChanges` | enum/list | `manual`, `semi`, or `auto`; mode changes retain prior and selected values and UTC time. A mode change is not approval. |
| `createdAt`, `completedAt` | timestamp/null | UTC timestamps; completion requires a verified terminal lifecycle. |
| `stage`, `nextAction`, `pendingGate` | string/string/null | Resume cursor and actionable next operation; gates require current evidence. |
| `artefacts` | map | Repository-relative paths, role, content fingerprint/revision and producing attempt. Never trust a stale path or fingerprint. |
| `attempts` | ordered list | Phase attempts below; at most one open mutating attempt per worktree. |
| `usage` | list | Private scope/reference and coverage metadata; identifiers are excluded from public reports. |
| `receipts` | map | Pending/confirmed external operation intent and verified result. Unknown outcomes remain pending for reconciliation. |
| `reviews` | list | Decision evidence bound to gate, actor/reference, timestamp and exact reviewed revision/fingerprint. |
| `correctionCount`, `backlog` | integer/list | Bounded convergence cycle state and verified ordered issue references, where applicable. |

## Phase attempt

Required fields: unique `id`, phase, per-phase `number`, UTC `startedAt`, nullable `closedAt`, requested model and effort, actual model and effort when known, terminal result, artefact/evidence references, blocker, next action, correlation `marker`, and usage reference. A terminal result is `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, or explicitly permitted `SKIPPED`. A closed attempt is immutable except for reconciling its outstanding report receipt. A new attempt cannot start while a prior attempt or report is unresolved.

`approvedRoute` is an optional additive v1 object recording the approved model, effort, actor, reference and timestamp for a supported substitution. `requestedModel` and `requestedEffort` retain the configured route; `actualModel` and `actualEffort` are populated only after the worker's observed route is validated against the requested or approved route.

| Field | Type | Rules |
| --- | --- | --- |
| `report` | object/null | Parent-owned [phase report receipt](#phase-report-receipt). Null before report preparation. Each attempt has at most one report receipt, and its state governs publication and progression. |
| `commentId` | string/null | Compatibility field for existing records and callers. Set it to the same verified ID as `report.commentId` when confirming a receipt. An ID in an older record does not by itself confirm the receipt. |

## External receipt

Each side effect has a stable operation ID/marker, type, target, desired operation, prepared timestamp, state (`pending` or `confirmed`), and verified outcome/reference. The additive `writeRequestedAt` and `writeOutcomeUnknown` fields distinguish an intent prepared for a write from an uncertain write. `verifiedIncompleteAt` and `verifiedIncompleteReference` record authoritative evidence that permits a bounded retry. A pending receipt is not proof of success. After timeout/interruption, read the authoritative service and correlate by stable marker or identity. Confirmed effects are not replayed. If no safe readback exists, keep the operation blocked for manual reconciliation.

## Phase report receipt

This specialization of [External receipt](#external-receipt) lives in `Phase attempt.report`. The parent prepares it before contacting Jira. The attempt marker is the stable operation identifier, the verified issue identifies the target, and the saved body and format define the intended write.

| Field | Type | Rules |
| --- | --- | --- |
| `state` | enum | `pending` until authoritative Jira readback verifies the intended comment, then `confirmed`. |
| `issueId`, `marker` | string | Verified Jira issue ID on the attempt's authorized site, and the exact attempt marker embedded in the report. |
| `body`, `contentFormat` | string | Exact redacted report and the declared supported format for publication and readback comparison. |
| `publisherId`, `mentionAccountId` | string / nullable string | Expected authenticated publisher and required native mention account, if any. |
| `preparedAt`, `writeRequestedAt` | UTC timestamp / nullable UTC timestamp | Persist preparation time and record write intent before making the request. A non-null write intent means the outcome must be reconciled before another request. |
| `writeOutcomeUnknown` | boolean | True for an older bare comment ID whose write time is unknown; never permits a create retry without verified readback. |
| `expectedJiraStatus`, `expectedOutcome` | nullable strings | Parent-bound status/result represented by the redacted report; observed values may be recorded only when they match. |
| `commentId`, `confirmedAt` | nullable string / nullable UTC timestamp | Set only after Jira readback confirms a unique match for the issue, marker, body, and publisher. |
| `observedJiraStatus`, `observedOutcome`, `verifiedMentionAccountId` | nullable strings | Observed phase status and result included in the confirmed report, and the account verified in the native mention when required. |

An explicitly verified no-effect readback is retained in `verifiedIncompleteAt` and `verifiedIncompleteReference` before the parent may set a new `writeRequestedAt`. A mere empty comment result after an uncertain request is not verified no-effect evidence.

After interruption, page the verified issue's comments and look up the stable marker before considering another write. Reuse the unique verified match. Retry a create only after authoritative evidence establishes that the earlier request finished without creating a comment. Keep uncertain, conflicting, or duplicate matches pending for reconciliation. The [shared Jira reporting contract](../../.agents/skills/onyxkit-build/references/jira-reporting.md) governs readback and mention checks.

For a legacy attempt with only `commentId`, preserve the original ID and reconcile it against authoritative Jira readback before marking the new receipt confirmed. Keep the operation pending when the evidence needed to verify the intended comment is unavailable. Never infer a verified receipt or replay a write from the missing fields alone.

## Review and validation evidence

Evidence identifies the gate, decision/result, actor or validator, UTC time, exact input fingerprint(s), evidence location, and the phase attempt that produced it. Currentness is a predicate: the recorded fingerprint must equal the present input and all upstream evidence must remain current. Changed inputs invalidate dependent evidence transitively. Approval never transfers to a different issue, branch, lifecycle, or artefact revision.

## Relationships and invariants

- One lifecycle has one verified issue/repository/branch/base association.
- A lifecycle has ordered attempts; attempt IDs are unique and markers are stable across retries of reporting for that attempt.
- One mutating attempt may be active across the worktree at a time, even if another issue record is proposed.
- External receipts belong to an attempt or lifecycle operation and are reconciled before dependent work.
- Gates reference current review evidence; stage advancement cannot skip an unresolved required gate.
- Retention cannot remove an open attempt, pending receipt/report, pending gate, or evidence still needed for recovery.
- Invalid, unreadable, unsupported or conflicting state is surfaced and retained; it is not silently repaired or discarded.

## State transitions

Lifecycle: `prepared -> active -> waiting-for-gate | blocked -> active -> completed`. A terminal `completed` state requires all applicable stages, receipts, gates and reports to be reconciled. An incomplete lifecycle can remain resumable indefinitely.

Attempt: `prepared/open -> terminal outcome -> report pending -> report confirmed`. Do not start the next attempt while any part of this sequence is unresolved. A failed or blocked attempt remains in history and is never overwritten by a retry.

Receipt: `absent -> pending intent -> confirmed` or `pending intent -> reconciled incomplete -> safe retry`. There is no automatic transition from uncertain to confirmed.

## Migration and retention

Version 1 is the only observed schema. Additive changes may be read with explicit defaults; a breaking field or invariant requires a new version and deterministic converter. Validate the converted record, preserve the original, atomically save the new version, read it back and only then allow normal writes. Unknown versions and malformed JSON remain untouched for operator recovery. Keep records needed for pending operations regardless of age. The configured null retention currently means indefinite retention; deletion remains disabled pending an approved duration and archival/recovery policy.
