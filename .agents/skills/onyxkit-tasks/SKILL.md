---
name: onyxkit-tasks
description: Generate and verify implementation tasks for the active issue.
---

# OnyxKit Tasks

Accept an optional Jira issue key or URL. Otherwise resolve the issue from
the verified repository and branch association.

Run **Tasks** through the [shared phase procedure](../onyxkit-build/references/phase-execution.md).
Follow the [Tasks stage instructions](../onyxkit-build/references/stages.md#tasks)
and delegate the installed `$speckit-tasks` skill through that procedure.

Return the verified outcome, report receipt or publication blocker, and the
next action after this stage. Leave continuation to the caller.
