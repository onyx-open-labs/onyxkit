# OnyxKit stage operations

Apply the [shared phase procedure](phase-execution.md) before executing any stage. Use the registered skill names below. Run only the requested stage and its required hooks. Feed verified output paths and evidence to the parent. The parent prepares each attempt with a v1 handover, verifies observed criteria and ordered hooks, and calls `Complete-OnyxPhaseAttempt` only after outcome validation. Keep actual route metadata to what the runtime observed.

## StartBuild

Resolve the authorized issue and repository remote and read the issue type and summary. Confirm active and review Jira status mappings, reachable policy, Git and Jira write permissions and required skills. Verify the repository's configured remote and integration branch. Read the current branch and worktree status before changing it. Unknown type mapping, dirty worktree, branch collision or ahead/diverged integration base is a recoverable blocker.

For a new start, use `Get-OnyxIssueBranch` with the configured prefixes, key and summary. Run `Get-OnyxGitKickoff` to check for a clean worktree and collision, fetch the integration branch and verify the base. If the preceding records belong to a different issue, preserve them. Before switching, store the new lifecycle and a pending `receipts.branch` entry with `state = 'pending'`, the returned `kickoff` record and the observed `previousBranch`. Run `Initialize-OnyxIssueBranch` against the recorded kickoff, then verify the resulting checked-out issue branch, confirmed base and Jira association. Persist the confirmed branch receipt before requesting Jira In Progress.

For explicit resume, match the issue site, remote identity and branch to the loaded record. If initialization stopped before the issue branch was created, require the explicit issue and verify the previous or integration branch against the pending kickoff before continuing. If initialization had already created the branch, verify its recorded base and branch receipt, or reconcile the same pending intent on the expected worktree. Resume protects verified work beyond the base and never resets it. If the original worktree cannot be inspected, recover solely from corroborated Git refs, PR, Jira issue and existing Spec Kit artefacts, with explicit resolution of any ambiguity. For a legacy Manager Kickoff/Closeout, preserve verified branch, base and PR, translate only corroborated phase/report evidence and mark unavailable usage honestly.

Confirm In Progress through the shared Jira transition procedure. Publish a kickoff listing issue, repository, branch, fetched base, applicable phase plan, verified status, measurement coverage and the first missing action. A Jira or report failure after branch creation leaves that branch intact and resumes the pending operation.

## Specify

Invoke `$speckit-specify` using the authorized requirements and approved references. Keep the existing associated issue branch. Apply the installed feature-path and mandatory hook rules. Resolve and persist the verified feature directory and spec path. Verify the user scenarios, acceptance criteria, testable functional and nonfunctional requirements, assumptions and unresolved questions.

## Clarify

Invoke `$speckit-clarify` with the active specification. Present material choices and record authorized answers with their affected requirement and spec revision. Return `NEEDS_REVIEW` for unanswered blocking questions. An explicit, policy-permitted waiver is required to record `SKIPPED`. Retain the waiver reference for downstream stage preflight.

## Plan

Require a current clarified specification or explicitly approved waiver. Invoke `$speckit-plan` and verify the implementation approach, dependencies, applicable constitution and standards, required research, design artefacts and contracts. Record unresolved decisions and the validated plan inputs for review.

## Tasks

Require the verified plan and all of its policy-required approvals. Invoke `$speckit-tasks` and verify an actionable `tasks.md` with ordering, dependencies, coverage and independent validation of the stated requirements. Record the task artefact fingerprint.

## Analyse

Require the current specification, plan and valid task artefacts. Invoke `$speckit-analyze` read-only. Compare the artefact fingerprints and affected worktree content before and after execution. Unexpected writes are a failure. Preserve the observed worktree and report the discrepancy. Record findings, severity and remediation. Treat constitution violations or unresolved blocking inconsistencies as blockers to Implement. Remediate via an authorized editing stage, then rerun Analyse against the changed artefacts.

## Implement

Require the current task file and passing applicable Analyse evidence. Invoke `$speckit-implement` on the approved tasks, including any corrective tasks authorized under Build or standalone scope. Apply the project standards and run applicable build, tests and quality checks. Verify actual changes and record passed, failed and unexecuted checks, task coverage and remaining work. Bind results to the current tracked and scoped uncommitted content.

## Converge

Require Implement to have executed against current task inputs and retain its validation evidence. Invoke `$speckit-converge` against the implementation and tasks. Verify its append-only behaviour, preservation of pre-existing tasks and evidence for every discrepancy. When it appends work, retain the new tasks. Apply `Get-OnyxCorrectiveAction` with the new task fingerprint, current Analyse evidence, configured automatic limit, completed correction count and cycle authorization. Re-run Analyse for the amended tasks before the corrective Implement. Blocking analysis routes to review. Persist the count after each completed correction cycle. Allow auto and semi to repeat Implement then Converge only within the configured limit and subject to policy. Manual and standalone runs return the findings and require the next action to be requested.

Clean convergence requires no unresolved required work, no blocking discrepancy and current successful validation or an authorized documented exception. Record the verified revision or worktree fingerprint. Revalidate it on a later commit or change. Confirm In Review and report the evidence and next delivery action. Jira review status does not confer UAT, merge or closure authorization.
