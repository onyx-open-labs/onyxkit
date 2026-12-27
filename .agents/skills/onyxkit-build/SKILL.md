---
name: onyxkit-build
description: Execute the complete Spec Kit software development lifecycle for a JIRA issue using sequential, specialised sub-agents with nominated models, structured handovers, quality gates and token usage reporting.
---

# OnyxKit Build

## Objective

Orchestrate the end-to-end development of a software feature using
Spec Kit, OnyxKit engineering standards and JIRA issue tracking.

## Inputs

- JIRA issue key or URL (required).
- Target repository (default: current repository).
- Target branch (optional; Phase 0 selects the default).

Request clarification if a required input is missing.

## Execution Rules

Act as the parent orchestrator responsible for coordinating
the workflow.

1. Read the applicable repository instructions.
2. Verify Spec Kit and OnyxKit are initialised.
3. Verify access to the nominated JIRA issue.
4. Verify that the required workflow commands, JIRA target statuses listed
   below, sub-agent models and reasoning levels are available. Verify that the
   issue can reach the target status for each phase before starting that phase.
5. Execute all phases sequentially. Start with Manager Kickoff after
   preflight and before any workflow status transition.
6. Spawn a new sub-agent for each phase.
7. Start each sub-agent with a fresh context.
8. Record the workflow start and each agent's spawn time in UTC. Keep the
   parent thread ID, returned agent path, and child thread ID when exposed.
   Provide a compact, structured handover to each sub-agent.
9. Require each sub-agent to read relevant repository instructions,
   engineering standards and preceding phase artefacts.
10. Wait for the current agent to finish. Collect its usage, publish one
    phase report, and retain the Jira comment ID before advancing.
11. Stop the workflow if an issue blocks progression or a workflow action
    requires human approval before it can proceed. UAT and final approval
    are part of the engineering handover after pull request creation.
12. Do not substitute unavailable models or reasoning levels
    without user approval.
13. Do not execute phase-specific work in the parent agent.
14. Do not allow multiple sub-agents to modify the repository
    concurrently.

## Workflow Configuration

| Phase     | Model       | Reasoning | JIRA target status       |
|-----------|-------------|-----------|--------------------------|
| Manager Kickoff | gpt-6.2-sol | low | Current status |
| Specify   | gpt-6-luna  | medium    | Specify                  |
| Plan      | gpt-6-luna  | high      | Plan                     |
| Tasks     | gpt-6-luna  | low       | Tasks                    |
| Implement | gpt-6.2-sol | low       | Implement                |
| Converge  | gpt-6.2-sol | low       | Converge                 |
| Manager Closeout | gpt-6.2-sol | low | In Review after pull request creation |

Preflight verifies that all five exact destination names are configured for
the Jira issue's work type. Before each phase, verify that its destination
is reachable from the issue's current status. Resolve by destination status
and confirm the status returned by Jira before running the Spec Kit command.
If Jira already shows the target status, continue without repeating the
transition. If the destination is missing or the transition fails, report the
blocker before starting the phase.

## Phase 0: Manager Kickoff

Spawn a fresh Manager Kickoff sub-agent after preflight succeeds.

Model: gpt-6.2-sol
Reasoning: low

Instructions:

1. Review the Jira issue and confirm its current status, key, summary,
   target repository, and workflow configuration.
2. Check the current Git branch. If its name is `develop` regardless of
   case, create and check out a new branch from its current HEAD. Use
   `feat/<JIRA-KEY>-<summary-slug>`, for example
   `feat/OK-7-naming-conventions-standard`. Keep the issue key as Jira
   returns it. Use a short phrase from the issue summary for the slug,
   lowercasing it and joining alphanumeric words with hyphens. Use a short
   descriptive phrase based on the issue if the summary yields no usable
   slug. Validate the name with `git check-ref-format --branch`, then use
   `git switch -c` with the validated name. If the branch already exists or
   Git refuses the switch, report the blocker and preserve the existing
   branches and worktree. On other branches, keep the current branch as the
   default. Resolve any conflict with an explicitly requested target branch
   before proceeding.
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

- The workflow branch is checked out. When starting on `develop`, the new
  branch begins at the original `develop` HEAD.
- Jira confirms the kickoff comment and its ID.
- The comment identifies the repository and branch and lists the planned
  phases and their outcomes in order.
- The issue retains its preflight status.

## Phase 1: Specify

Spawn a new Specify sub-agent.

Model: gpt-6-luna
Reasoning: medium

Instructions:

1. Transition the JIRA issue to "Specify".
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

1. Transition the JIRA issue to "Plan".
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

