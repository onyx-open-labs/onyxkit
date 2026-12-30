# Phase Outcome Contract v1

The worker returns one result for the matching handover. The parent validates it against observed worktree, files, external service state and applicable gates before persisting a terminal attempt or advancing.

## Required fields

| Field | Contract |
| --- | --- |
| `contractVersion` | Integer `1`. |
| `lifecycleId`, `attemptId`, `correlationMarker`, `phase` | Must match the open attempt exactly. |
| `result` | `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, or policy-permitted `SKIPPED`. |
| `summary` | Concise safe description of the observed result. No secrets, raw private telemetry IDs, or unrelated customer data. |
| `evidence[]` | Check/criterion, observed result, evidence path or verified external reference, and input fingerprints. |
| `artefacts[]` | Produced/changed repository-relative paths, roles and post-run fingerprints; empty when none. |
| `requestedRoute`, `actualRoute` | Requested and observed model/effort; report unavailability rather than inventing actual metadata. |
| `hooks[]` | Hook name/order and actual completion result; required hooks must be present. |
| `externalOperations[]` | Operation marker, intent, observed state and receipt reference. Uncertain remains pending. |
| `blockers[]`, `nextAction` | Concrete unresolved conditions and first safe next action. |
| `usageReference` | Private local reference only; public reports use redacted aggregate/coverage details. |

## Result rules

- `PASSED`: every required criterion has current observed evidence and mandatory hooks completed.
- `FAILED`: execution ran and a required criterion failed. Preserve partial artefacts and receipts.
- `BLOCKED`: a prerequisite, permission, service, branch, lock or safe-recovery condition prevented completion.
- `NEEDS_REVIEW`: a human decision, approval, ambiguity, or required review is pending.
- `SKIPPED`: only when an explicit policy/waiver permits it; include the authorization reference and affected criteria.

Missing or contradictory evidence cannot be upgraded based on process exit or file existence. Parent validation may downgrade a worker result, but cannot fabricate evidence. A failed/blocked attempt remains append-only; corrections use a new attempt after reconciliation. Any input fingerprint change invalidates dependent evidence and gates.
