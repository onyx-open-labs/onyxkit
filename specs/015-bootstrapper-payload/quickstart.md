# OK-15 Payload Validation

Run the focused tests from a Windows PowerShell 5.1 session at the repository root:

```powershell
& .\tests\onyxkit-bootstrapper\Test-OnyxKitBootstrapper.ps1
```

The test harness builds controlled source archives and disposable Git targets, then invokes the public `Start-OnyxKitBootstrapper.ps1 -Init` and `-Update` actions.

## Clean initialization

Include the curated Onyx and OnyxKit skill roots, `.specify/extensions/companion/`, `docs/standards/`, and `docs/constitution/constitution.md` in the source fixture. Also include excluded source sentinels under `.specify/scripts/`, `.specify/templates/`, `.specify/extensions.yml`, `.agents/skills/speckit-plan/`, `.codex/config.toml`, and an unrelated source directory. Run `-Init` in a clean target. Verify every added file is in the curated set, no excluded source sentinel appears, and the installation record names only eligible managed paths.

## Update with Spec Kit already installed

Prepare a target with a valid OnyxKit installation and representative standard Spec Kit assets in `.specify/scripts/`, `.specify/templates/`, `.specify/extensions.yml`, and `.agents/skills/speckit-plan/`. Record their paths and hashes, add unrelated project files, then run `-Update` using an archive with refreshed eligible files plus excluded sentinels. Verify eligible skills, standards, and Companion extension files refresh, all recorded Spec Kit hashes and paths remain unchanged, and unrelated project files remain unchanged.

## Incomplete source

Omit a required curated payload root or file from the source archive. Verify the operation reports failure before changing any target file or the installation record.
