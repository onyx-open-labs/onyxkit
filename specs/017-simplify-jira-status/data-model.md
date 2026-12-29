# Data model: Build phase and Jira status

This change adds no persisted entity or Jira field. It changes how the existing build workflow maps its phase activity to a Jira issue status.

## Build phase

| Value | Activity represented | Jira status while active |
|---|---|---|
| Specify | Requirements and acceptance criteria | In Progress |
| Plan | Implementation approach and validation | In Progress |
| Tasks | Ordered implementation work | In Progress |
| Implement | Task execution and applicable checks | In Progress |
| Converge | Requirements alignment and affected checks | In Progress |

These phase names and their existing order remain unchanged.

## Jira issue status

| Status | Meaning for OnyxKit Build | Workflow action |
|---|---|---|
| In Progress | Active work is starting or resuming in a build phase. | Set on active start/resume; skip when already current. |
| In Review | Work is paused at a review gate, paused by a blocker, or handed over for final approval. | Set on pause/handover; skip when already current. |
| Done | A separate approval outcome is complete. | The build workflow does not set this status. |

For any requested status change, the workflow checks the current status first and verifies Jira's returned status after the transition. An unavailable destination or failed transition is a blocker; the reported status remains the actual Jira status.
