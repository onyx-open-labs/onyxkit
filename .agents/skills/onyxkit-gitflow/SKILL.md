---
name: onyxkit-gitflow
description: Recommend and execute an authorized Git delivery action for the active OnyxKit Jira lifecycle. Use to prepare a scoped commit, push, pull request, approved merge or verified cleanup.
---

# OnyxKit Gitflow

Accept an optional Jira issue key or URL. Resolve an omitted key from the verified lifecycle and current worktree. Read the [shared phase execution procedure](../onyxkit-build/references/phase-execution.md) with phase `Gitflow`, then use the [Gitflow procedure](../onyxkit-build/references/delivery.md#gitflow).

For a standalone invocation, present only state-appropriate actions and obtain explicit selection before performing one. For a verified Build handover, use its recorded mode and policy to determine the scope of routine delivery authorization. A fresh stage worker returns the observed state and eligible actions to the parent. Report the action performed or waiting decision through the shared Jira procedure.
