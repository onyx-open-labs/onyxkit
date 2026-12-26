# OnyxKit Constitution Command Contract

## Initialise an existing Spec Kit project

Run the initialiser from the OnyxKit source checkout and pass an existing target project root.

```powershell
& ./build/Initialize-OnyxKit.ps1 -ProjectRoot <project-directory>
```

The target needs the supported Spec Kit Codex skills integration and PowerShell resolver. Setup installs these project-relative paths.

- `docs/constitution/constitution.md`
- `.specify/templates/overrides/constitution-template.md`
- `.agents/skills/onyxkit-constitution/SKILL.md`
- `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1`

Both base copies are derived from the same versioned source. Setup reports any existing constitution template contribution that the Onyx override would take precedence over. Setup completes successfully with zero exit status when the assets are installed or already identical. A missing prerequisite, conflicting managed file or unsafe destination fails with nonzero exit status and identifies the affected project-relative path. A failed setup preserves pre-existing files and cleans up the assets it created. Setup makes no changes to the live constitution.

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
