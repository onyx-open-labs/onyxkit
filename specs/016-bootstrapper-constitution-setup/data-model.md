# Data Model: Bootstrapper Constitution Setup

This feature installs a finite set of workflow files into an initialized project. It adds no new runtime entity or persistent schema.

## OnyxKit constitution workflow asset set

| Asset | Source and destination path | Required state |
|---|---|---|
| Constitution skill | `.agents/skills/onyxkit-constitution/` | Skill entry point and supporting content are installed. |
| Constitution publisher | `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1` | Publisher used by the skill is installed beside it. |
| Shared base constitution | `docs/constitution/constitution.md` | Versioned source document is available to the installed skill. |
| Spec Kit template override | `.specify/templates/overrides/constitution-template.md` | Onyx-specific template is available after standard Spec Kit initialization. |

The bootstrapper manifest at `.onyxkit/installation.json` continues to track the managed file baselines using the existing format. The allowlist and required-entry validation must recognize all four assets. Standard Spec Kit core files remain outside this set.

## Project live constitution invariant

The consuming project's `.specify/memory/constitution.md` is maintained by the project maintainer. Bootstrap must preserve its prior state exactly, including when it is absent. Installing the workflow assets does not create a constitution, amend it, or invoke the workflow. A maintainer may later invoke `onyx.constitution` or explicitly select `$onyxkit-constitution` to request that workflow.
