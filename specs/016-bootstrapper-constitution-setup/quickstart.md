# Verify bootstrapper constitution setup

Use a disposable Windows project with Git, PowerShell 7 or later, and the pinned Specify CLI and Codex integration from the [README](../../README.md).

1. Run standard `specify init` as documented, then initialize Git if needed. Record the paths and SHA-256 digests of the generated Spec Kit files, including `.specify/memory/constitution.md`. Check that the project starts without the OnyxKit constitution assets.
2. Run `Start-OnyxKitBootstrapper.ps1 -Init` once from the target project. For pre-release testing, use an archive of the candidate OnyxKit files at the bootstrapper's source retrieval boundary.
3. Check that all four OnyxKit assets exist in the project and are tracked in `.onyxkit/installation.json`.

   - `.agents/skills/onyxkit-constitution/SKILL.md`
   - `.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1`
   - `docs/constitution/constitution.md`
   - `.specify/templates/overrides/constitution-template.md`

4. Compare the recorded paths and digests with their post-bootstrap values. The standard Spec Kit files and live constitution must match the initial snapshot.
5. Open Codex at the target project root. Manually enter `onyx.constitution` or explicitly select `$onyxkit-constitution` and request a constitution for the disposable project. Verify that the installed workflow resolves the Onyx template override and publishes the project's live constitution. Confirm that the live constitution changes at this step.

Run the [focused PowerShell suite](../../tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1) for missing archive entries, absent live constitutions, and the related bootstrapper regression scenarios.
