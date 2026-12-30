---
name: onyxkit-build
description: Coordinate OnyxKit's Jira-integrated engineering lifecycle and ordered backlog using manual, semi or auto modes.
---

# OnyxKit Build

Run the common standalone stages. Build owns progression, review gates, resume and backlog coordination. Read [phase execution](references/phase-execution.md), [Jira reporting](references/jira-reporting.md), [stage operations](references/stages.md) and [delivery](references/delivery.md).

## Invocation

- Accept `--issue <key-or-url>` or the existing positional Jira issue key or URL. Accept an ordered list or comma-separated references in either form.
- Accept case-insensitive `--mode manual|semi|auto`, defaulting new builds to `auto`.
- Accept `--resume`. Preserve the existing explicit-resume workflow branch input and independently verify its Jira association. When the issue is omitted on resume, require exactly one verified association for the current repository and branch.

Import the lifecycle module from the shared phase procedure. Pass parsed argument tokens to `Resolve-OnyxBuildArguments` before mutations. Pass an explicitly supplied existing workflow branch separately as `-ResumeBranch` and verify its association before a switch. On resume, load the verified lifecycle and resolve with `-SavedMode` so an omitted `--mode` retains the saved mode. Record explicit mode changes using `Set-OnyxLifecycleMode` and save before dispatching work. If the saved mode is unavailable during recovery, obtain an explicit selection. Report the selected mode, issue, verified repository and branch or expected kickoff target before work begins.

## Stage order

Call each installed wrapper for its stage using the shared phase procedure. Supply the worker only its purpose and confirmed context. Use a fresh worker and the verified stage route for every attempt. The Build parent owns the active lifecycle and the external operation receipts. A worker runs only the delegated stage and returns evidence to its parent.

For every stage, create and save a `New-OnyxPhaseAttempt`, then generate the worker input with `New-OnyxPhaseHandover`. Validate the returned outcome with `Test-OnyxPhaseOutcome`; finalize it with `Complete-OnyxPhaseAttempt` and save before composing a report or advancing. Report content is parent-authored and redacted from verified evidence, not copied from arbitrary worker text.

1. `$onyxkit-start-build`
2. `$onyxkit-specify`
3. `$onyxkit-clarify`
4. `$onyxkit-plan`
5. `$onyxkit-tasks`
6. `$onyxkit-analyse`
7. `$onyxkit-implement`
8. `$onyxkit-converge`
9. `$onyxkit-gitflow`
10. `$onyxkit-end-build`

Record and verify a phase's result and report before advancing. Clarify may be skipped only by an explicit recorded waiver permitted by Spec Kit and project policy. For corrective convergence tasks, verify fresh Analyse evidence on the amended tasks before running Implement against them and then Converge again. Track the correction count in context. Use the configured bound for automatic corrections and pause for approval on manual correction cycles. A phase with blocking findings, failed or unverified required checks, unavailable permissions or models, an unresolved clarification or report reconciliation blocks dependent work.

## Progression and review modes

Use `Get-OnyxReviewGate` with the verified mode, stage, documented clarification waiver and mandatory gate status. Additional project controls, installed Spec Kit hooks and the constitution take precedence.

| Mode | Progression |
|---|---|
| `manual` | After every stage, including StartBuild, show the published result, evidence and next action. Wait for explicit direction to advance, revise or stop. Obtain selection for each consequential Gitflow action. |
| `semi` | Continue eligible consecutive stages. Pause after clarified specification (or Specify when Clarify was explicitly waived), after Plan, at required project gates and at engineering handover. Tasks and Analyse can follow an approved plan, with blocking analysis stopping Implement. Routine delivery actions may proceed when eligible and allowed by policy. |
| `auto` | Continue eligible consecutive stages and bounded correction cycles without routine stage approvals. When permitted, use Gitflow for a scoped commit, normal push and matching PR creation or reuse. Stop at engineering handover and all mandatory decisions or blockers. |

At a wait, save the gate, reviewed evidence, first pending operation and concrete next action. Confirm In Review when applicable through the shared procedure. Before resuming active work confirm In Progress and revalidate the actual Jira and Git state, gate evidence and applicable artefacts or revisions. A later mode change preserves pending gates and prior attempts. Reuse reports when their receipts and inputs remain valid.

## Handover, resume and backlog

Engineering handover requires clean current convergence, a verified PR for the issue's exact head and integration base, confirmed In Review and a verified Gitflow report. Record the PR and pending engineering review and UAT. An eligible action reported by Gitflow requires its applicable authorization.

A later invocation can resume to any remaining authorized Gitflow action after verifying current acceptance and branch policy. Obtain explicit merge authorization before an eligible merge. Invoke EndBuild only after checking verified integration and current review/UAT evidence and obtaining explicit closure authorization. Build leaves the Jira issue In Review at the normal engineering handover. Merge, approval, branch deletion, deployment and closure remain subject to their separate controls.

For an ordered backlog, preserve the requested order. Normalize and verify the issue URLs before changing any issue, then use `Set-OnyxBacklog` to save the remaining queue on the first active lifecycle before branch mutation. On resume without a replacement list, use its stored queue. Reject duplicate issue references. Manual and semi require explicit direction to advance after engineering handover. Auto may proceed to the next independent issue once the preceding issue's PR, In Review and verified handover report are confirmed. A dependent issue waits for the prerequisite merge. Persist the next issue as pending before starting it and give its lifecycle the remaining queue before applying external changes. On interruption, check whether the next issue's lifecycle already exists and resume that record without redoing the preceding handover. A blocker or unresolved required in-build decision pauses the queue at that issue. Return the completed handovers and PRs, pending issue and remaining queue. Pending handovers remain separately resumable through EndBuild, following normal delivery and closure authorization.
