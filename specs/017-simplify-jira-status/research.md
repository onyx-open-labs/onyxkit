# Research: Simplify Jira status updates in OnyxKit Build

## Decision: Keep the existing five phase names and use two shared workflow states

**Rationale**: The specification requires the phase labels to remain descriptive while board status communicates whether work is active or waiting. `In Progress` covers active work in Specify, Plan, Tasks, Implement, and Converge. `In Review` covers a review pause, blocker pause, and final approval handover. The separate approval outcome remains responsible for `Done`.

**Alternatives considered**: Retaining a distinct Jira status for every phase conflicts with the requested shared board states. Moving build completion directly to `Done` would conflate implementation completion with approval and is explicitly out of scope.

## Decision: Resolve Jira moves by destination status and verify the returned status

**Rationale**: The existing build workflow requires reaching named Jira destinations and Jira transition results report the status actually reached. Checking the current status first makes retries idempotent; comparing the returned status makes success explicit. If the target cannot be reached, the workflow must pause and report the actual status as a blocker.

**Alternatives considered**: Treating a successful transition call as proof of the requested destination could conceal an unexpected workflow result. Issuing transitions on every phase start or pause creates redundant Jira history and violates the acceptance criteria.

## Decision: Test the workflow instructions and representative scenarios

**Rationale**: The behavior owner is a Markdown agent skill, not an executable application module. A focused PowerShell regression test can guard the status rules and failure reporting text, while the quickstart enumerates the user-visible scenarios to check through the workflow's Jira entry points.

**Alternatives considered**: A live Jira test would depend on tenant configuration and mutating an issue, so it is not a deterministic repository test. No new runtime library is justified for this workflow-only change.
