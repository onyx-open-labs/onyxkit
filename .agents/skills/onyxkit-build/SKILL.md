---
name: onyxkit-build
description: Execute the complete Spec Kit software development lifecycle for a Jira issue or an ordered backlog of Jira issues using sequential, specialised sub-agents, a branch per issue, quality gates and token usage reporting.
---

# OnyxKit Build

## Objective

Orchestrate the end-to-end development of a software feature using
Spec Kit, OnyxKit engineering standards and JIRA issue tracking.

## Inputs

- Jira issue key or URL, or an ordered list of keys or URLs (required).
- Target repository (default: current repository).
- Existing workflow branch (optional for explicitly resuming an issue).

Request clarification if a required input is missing.

## Execution Rules

Act as the parent orchestrator responsible for coordinating
the workflow.

1. Read the applicable repository instructions.
2. Verify Spec Kit and OnyxKit are initialised.
3. Verify access to the nominated JIRA issue.
4. Verify that the required workflow commands, Jira statuses listed in
   [Jira Status Updates](#jira-status-updates), sub-agent models and reasoning
   levels are available.
5. Execute all phases sequentially. Start with Manager Kickoff after
   preflight and before any workflow status transition.
6. Spawn a new sub-agent for each phase.
7. Start each sub-agent with a fresh context.
8. Record the workflow start and each agent's spawn and finish times in UTC.
   Keep the parent thread ID, returned agent path, and child thread ID when
   exposed. Provide a compact, structured handover to each sub-agent.
9. Require each sub-agent to read relevant repository instructions,
   engineering standards and preceding phase artefacts.
10. Wait for the current agent to finish. Collect its usage privately,
    publish one phase report, and retain the Jira comment ID before
    advancing. Publish token usage only in the closing Jira summary.
11. Pause when a phase fails, a blocker prevents progression, or a review
    gate or workflow action requires human approval. Follow
    [Failure Handling](#failure-handling). UAT and final approval are part of
    the engineering handover after pull request creation.
12. Do not substitute unavailable models or reasoning levels
    without user approval.
13. Do not execute phase-specific work in the parent agent.
14. Do not allow multiple sub-agents to modify the repository
    concurrently.

## Ordered Backlog

For a list of issues, run the complete workflow for one issue at a time in
the supplied order. Apply preflight and Phase 0 separately to each new
issue. Keep phase reports and usage totals scoped to the individual issue.

Advance only after the current issue has a verified pull request into
`develop`, Jira confirms `In Review`, and the final Jira usage report has
been published. Independent issues can proceed while earlier pull requests
are in review. If the next issue depends on an earlier change, wait until
that change is merged into `develop` before starting the next issue.

If an issue is blocked or needs approval, preserve its branch and artefacts
and pause the backlog at that issue. Report completed issues and their pull
requests, the issue awaiting action, and the remaining issues in order. On
resume, continue from the first unfinished step and leave completed runs
intact.

## Companion Metadata Preflight

During command preflight, check that the current execution environment can
run the installed Companion metadata writer. From the repository root,
try `python3`, `python`, or on Windows `py -3`. Verify the candidate with
`--version` and then run
`<python command> .specify/extensions/companion/scripts/write-context.py --help`.
Use the first command that reports Python 3 and starts the writer successfully.

If the sandbox cannot discover or launch Python, repeat the version and help
probes through the approved repository-shell execution path, when available.
Record whether that path was required. Pass the verified command and execution
mode to each phase that runs a Companion hook. Substitute the verified Python
command in the installed hook instructions and preserve the script and its
arguments. When the command requires approved execution, request it for the
specific hook invocation and run it from the repository root.

If the prescribed hook cannot run after those checks, follow its documented
fallback. Report the specific metadata operation skipped and the observed
cause. Record a metadata-only skip as a limitation when the hook permits the
phase to continue. A successful fallback invocation needs no limitation entry.

## Workflow Configuration

| Phase | Model | Reasoning |
|---|---|---|
| Manager Kickoff | gpt-6.2-sol | low |
| Specify | gpt-6-luna | medium |
| Plan | gpt-6-luna | high |
| Tasks | gpt-6-luna | low |
| Implement | gpt-6.2-sol | low |
| Converge | gpt-6.2-sol | low |
| Manager Closeout | gpt-6.2-sol | low |

## Jira Status Updates

Preflight verifies that `In Progress` and `In Review` are configured for the
Jira issue's work type. Check reachability from the issue's current status
when each move is needed. If preflight cannot verify either status, report
the blocker before kickoff with the actual Jira status, if known.

1. Read the current Jira issue status. If it already matches the target, skip
   the transition and use the current status as confirmation.
2. Otherwise, resolve an available transition by its exact destination status.
   Request that transition and confirm that the status Jira returns matches
   the target before proceeding.
3. If the current-status read or transition lookup fails, the destination is
   unavailable, the transition fails, or the returned status does not match,
   report a blocker with the requested destination, the actual Jira status
   and the reason. Read the issue again after a failed transition to
   establish the actual status. If the current status cannot be verified,
   say so and include the last observed status if available. Do not claim
   the target was reached. Stop work that requires the unconfirmed target
   and preserve the work for resumption.

Never transition to `Done` as part of the build. Final approval is a separate
decision.

## Phase 0: Manager Kickoff

Spawn a fresh Manager Kickoff sub-agent after preflight succeeds.

Model: gpt-6.2-sol
Reasoning: low

Instructions:

1. Review the Jira issue and confirm its current status, key, summary,
   target repository, and workflow configuration.
2. For each new issue, verify the working tree is clean, including untracked
   files, before switching branches. Identify the remote for the target
   repository and fetch its `develop` branch. Record the fetched commit SHA.
   Switch to local `develop`, creating it from the fetched commit if needed.
   Verify local `develop` is at that commit or is an ancestor of it, then
   fast-forward only and confirm `develop` HEAD equals the fetched commit.
   If the tree is dirty, the target remote or its `develop` branch cannot be
   verified, local `develop` is ahead or has diverged, or a Git command
   fails, report the blocker and preserve existing work.

   Create and check out a new branch from the verified `develop` HEAD. Use
   `feat/<JIRA-KEY>-<summary-slug>`, for example
   `feat/OK-7-naming-conventions-standard`. Keep the issue key as Jira
   returns it. Use a short phrase from the issue summary for the slug,
   lowercasing it and joining alphanumeric words with hyphens. Use a short
   descriptive phrase based on the issue if the summary yields no usable
   slug. Validate the name with `git check-ref-format --branch`, then use
   `git switch -c` with the validated name. If the branch already exists or
   Git refuses the switch, report the blocker and preserve the existing
   branches and worktree. Confirm the new branch HEAD equals the recorded
   `develop` commit before running Specify.

   For an explicit resume, verify the existing branch belongs to the same
   Jira issue using the prior kickoff record or confirmed workflow handover.
   Reuse that branch and continue from the first unfinished step. If its
   ownership or the working tree state is unclear, report the blocker and
   preserve existing work.
3. Verify the active workflow branch and post a Jira issue comment titled
   `OnyxKit Build | Phase 0 | Manager Kickoff`.
   State that the build workflow has begun, identify the repository and
   branch, and list the planned steps in this order:

   1. **Specify** captures requirements and acceptance criteria.
   2. **Plan** documents the implementation approach and validation.
   3. **Tasks** breaks the plan into ordered implementation tasks.
   4. **Implement** completes the tasks and runs applicable checks.
   5. **Converge** verifies alignment with the requirements and re-runs
      affected checks.
   6. **Manager Closeout** reviews the evidence, commits and pushes the
      verified changes, opens a pull request into `develop`, and hands the
      issue over in `In Review` for UAT and final approval.

4. Leave the issue in its current status. Return the verified branch, Jira
   comment ID, and phase report to the orchestrator. If the comment write is
   unclear, check the issue for the kickoff comment before retrying. The
   orchestrator uses the verified branch in all subsequent handovers.

Completion criteria:

- The workflow branch is checked out. For a new issue, its starting commit
  matches the fetched `develop` commit for the target repository. For a
  resumed issue, the existing branch is verified against that Jira issue.
- Jira confirms the kickoff comment and its ID.
- The comment identifies the repository and branch and lists the planned
  phases and their outcomes in order.
- The issue retains its preflight status.

## Phase 1: Specify

Spawn a new Specify sub-agent.

Model: gpt-6-luna
Reasoning: medium

Instructions:

1. Confirm `In Progress` using [Jira Status Updates](#jira-status-updates)
   before starting or resuming work in this phase.
2. Retrieve and review the JIRA issue requirements.
3. Execute the installed Spec Kit Specify workflow on the verified branch
   from Phase 0. Reuse that branch for specification setup.
4. Resolve requirements ambiguities where possible.
5. Validate the generated specification.
6. Return the phase report and handover to the orchestrator.

Completion criteria:

- Specification generated.
- Requirements and acceptance criteria documented.
- No outstanding blocking ambiguities.

## Phase 2: Plan

Spawn a new Plan sub-agent.

Model: gpt-6-luna
Reasoning: high

Instructions:

1. Confirm `In Progress` using [Jira Status Updates](#jira-status-updates)
   before starting or resuming work in this phase.
2. Review the specification and engineering standards.
3. Execute the installed Spec Kit Plan workflow.
4. Validate architecture and implementation decisions.
5. Return the phase report and handover to the orchestrator.

Completion criteria:

- Implementation plan generated.
- Technical decisions documented.
- Applicable engineering standards satisfied.

## Phase 3: Tasks

Spawn a new Tasks sub-agent.

Model: gpt-6-luna
Reasoning: low

Instructions:

1. Confirm `In Progress` using [Jira Status Updates](#jira-status-updates)
   before starting or resuming work in this phase.
2. Review the specification and implementation plan.
3. Execute the installed Spec Kit Tasks workflow.
4. Validate task completeness and dependencies.
5. Return the phase report and handover to the orchestrator.

Completion criteria:

- Implementation tasks generated.
- Tasks are traceable to requirements.
- Task dependencies and execution order are defined.

## Phase 4: Implement

Spawn a new Implement sub-agent.

Model: gpt-6.2-sol
Reasoning: low

Instructions:

1. Confirm `In Progress` using [Jira Status Updates](#jira-status-updates)
   before starting or resuming work in this phase.
2. Review the specification, implementation plan and tasks.
3. Execute the installed Spec Kit Implement workflow.
4. Apply all applicable OnyxKit engineering skills and standards.
5. Implement the approved tasks.
6. Execute applicable builds and automated tests.
7. Return the phase report and handover to the orchestrator.

Completion criteria:

- Implementation tasks completed.
- Application builds successfully.
- Applicable automated tests pass.
- No unresolved blocking implementation issues.

## Phase 5: Converge

Spawn a new Converge sub-agent.

Model: gpt-6.2-sol
Reasoning: low

Instructions:

1. Confirm `In Progress` using [Jira Status Updates](#jira-status-updates)
   before starting or resuming work in this phase.
2. Execute the installed Spec Kit Converge workflow.
3. Verify alignment between requirements, implementation and tests.
4. Review compliance with engineering standards.
5. Resolve discrepancies within the approved scope.
6. Re-run affected builds and tests.
7. Return the phase report and handover to the orchestrator.

Completion criteria:

- Requirements satisfied.
- Implementation and specification aligned.
- Applicable quality checks passed.
- No unresolved blocking discrepancies.

## Phase 6: Manager Closeout

Spawn a fresh Manager Closeout sub-agent.

Model: gpt-6.2-sol
Reasoning: low

Instructions:

1. Review all preceding phase reports.
2. Verify completion of requirements and acceptance criteria.
3. Verify completion of implementation tasks.
4. Review build, test and quality-check results.
5. After verification passes and any blockers are resolved, confirm that
   the active workflow branch is the intended pull request head and that the
   target repository has a `develop` branch. From the repository root, run
   `git add -A` to stage the entire working tree, including additions,
   modifications and deletions. Review the staged change and commit it with
   a message that follows `onyxkit-conventional-commits`, describes the change
   and references the Jira issue. Record the commit SHA and verify the
   working tree is clean. On retry, reuse an already verified workflow commit
   when it contains the full change and the working tree is clean.
6. Use a normal push to publish the workflow branch to the remote for the
   target repository. Set the upstream if the branch has none and confirm
   that the remote head contains the resulting commit. Open a pull request
   in the target repository with the workflow branch as head and `develop`
   as base. Include the Jira issue link, a summary of changes, and validation
   results. Reuse an open pull request for the same head and base if one
   exists. Confirm the pull request URL, head and base.
7. Return the phase report and confirm whether the change is ready for
   engineering review. Include the commit SHA and subject, pull request URL,
   head and base, UAT and final approval needed, and any remaining blockers.

After Manager Closeout verifies the change and confirms the pull request,
the orchestrator confirms `In Review` using [Jira Status Updates](#jira-status-updates).
Collect Manager Closeout usage and publish the Jira closeout report with the
commit and pull request links, the confirmed status, and the handover for
engineer UAT and final approval. If `In Review` cannot be confirmed, report
the actual status and blocker in the closeout comment and pause the handover.
Publish the token usage summary after the closeout report as the final Jira
action, subject to its pause rules.

## Sub-Agent Handover

Provide each sub-agent with only the information required to
execute its nominated phase:

- JIRA issue key and URL.
- Repository path and working branch.
- Phase instructions and completion criteria.
- Relevant specification and artefact paths.
- Previous phase outcomes.
- Relevant engineering decisions.
- Verified Companion Python command and execution mode, when the phase uses hooks.
- Outstanding issues and constraints.

Avoid passing full conversation histories or unnecessary artefact
contents.

Require each agent to read the relevant artefacts directly from
the repository.

## Phase Report

Give every sub-agent the template below. The sub-agent provides the work,
artefacts, decisions, validation, blockers and handover. The orchestrator
adds the configured model and reasoning, confirms the Jira status and
publishes the comment. For Manager Kickoff, append the phase
report to the kickoff comment using its returned ID and preserve the
announcement. For Manager Closeout, include the phase report in the final
Jira closeout comment. If a phase is retried, update its existing comment
with each attempt's outcome and retain the measurements privately for the
closing summary.

```markdown
## OnyxKit Build | Phase <number> | <name>

- **Result** <PASSED | FAILED | BLOCKED>
- **Issue and Jira status** <issue key> | <observed status>
- **Repository and branch** <repository> | `<branch>`
- **Configured model and reasoning** `<model>` | <effort>
- **Work performed** <brief outcome>
- **Artefacts** <repository-relative paths and whether added or updated, or None>
- **Decisions** <decisions that affect later work, or None>
- **Validation** <checks and outcomes, plus reasons for skipped or inapplicable checks>
- **Blockers and limitations** <items and their impact, or None>
- **Handover** <next phase and inputs, review readiness, or action needed>
```

## Usage Reporting

Use [onyxkit-usage-reporting](../onyxkit-usage-reporting/SKILL.md) to collect,
validate, price, aggregate and format usage for the build. The orchestrator
keeps the measurements privately and handles publication.

1. During preflight, identify available telemetry sources using the reporting
   skill. Build execution can proceed when usage or pricing is unavailable.
2. After each phase attempt ends, including failures and retries, use the
   skill's collection and validation steps with `Agent` scope. Record the
   phase, attempt number, result, requested model, reasoning level, UTC spawn
   and finish times, and available thread and agent identifiers. Retain one
   usage record per attempt, including records with missing measurements.
   For the Codex session-log fallback, use the existing
   [Get-PhaseTokenUsage.ps1](scripts/Get-PhaseTokenUsage.ps1) utility. If the
   child rollout or completion event has not appeared, retry the read once.
3. After confirming the Jira closeout report or the last failure report for
   a run that ends early, record the workflow finish time and prepare the
   usage report. Use `Workflow` scope and `Parent orchestrator` as the
   destination. Provide the workflow name (`OnyxKit Build`), run identifier,
   result, UTC start and finish, configured phases in workflow order, phase
   attempts, scoped orchestrator telemetry, and any verified local pricing.
4. Refresh orchestrator telemetry immediately before publishing the Jira usage
   comment, after all other workflow and Jira actions. Use the latest
   validated counters attributable to the workflow through that cutoff.
   For cumulative session telemetry, use the latest snapshot and subtract a
   verified pre-run baseline when the session includes earlier work. If the
   baseline cannot be verified, use a narrower attributable interval and
   describe its coverage. Recalculate the report if a confirmed retry gives
   a later snapshot.
5. Use the reporting skill's validated measurements and priced subtotals for
   the build's published reports. This build-specific presentation applies to
   both the Jira comment and the final workflow report.

   - Keep the per-phase rows, measured phase-agent subtotal, and orchestrator
     row. Show `Not run` for phases that never started.
   - Report a complete workflow total when coverage is complete. Otherwise,
     report an **Indicative workflow total** using the sum of the latest
     attributable phase-agent and orchestrator measurements, including
     retries, through the publication cutoff. Sum verified API-equivalent
     costs separately for the portion that can be priced. Count each execution
     once and preserve measured zeros.
   - Include the UTC snapshot cutoff and measured attempt count. Briefly name
     any usage or pricing excluded, such as final publication and response
     activity after the snapshot. State the scope of the cost subtotal when
     it covers a smaller portion than the token subtotal.
   - Omit metrics with no verified basis. Use an em dash for such cells in a
     shared table and explain the gap once in the coverage note. If no usage
     was captured, omit the numeric total and state that no attributable
     measurements were captured. Keep session IDs, local paths and transcript
     contents out of Jira.

## Failure Handling

When the workflow pauses at a review gate or a blocker:

1. Stop progression to subsequent phases.
2. Confirm `In Review` using [Jira Status Updates](#jira-status-updates).
   If confirmation fails, keep the workflow paused and report the additional
   blocker. When the pause follows a failed move to `In Review`, report that
   failure without retrying the same move as part of the pause.
3. Publish the phase report with the actual Jira status and the reason for the
   pause, including any failure details. Report the blocker or review needed
   to the user.
4. Preserve existing work and phase artefacts.
5. Request clarification or approval where required.

Before resuming active work after Manager Kickoff, confirm `In Progress`
using [Jira Status Updates](#jira-status-updates) at the first unfinished step.

If closeout fails at commit, push, or pull request creation, record the
failed step and any commit SHA or pull request already created. Resume at
the first unfinished step after resolving the blocker.

Do not mark incomplete work as successful.
Only hand over the issue for UAT and final approval after the pull request
and the `In Review` status are confirmed.

## Final Workflow Report

Return a consolidated report containing:

- JIRA issue reference.
- Overall workflow status.
- Repository and branch.
- Phase results.
- Models and reasoning levels used.
- The usage report from `onyxkit-usage-reporting`, including measurement
  coverage, duration and estimated API-equivalent cost.
- Build and test results.
- Generated artefacts.
- Commit SHA and subject, push result, and pull request URL with head and base.
- Outstanding issues.
- Engineering handover for UAT and final approval.
- Final JIRA issue status.

### Publish the Jira token usage summary

As the final Jira action, post the build's usage report as one comment
titled `OnyxKit Build | Token Usage Summary` on the same issue. Apply the
publication cutoff and indicative total rules in [Usage Reporting](#usage-reporting).
Defer publication while the workflow is paused for approval or a recoverable
blocker. Confirm the comment and retain its ID. If the write is unclear,
check for the comment before refreshing the snapshot and retrying.
