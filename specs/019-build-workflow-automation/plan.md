# Implementation Plan: OnyxKit Build Workflow Automation

**Scale note**. This change spans approximately 24 files across lifecycle execution, Jira reporting, delivery, usage and distribution. Pay particular attention to recovery after a partial effect and evidence that binds final approval to the delivered revision.

## Summary

Keep Build as the parent coordinator and give every stage a standalone skill that uses the same phase instructions. Put deterministic arguments, policy, state and usage rules in a shared PowerShell module and retain authenticated host tools for phase delegation, Jira and delivery. Preserve the installed Spec Kit entry points and project hooks.

## Project Structure

```text
.agents/skills/
├── onyxkit-build/
│   ├── SKILL.md                          # changed: lifecycle coordinator
│   ├── references/phase-execution.md     # new: common phase procedure
│   ├── references/stages.md              # new: stage-specific operations
│   ├── references/jira-reporting.md      # new: verified Jira publication
│   ├── references/delivery.md            # new: scoped delivery and closure
│   ├── config/lifecycle.json             # new: distributable defaults
│   └── scripts/OnyxKitLifecycle.psm1     # new: policy, state and usage rules
├── onyxkit-{start-build,specify,clarify,plan,tasks,analyse,implement,converge,gitflow,end-build}/
│   └── SKILL.md                          # new: standalone entry points
└── onyxkit-usage-reporting/SKILL.md       # changed: lifecycle measurement
build/Start-OnyxKitBootstrapper.ps1       # changed: standalone payload roots
tests/onyxkit-build/Test-OnyxKitBuild.ps1 # changed: lifecycle regression coverage
tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1 # changed: payload fixture
README.md                                 # changed: usage and recovery
```

**Structure Decision**. Install shared assets under the existing Build skill and keep in-project data separate from distributed defaults.

## Call paths

```calls Standalone and orchestrated phase
~ Build() @ .agents/skills/onyxkit-build/SKILL.md:6
+   Stage() **new** @ .agents/skills/onyxkit-plan/SKILL.md
+     ExecutePhase() **new** @ .agents/skills/onyxkit-build/references/phase-execution.md
+       ApplyStage() **new** @ .agents/skills/onyxkit-build/references/stages.md
+       PublishReport() **new** @ .agents/skills/onyxkit-build/references/jira-reporting.md
```

## States

```states Build lifecycle
New: Issue and repository are selected. (start)
Active: A verified issue branch has eligible work.
Held: A required decision or failure blocks progression.
Review: A verified pull request awaits acceptance.
Integrated: The approved revision has been integrated.
Done: Jira closure and the final report were verified. (final)
New -> Active: establish issue branch
Active -> Held: record blocker or approval gate
Held -> Active: verify the resolution
Active -> Review: verify convergence and pull request
Review -> Active: request changes
Review -> Integrated: verify authorized merge
Integrated -> Done: confirm authorized closure and report
grid:
New | Active | Review | Integrated
.   | Held   | .      | Done
```

## Constitution Check

| Principle | Assessment |
|---|---|
| I. Proportionate architecture | PASS. Thin skills and one deterministic module preserve existing tool boundaries. |
| II. Clear code and focused changes | PASS. Keep positional arguments and existing installations supported. |
| III. Behaviour-focused testing | PASS. Exercise mode progression, state, Git safety, usage and simulated partial failures. |
| IV. Safe failure and data integrity | PASS. Lock state writes, bind evidence to inputs and reconcile external writes before retry. |
| V. Safe observability | PASS. Use public correlation markers and locally retained receipts. |
| VI. Secure configuration | PASS. Use authenticated connectors and project policy with no embedded credentials. |
| VII. Documentation and AI assistance | PASS. Document the installed workflow and limits of validation. |
