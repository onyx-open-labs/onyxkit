# Bootstrapper CLI Contract

The existing public entry point is `build/Start-OnyxKitBootstrapper.ps1`. The feature retains its action switches:

| Identifier | Behavior |
|---|---|
| `-Init` | Apply the curated Onyx and OnyxKit payload to a clean target Git repository. |
| `-Update` | Refresh eligible managed payload files in a repository with an existing OnyxKit installation record. |

Each action may read only these source paths, with source-relative destination paths:

- `.agents/skills/onyx-conventional-commits/`
- `.agents/skills/onyx-docs-maintenance/`
- `.agents/skills/onyx-semantic-versioning/`
- `.agents/skills/onyx-standards/`
- `.agents/skills/onyxkit-build/`
- `.agents/skills/onyxkit-constitution/`
- `.agents/skills/onyxkit-usage-reporting/`
- `.agents/skills/speckit-companion-*/`
- `.specify/extensions/companion/`
- `docs/standards/`
- `docs/constitution/constitution.md`

Standard Spec Kit base skills, scripts, templates, and configuration are outside this contract. Within `.specify/`, only `.specify/extensions/companion/` is eligible. Existing files outside the eligible set are preserved. A failed or incomplete eligible payload must not produce a success result.

Before any target writes, the bootstrapper checks for `SKILL.md` in each named skill directory and each Companion skill directory represented in the archive. It requires at least one Companion skill, the Companion `extension.yml`, the standards `README.md`, and the Onyx constitution.
