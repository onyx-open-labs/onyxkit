# Implementation Plan: Simplify Jira status updates in OnyxKit Build

**Branch**: `feat/OK-26-simplify-jira-status-updates` | **Date**: 2026-12-29 | **Spec**: [spec.md](./spec.md)

## Summary

OnyxKit Build will use `In Progress` while work is active in each of the five existing phases and `In Review` when work pauses or is handed over for final approval. The build instructions will check the issue's current status before requesting a transition, confirm Jira's returned destination, and report unavailable or failed transitions as blockers without claiming the target was reached. Build completion will not move an issue to `Done`.

## Technical Context

**Language/Version**: Markdown workflow instructions; PowerShell 7 and Python 3.11 are available for repository validation and Companion metadata.

**Primary Dependencies**: Existing Jira connector operations and the installed OnyxKit Build workflow skill. No new dependency.

**Storage**: Jira issue status managed by the existing Jira workflow; no new persisted data.

**Testing**: PowerShell workflow-instruction regression checks, plus scenario checks through the documented Jira workflow entry points.

**Target Platform**: OnyxKit Build agent workflow and Jira Cloud.

**Project Type**: Agent workflow documentation and automation guidance.

**Performance Goals**: No feature-specific latency target. Avoid redundant Jira transitions.

**Constraints**: Preserve phase names/order, phase report and token report content/timing, Jira workflow configuration, and separate final approval. Confirm the status returned by Jira; do not infer success from a requested transition.

**Scale/Scope**: One workflow skill and focused regression coverage; no production API, schema, dependency, or data migration changes.

## Constitution Check

| Principle / obligation | Assessment |
|---|---|
| I. Proportionate Architecture and Explicit Boundaries | PASS — update the existing workflow owner; add no layer or dependency. |
| II. Clear Code and Focused Changes | PASS — preserve phase order and reporting while changing only Jira status coordination. |
| III. Behaviour-Focused Testing | PASS — verify active, pause, resume, handover, duplicate-skip, and failed-transition outcomes through workflow instructions and regression checks. |
| IV. Safe Failure and Data Integrity | PASS — confirm the returned status and surface failures as blockers; do not claim a transition succeeded when it did not. |
| V. Structured, Correlated and Safe Observability | PASS — retain the existing phase reports and include actual status and blocker details in the existing handover report on failure. |
| VI. Secure Configuration and Inputs | PASS — no new configuration or sensitive data; use the existing Jira operation. |
| VII. Accurate Documentation and Responsible AI Assistance | PASS — update the authoritative build skill and keep instructions aligned with the spec. |
| Development workflow and quality gates | PASS — include deterministic regression scenarios and report validation evidence and limits. |

## Project Structure

```text
.agents/skills/onyxkit-build/SKILL.md                 # changed: active, pause, resume, and closeout Jira status rules
tests/onyxkit-build/Test-OnyxKitBuild.ps1              # new: workflow status and failure-path regression checks
specs/017-simplify-jira-status/plan.md                 # this plan
specs/017-simplify-jira-status/research.md             # planning decisions
specs/017-simplify-jira-status/data-model.md           # phase/status concepts and transitions
specs/017-simplify-jira-status/quickstart.md           # validation scenarios
```

**Structure Decision**: Keep the policy in the installed OnyxKit Build skill that owns lifecycle orchestration, and locate focused workflow regression checks in the existing `tests` tree. The behavior changes no external API or file contract, so no `contracts/` artifact is needed.

## Call paths

```calls phase status move
  verify current status @ .agents/skills/onyxkit-build/SKILL.md:106
~   resolve destination and confirm Jira status @ .agents/skills/onyxkit-build/SKILL.md:107
```

The planned regression script reads the workflow skill and checks these rules; it does not add a runtime call path.

## States

```states Jira status across build work
In Progress: Active build work is starting or resuming. (start)
In Review: Work is paused or awaiting final approval.
Done: Approval has separately completed. (final)
In Progress -> In Review: pause or final approval handover
In Review -> In Progress: resume active work
In Review -> Done: separate approval outcome
grid:
In Progress | In Review | Done
.           | .         | .
.           | .         | .
```

note: Build completion only hands off to In Review; the build workflow never transitions an issue to Done.

## Design and verification decisions

- Status destinations are shared workflow states, not phase-specific Jira statuses. The phase name remains in workflow reports and determines what work is active.
- Check the current status before each requested move and skip a transition when it already equals the destination. After a required transition, use Jira's returned status as the evidence of success.
- On an unavailable destination or a failed transition, stop before dispatching work that requires the destination, report the actual status and blocker, and preserve resumable work.
- Validate the skill text with targeted regression cases for each of the five phases, both pause causes, resume, final handover, redundant transitions, and unavailable/failed transitions. A live Jira end-to-end check is environment-dependent and is not required to author the workflow change.

## Complexity Tracking

No constitution violations or complexity exceptions are proposed.
