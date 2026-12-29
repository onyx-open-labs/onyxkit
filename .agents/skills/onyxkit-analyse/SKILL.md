---
name: onyxkit-analyse
description: Assess issue artefacts without modifying them and identify blockers.
---

# OnyxKit Analyse

Accept an optional Jira issue key or URL. Otherwise resolve the issue from
the verified repository and branch association.

Run **Analyse** through the [shared phase procedure](../onyxkit-build/references/phase-execution.md).
Follow the [Analyse stage instructions](../onyxkit-build/references/stages.md#analyse)
and delegate the installed `$speckit-analyze` skill through that procedure.

Return the verified outcome, report receipt or publication blocker, and the
next action after this stage. Leave continuation to the caller.
