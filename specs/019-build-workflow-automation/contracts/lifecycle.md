# Build lifecycle interface

The commands below are Codex skills. Activate a skill in the target repository and pass its arguments as part of the invocation.

## Build and standalone commands

| Skill | Inputs and effect |
|---|---|
| `$onyxkit-build` | Start an issue lifecycle or an ordered backlog via `--issue <key-or-url>` or the existing positional form. Optionally select `--mode <manual\|semi\|auto>` or supply `--resume`. |
| `$onyxkit-start-build` | Accept a Jira issue key or URL. Establish the issue branch or explicitly resume its verified association. |
| `$onyxkit-specify` | Verify the issue specification via `$speckit-specify`. |
| `$onyxkit-clarify` | Record engineering decisions via `$speckit-clarify`. |
| `$onyxkit-plan` | Verify the plan and required design artefacts via `$speckit-plan`. |
| `$onyxkit-tasks` | Verify the ordered task list via `$speckit-tasks`. |
| `$onyxkit-analyse` | Assess current task artefacts via `$speckit-analyze`. |
| `$onyxkit-implement` | Execute approved tasks and verify applicable checks via `$speckit-implement`. |
| `$onyxkit-converge` | Verify implementation or preserve corrective tasks via `$speckit-converge`. |
| `$onyxkit-gitflow` | Present available delivery actions and execute the authorized selection. |
| `$onyxkit-end-build` | Verify accepted delivery and explicit closure authorization, then close the issue and publish the lifecycle report. |

After StartBuild, standalone stages accept an optional issue reference. If omitted, resolve it from the verified repository and branch. Ambiguous, missing or conflicting associations block mutation.

New Build runs default to `auto`. Mode values are case-insensitive and invalid values fail before mutation. A resume with no mode retains the saved mode. An explicit change is recorded and preserves outstanding gates. `manual` pauses between stages. `semi` advances between the clarified specification, plan and final engineering review gates, plus any required project gates. `auto` advances eligible stages to a verified pull request and engineering handover. Each mode respects required decisions, review and UAT, and separately authorized merge and closure. An ordered backlog advances automatically only in `auto`, after the prior issue has a verified PR and confirmed `In Review`. Dependent issues require verified integration of the prerequisite.

## Issue status, branch and phase outcomes

| Observable | Contract |
|---|---|
| Active work | Confirm `In Progress` on verified kickoff and before eligible active stages. Corrective implementation stays active. |
| Engineering handover or pause | Confirm `In Review` when authorized and available. A failed transition reports the actual observed status and blocks work that requires the target. |
| Closure | Only eligible and explicitly authorized EndBuild transitions to `Done`. |
| Branch prefixes | The profile defaults to `feat/` for story or feature, `task/` for task, and `fix/` for bug. Branch names include the issue key and a lowercase hyphenated summary slug. |
| Phase result | `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, or `SKIPPED`. Skipping requires explicit permission under the applicable phase rules. |

## Project policy

Projects may configure issue status mappings, the Jira recipient account ID, integration and closure branches, work-type prefixes, model and effort by phase, additional review gates, convergence correction limit, delivery permissions, telemetry and pricing sources, and record retention. Defaults select the `develop` integration branch. Applicable branch protection, required review, and explicit merge and closure approvals take precedence over project defaults and invocation mode. Keep credentials in authorized host integrations.

## Reports and recovery

A terminal phase attempt exposes the observed issue status, result, evidence, remaining blocker, usage coverage and next action. The public attempt marker stays stable across publication retries and changes between distinct attempts. The workflow retains the verified comment ID and reconciles an uncertain write before progress or a retry. Specify, Clarify, Plan, Tasks, Analyse, Implement, Converge and Gitflow require a verified native Jira mention. StartBuild and EndBuild support an optional mention.

The phase report labels its cost `Estimated API-equivalent cost (AUD)`. It displays the measured amount or unavailability, token and pricing coverage, source/date and measurement cutoff. EndBuild reports reconciled issue-level totals, review and delivery evidence, and a cutoff that includes its measured activity. Public reports exclude credentials, transcripts, and private telemetry identifiers.

The worktree-local versioned context records the verified issue and branch, current inputs, attempts, gates and external receipts. Evidence of an already completed effect is reused after verifying actual Git and Jira state. A changed revision or artefact invalidates the dependent approval until revalidated.
