# OK-15 Payload Validation

Run the focused tests from a Windows PowerShell 5.1 session at the repository root:

```powershell
& .\tests\onyxkit-bootstrapper\Test-OnyxKitBootstrapper.ps1
```

The test harness builds controlled source archives and disposable Git targets, then invokes the public `Start-OnyxKitBootstrapper.ps1 -Init` and `-Update` actions.

## Clean initialization

Include the curated `onyxkit-*` skill roots, `docs/standards/onyxkit/`, and `docs/constitution/constitution.md` in the source fixture alongside excluded Spec Kit, Companion, and unrelated files. Run `-Init` in a clean target. Verify the exact payload inventory and confirm `.onyxkit/installation.json` lists only eligible managed paths.

## Update with Spec Kit already installed

Prepare a target with a valid OnyxKit installation, standard Spec Kit and Companion assets, and older skill and standards paths. Add the excluded paths to the previous installation record and record their hashes. Run `-Update` with refreshed eligible files. Verify that the eligible payload refreshes, the excluded files keep their paths and hashes, and their baselines are retired.

## Incomplete source

Omit a required curated payload root or file from the source archive. Verify the operation reports failure before changing any target file or the installation record.
