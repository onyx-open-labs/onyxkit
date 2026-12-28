# OnyxKit PowerShell bootstrapper

Run the installer with Windows PowerShell 5.1 and Git for Windows. Keep a copy of
[Start-OnyxKitBootstrapper.ps1](../../build/Start-OnyxKitBootstrapper.ps1) outside
your project, then change to any directory within the existing Git working tree.
The installer uses the Git root as its destination. It needs write access to
managed destinations and a writable `TEMP` directory outside the working tree.

The installer connects to `api.github.com` over HTTPS. The OnyxKit source
repository currently requires authentication. Provide a GitHub token with read
access to the repository contents through the `GH_TOKEN` environment variable
before starting the script. Keep the token out of command lines and logs.

```powershell
Set-Location C:\Projects\my-project
$bootstrapper = 'C:\Tools\Start-OnyxKitBootstrapper.ps1'

# Choose Initialise, Update or Cancel.
& $bootstrapper

# For unattended runs, use exactly one action switch.
powershell.exe -NoProfile -NonInteractive -File $bootstrapper -Init
powershell.exe -NoProfile -NonInteractive -File $bootstrapper -Update

# Enable either log independently.
& $bootstrapper -Update -EnableLogging -EnableTextLogging
```

The script appends to `Start-OnyxKitBootstrapper.log` (newline-delimited JSON)
and `Start-OnyxKitBootstrapper.txt.log` (human-readable text) beside the script.
When the script is in the target working tree, it uses the
`OnyxKit-Bootstrapper-logs` directory under `TEMP`. Failed logging emits a warning
and the action continues.

## Installed files and updates

The installer resolves `main`, downloads its commit-pinned archive, and validates
the complete payload before writing. It resolves `develop` only when `main` cannot
be resolved. Success reports the branch, commit SHA, and number of preserved
conflicts. Failures return exit code 1 when invoked with `powershell.exe -File`.

| Source path in onyx-open-labs/onyxkit | Path in the target |
| --- | --- |
| `.agents/skills/` | `.agents/skills/` |
| `.specify/` | `.specify/` |
| `specs/001-onyx-constitution/` | `specs/001-onyx-constitution/` |
| `docs/standards/` | `docs/standards/` |
| `docs/constitution/constitution.md` | `docs/constitution/constitution.md` |
| `.codex/config.toml` | `.codex/config.toml` |

The installer maintains `.onyxkit/installation.json` with the source revision and
SHA-256 baselines for managed files. Update requires a valid record. Initialisation
reports existing unmanaged destinations as conflicts. Update reports local edits
and deletions as conflicts, refreshes eligible files, and preserves retired files
and their baselines. Review the printed conflict paths before reconciling changes.
An identical repeat skips payload and state writes. If the record is invalid,
restore it from a backup. If you must initialise again, back up and move the
invalid record first, then review existing destination conflicts.

If a write fails, the script attempts to roll back its writes. When recovery
requires manual action, it identifies the affected paths and backups. Review
those paths and recover them before retrying.

## Verification

Run the standalone fixture suite from the OnyxKit repository root.

```powershell
powershell.exe -NoProfile -File .\tests\onyxkit-bootstrapper\Test-OnyxKitBootstrapper.ps1
```

The suite uses isolated Git repositories and deterministic ZIP archives. It
substitutes the interactive input, HTTP request and atomic file publication
boundaries in a temporary copy of the script. This exercises the public CLI,
archive validation, change planning, real filesystem operations and rollback.
A separate test invokes the unmodified script with redirected input. The test
suite leaves the bootstrapper and repository checkout untouched.

All 18 focused scenarios passed on Windows PowerShell 5.1.26100.10248.
The suite covered interactive and redirected actions, conflicts, repeat runs,
source and archive failures, write failures, recovery, logging, and a non-ASCII
Git repository path under console code page 437. The existing PowerShell 7
constitution fixture suite also passed.

An authenticated smoke test ran the unmodified script in a disposable Git
repository on Windows PowerShell 5.1. The source repository's `main` revision
`e785ea3ea1fcc862e9fd3723567dca54ebdc5017` contained none of the six required
payload mappings. The script reported the missing paths, returned exit code 1,
and left the target and its Git metadata unchanged. The payload must be published
to `main` before live installation from that branch can succeed. The `develop`
revision `329aaa0a0184a44e66bb5e86f94d5fcb97f5fc20` contains 148 files under the
mapped paths.
