# OnyxKit Constitution Command Contract

## Initialise an existing Spec Kit project

Follow the [README setup instructions](../../../README.md#onyx-constitution) to initialize Spec Kit with the Codex integration and PowerShell scripts. Run the bootstrapper from the target Git project root.

```powershell
& C:/Projects/onyxkit/build/Start-OnyxKitBootstrapper.ps1 -Init
```

The target needs the supported Spec Kit Codex skills integration and PowerShell resolver. Setup installs these project-relative paths.

- `docs/constitution/constitution.md`
- `.specify/templates/overrides/constitution-template.md`
- `.agents/skills/onyxkit-constitution/SKILL.md`
- `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1`

Both base copies come from the same versioned source. The bootstrapper reports and preserves conflicting project files while installing nonconflicting assets. Review any reported constitution asset conflict before invoking the workflow. Repeating setup with identical assets leaves them intact. If the installation transaction fails, the bootstrapper rolls back its changes. Setup preserves the live constitution.

## Author a constitution in Codex

Open a Codex session at the target repository root. Enter `onyx.constitution` as a natural-language command or select the installed skill explicitly with `$onyxkit-constitution`. Optionally supply project details or an amendment described as a desired end state. The skill uses the installed `$speckit-constitution` entry point in the active session for eligible creation and amendment, carrying over the request and the target repository context.

| Outcome | User-visible result | Constitution effect |
| --- | --- | --- |
| Created | Output path, project and base versions, outstanding confirmation items | A complete authored document is published to `.specify/memory/constitution.md`. |
| Amended | Output path, version and date change, bump rationale and any remaining confirmation items | A complete update is published after validating retained records and approval evidence. |
| Unchanged | Output path and current version | Prior bytes, version and amendment date are preserved. |
| Missing prerequisite | Missing workflow, resolver or unresolved Onyx template identified with a recovery action | Prior state is preserved, including absence. |
| Policy conflict | Affected rule and applicable technical lead or policy-owner approval route identified | The full proposal is held. |
| Ambiguous amendment | The desired end state is requested when needed to determine an eligible amendment | Prior state is preserved while the question is open. |
| Intervening edit or failed publication | Stage and affected path reported with an explanation of the file state | The invocation does not overwrite an intervening edit or publish partial content. |

An installed core fallback alone does not satisfy the Onyx prerequisite. The resolver’s `TEMPLATE_CONTENT` must match the local versioned Onyx base. Requests for unrelated implementation are deferred under the installed Spec Kit workflow’s scope guard. Changes to governance take effect when merged to `main`.