1. Transition the JIRA issue to "Tasks".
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

1. Transition the JIRA issue to "Implement".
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

1. Transition the JIRA issue to "Converge".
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
   a message that follows `onyx-conventional-commits`, describes the change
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
the orchestrator transitions the issue to the exact Jira destination
`In Review`. Confirm the destination returned by Jira, or accept the
current status if Jira already shows `In Review`. Collect Manager Closeout
usage and publish the final Jira report with the commit and pull request
links, the confirmed status, and the handover for engineer UAT and final
approval. If the transition fails, report the actual status and blocker in
the final comment. The workflow ends at the engineering handover.

## Sub-Agent Handover

Provide each sub-agent with only the information required to
execute its nominated phase:

- JIRA issue key and URL.
- Repository path and working branch.
- Phase instructions and completion criteria.
- Relevant specification and artefact paths.
- Previous phase outcomes.
- Relevant engineering decisions.
- Outstanding issues and constraints.

Avoid passing full conversation histories or unnecessary artefact
contents.

Require each agent to read the relevant artefacts directly from
the repository.

## Phase Report

Give every sub-agent the template below. The sub-agent provides the work,
artefacts, decisions, validation, blockers and handover. The orchestrator
adds the configured model and reasoning, confirms the Jira status, measures
usage and publishes the comment. For Manager Kickoff, append the phase
report to the kickoff comment using its returned ID and preserve the
announcement. For Manager Closeout, include the phase report in the final
Jira comment. If a phase is retried, update its existing comment and retain
each attempt's outcome and measurement. Report `Not run` in the workflow
summary for phases that never started.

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

| Input | Cached input | Output | Reasoning | Total | Coverage | Source |
| ---: | ---: | ---: | ---: | ---: | --- | --- |
| <count> | <count> | <count> | <count> | <count> | <Measured, Partial, or Unavailable> | <runtime source or reason unavailable> |
```

### Collect token usage

1. In preflight, check for per-agent usage in the runtime tooling. When
   running in Codex, also check for readable local session logs under
   `$CODEX_HOME/sessions` or `~/.codex/sessions`. This check is independent
   of Spec Kit Companion timing and Python. Continue if neither source is
   exposed, and report the specific limitation.
2. After the agent finishes, prefer usage tied to its completed run from
   the runtime. In Codex, use the local fallback when the agent tools omit
   usage. Run this from the skill directory, passing the parent thread ID
   explicitly if `CODEX_THREAD_ID` is unavailable:

   ```powershell
   ./scripts/Get-PhaseTokenUsage.ps1 -AgentPath $phaseAgentPath -SpawnedAt $phaseSpawnedAt
   ```

   The reader matches the parent ID, agent path and UTC spawn window to the
   child rollout. Use `-ThreadId` if known and `-ObservedAt` to bound a
   historical run. The reader returns counters from the final cumulative
   `total_token_usage` event before the first completed child turn. If the
   rollout or completion event has not appeared yet, retry the read once
   before publishing. Use only numeric counters in reports. Keep session
   IDs, local paths and transcript contents out of Jira.
3. Record the runtime's total and the input, cached input, output and
   reasoning fields separately. Cached input is included in input and
   reasoning is included in output for Codex. Never add those subsets again
   or sum cumulative snapshots. Preserve reported zeroes. Use `Unavailable`
   for an absent counter and explain the cause. Mark coverage `Partial`
   if only some counters or attempts were measured. Use a separate row per
   attempt and count each measured attempt once. Never estimate usage.

## Failure Handling

When a phase fails or is blocked:

1. Stop progression to subsequent phases.
2. Publish the phase report with the failure and supporting details in Jira.
3. Report the blocker to the user.
4. Preserve existing work and phase artefacts.
5. Request clarification or approval where required.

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
- Token usage by phase and measured phase-agent subtotal, including Manager
  Kickoff and Manager Closeout.
- Number of measured phase attempts out of the number that ran. Mark the
  subtotal as partial if any attempt lacks a measured total.
- Orchestrator usage, if a runtime measurement is scoped to this workflow.
  State its coverage separately. Report a workflow total only when both
  phase-agent and orchestrator usage are measured for the complete run.
- Build and test results.
- Generated artefacts.
- Commit SHA and subject, push result, and pull request URL with head and base.
- Outstanding issues.
- Engineering handover for UAT and final approval.
- Final JIRA issue status.

Use the same token columns as the phase report in the workflow summary.
Calculate each subtotal only from measured values for that column and mark
incomplete columns as partial. Keep the measured phase-agent subtotal
visible when complete workflow usage is unavailable.
