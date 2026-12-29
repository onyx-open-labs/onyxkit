# Lifecycle data model

Each build has one private, versioned record under its Git worktree administrative directory. The lifecycle owns phase attempts, usage records, external operation receipts and review evidence. Public Jira reports identify the lifecycle and attempt by stable correlation markers and omit private session identifiers and runtime paths.

## Build context

| Field | Rule |
|---|---|
| `schemaVersion`, `lifecycleId`, `createdAt` | Identify the record format, one lifecycle and its UTC creation time. |
| `issueKey`, `issueUrl`, `repository`, `branch`, `baseSha` | Bind one authorized Jira issue to one canonical repository, verified issue branch and fetched starting commit. In an incomplete StartBuild, independently verify each identity before persisting it as established. |
| `mode` and mode changes | Persist `manual`, `semi` or `auto`. Resume retains the saved mode unless explicitly changed. Record the old and new values and the time of a change. |
| `stage`, `nextAction`, `pendingGate` | Describe the current stage, the first unresolved operation and any decision that blocks it. A mode change leaves gate decisions intact. |
| `backlog` | Contains the ordered remaining verified Jira issue URLs. Keep the next issue pending until its lifecycle has been established and can be resumed. |
| Artefact references | Record repository-relative paths and the revisions or fingerprints used to evaluate prerequisites and approvals. Re-read changed artefacts before resuming affected stages. |
| Convergence and delivery evidence | Record the bound corrective cycle count, required check results, verified PR references and the accepted revision when known. |

Write under an exclusive worktree lock and replace the record atomically. Serialize mutating phase agents per worktree. Reject an unsupported schema, ambiguous association or mismatch before mutation. A pending kickoff records the prior branch, expected integration branch and fetched base so explicit resume can reconcile the interval before issue branch creation. Reconstruct legacy and cross-machine records from corroborated Jira, Git and Spec Kit evidence. Retain active and recoverable records. The archival eligibility check requires the configured age, a verified closure receipt and a confirmed final EndBuild report.

## Phase attempt

An attempt belongs to one lifecycle and one stage. It has a unique ID, phase-local attempt number, UTC start and finish, requested and available actual model and reasoning, verified input and output references, validation outcomes, blockers and next action. A terminal result is `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW` or permitted `SKIPPED`. Preserve prior attempts when a phase executes again. Record a report retry against the existing attempt and publication operation.

## Usage record

A usage record belongs to a phase attempt or a separately attributable orchestration interval. Store its scoped measurement ID, source, provider and billing semantics, actual model and tier, UTC interval and cutoff, input/cached/output/reasoning counters, and exclusions. Use nonnegative counters, preserve measured zero and validate subset relationships where the provider includes cached input or reasoning in the corresponding total. Identify overlapping parent and child measurements and sum each attributable scope once.

Store verified unit rates, effective or retrieval date, native currency and a dated conversion to AUD. Use the identity conversion for native AUD rates. Keep exact values through aggregation and round the reported AUD estimate to four decimal places. Keep token coverage and cost coverage independent. The closing cutoff excludes future reporting activity and includes measured EndBuild work up to that cutoff.

## External receipt

A receipt binds one lifecycle and operation to the attempt that requested it. Store a stable operation key, target, state and verified result. Evidence may include a Jira destination and observed status, comment ID and native mention account ID, commit SHA, observed remote head, or matching PR identity, head, base and verified merge. Persist pending intent before an external write. Where the outcome is uncertain, discover and verify the actual result by marker or external identity before considering a retry. A confirmed operation is reused. A missing report or required mention blocks automatic progression until its publication is verified.

## Review evidence

Each decision records the gate or authorized action, decision and actor or approval reference, UTC time, and exact artefact fingerprint or reviewed revision. Record UAT outcome, validation evidence and permitted exceptions with their scope and authorization. Changes to inputs or the reviewed revision invalidate affected decisions and downstream verification. Gate approval, merge approval and closure authorization are distinct decisions.

## State transitions

| State | Evidence needed to advance |
|---|---|
| New → Active | Verify issue association, issue branch and base, confirm Jira In Progress, and verify kickoff publication. |
| Active → Held | Preserve a mandatory gate, blocker, failed check, uncertain operation or report needing reconciliation. Confirm In Review where possible and record the actual Jira status. |
| Held → Active | Verify the resolution against current evidence. Confirm In Progress when work resumes and run the first unfinished operation. |
| Active → Review | Verify convergence for current inputs, passing required checks or authorized exceptions, matching PR and confirmed In Review. Corrective tasks cycle back through Implement within the configured bound. |
| Review → Active | Record requested changes and revalidate affected approvals, artefacts and checks. |
| Review → Integrated | Verify authorized integration of the approved revision under project policy. |
| Integrated → Done | Verify closure authorization, current acceptance and integration, then confirm Jira Done and reconcile the final report. If publication fails after the transition, retain Jira Done and a pending report until publication is verified. |
