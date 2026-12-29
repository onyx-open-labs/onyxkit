# Bootstrapper constitution setup validation

Verified on 2026-12-29 in Windows with PowerShell 7.6.11, Windows PowerShell 5.1.26100.10248, Specify 1.5.2.dev0, and Codex CLI 0.180.0.

| Criterion | Result | Evidence |
|---|---|---|
| SC-001 | Pass | Standard `specify init` installed the Codex integration and PowerShell scripts. One successful `-Init` installed the four [required assets](quickstart.md). Each installed file matched its candidate source and installation manifest digest. |
| SC-002 | Pass | Before and after `-Init`, all 30 original files under `.specify` and `.agents` matched by SHA-256, including the live constitution. A separate project verified that a single `-Init` preserved all 47 original files and added only the manifest and its managed files. The automated suite also verified absent and existing live constitution states. |
| SC-003 | Pass | The disposable project followed standard `specify init`, `git init` for a new Git repository, one successful bootstrapper initialization, and explicit constitution skill selection. The flow completed without the separate initializer. |
| SC-004 | Pass | In the bootstrapped project, an explicit `$onyxkit-constitution` request in Codex loaded both installed skills and resolved the Onyx override exactly to the shared base. The installed publisher wrote `.specify/memory/constitution.md` as project constitution version `0.5.0`, and the published file digest matched the validated draft. |

The pre-release setup checks supplied a local archive of the candidate files at the bootstrapper's source retrieval boundary. The candidate `-Init` action used its regular archive validation, installation manifest and file transaction. The first fresh-project attempt exposed the missing archive override. The former initializer generated it from the shared base, so the candidate added a byte-identical override at the managed path. The focused suite checks the source files' digest equality.

- `powershell.exe -NoProfile -File tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1` reproduced the missing override before the fix and passed all 19 scenarios after it, including each missing required entry, collisions, rollback, idempotence and live constitution preservation.
- `pwsh -NoProfile -File tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` passed the deterministic constitution fixtures.
- The PowerShell parser accepted both changed scripts, and the repository paths referenced by the setup documentation were present. These scripts run directly in PowerShell and require no separate compilation step.
