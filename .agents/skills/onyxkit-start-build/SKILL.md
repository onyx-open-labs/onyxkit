---
name: onyxkit-start-build
description: Establish or explicitly resume a verified issue branch, confirm Jira In Progress and publish the OnyxKit kickoff report.
---

# OnyxKit StartBuild

Accept a Jira issue key or Jira issue URL and an optional target repository. Accept explicit `--resume` only for a verified issue association. Default a new standalone lifecycle to `auto` without starting subsequent stages.

Follow the [shared phase procedure](../onyxkit-build/references/phase-execution.md) and its [StartBuild operations](../onyxkit-build/references/stages.md#startbuild). Return the verified issue, repository, issue branch, fetched base, observed Jira status and kickoff report ID or the first action still pending. Stop after StartBuild.
