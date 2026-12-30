---
name: onyxkit-specify
description: Capture a Jira issue specification on the verified issue branch.
---

# OnyxKit Specify

Accept an optional Jira issue key or URL. Otherwise resolve the issue from
the verified repository and branch association.

Run **Specify** through the [shared phase procedure](../onyxkit-build/references/phase-execution.md).
Follow the [Specify stage instructions](../onyxkit-build/references/stages.md#specify)
and delegate the installed `$speckit-specify` skill through that procedure.

Return the verified outcome, report receipt or publication blocker, and the
next action after this stage. The shared parent prepares the worker handover,
validates and finalizes the phase outcome, and owns lifecycle and report writes.
Leave continuation to the caller.
