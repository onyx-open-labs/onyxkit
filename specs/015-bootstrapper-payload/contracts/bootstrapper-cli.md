# Bootstrapper CLI Contract

The existing public entry point is `build/Start-OnyxKitBootstrapper.ps1`. The feature retains its action switches:

| Identifier | Behavior |
|---|---|
| `-Init` | Apply the curated OnyxKit payload to a clean target Git repository. |
| `-Update` | Refresh eligible managed payload files in a repository with an existing OnyxKit installation record. |

Each action may read only these source paths, with source-relative destination paths:

- `.agents/skills/onyxkit-conventional-commits/`
- `.agents/skills/onyxkit-docs-maintenance/`
- `.agents/skills/onyxkit-semantic-versioning/`
- `.agents/skills/onyxkit-standards/`
- `.agents/skills/onyxkit-build/`
- `.agents/skills/onyxkit-constitution/`
- `.agents/skills/onyxkit-usage-reporting/`
- `docs/standards/onyxkit/`
- `docs/constitution/constitution.md`

The bootstrapper generates `.onyxkit/installation.json` in the target. Standard Spec Kit and Companion files are excluded. Existing files outside the eligible set are preserved, including legacy skill and standards paths.

Before any target writes, the bootstrapper checks for `SKILL.md` in each named skill directory, the standards index, and the Onyx constitution.
