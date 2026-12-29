# Quickstart: Validate Jira status updates

Use a test Jira issue whose workflow permits the configured `In Progress` and `In Review` destinations. These scenarios verify visible status outcomes and do not require changing Jira workflow configuration. The repository regression script is planned at `tests/onyxkit-build/Test-OnyxKitBuild.ps1`.

## Prerequisites

- OnyxKit Build commands and Jira transition tools are available to the workflow agent.
- The test issue can reach both shared destinations from the statuses used by the scenarios.
- For repository regression checks, run PowerShell 7 from the repository root.

## Scenarios

1. **Active work**: Start or resume each of Specify, Plan, Tasks, Implement, and Converge. Confirm the issue reaches `In Progress` before the phase command runs. Repeat while already `In Progress`; confirm no status transition is requested.
2. **Review pause**: Pause at a review gate and then pause for a blocker. Confirm each pause leaves the issue `In Review`. Repeat while already `In Review`; confirm no status transition is requested.
3. **Resume**: Resume active work from `In Review`. Confirm the issue reaches `In Progress` before work resumes.
4. **Final handover**: Complete build work and confirm the issue reaches `In Review`. Confirm build completion does not send it to `Done`. Repeat while already `In Review`; confirm no transition is requested.
5. **Unavailable or failed destination**: Make a required destination unavailable or simulate a failed Jira transition. Confirm the workflow reports the actual Jira status and blocker, does not dispatch dependent phase work, and does not claim the requested status was reached.

## Expected evidence

- The phase names and order remain Specify, Plan, Tasks, Implement, and Converge.
- Status transitions are skipped whenever current and target statuses match.
- Jira's returned destination matches the requested status before success is reported.
- Failure reporting preserves the actual status and leaves the workflow resumable.
