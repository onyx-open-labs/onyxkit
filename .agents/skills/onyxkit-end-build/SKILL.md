---
name: onyxkit-end-build
description: Verify acceptance and delivery evidence, obtain explicit authorization and close an OnyxKit Jira lifecycle with a consolidated report.
---

# OnyxKit EndBuild

Accept an optional Jira issue key or URL. Resolve an omitted key from the verified lifecycle and current worktree. Read the [shared phase execution procedure](../onyxkit-build/references/phase-execution.md) with phase `EndBuild`, then use the [EndBuild procedure](../onyxkit-build/references/delivery.md#endbuild).

A stage worker gathers the current evidence. The parent verifies explicit closure authorization, confirms the Jira transition and publishes the consolidated report. Repair a pending report independently when the lifecycle's Done transition is already confirmed.
