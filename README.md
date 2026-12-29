# onyxkit
An open-source engineering toolkit that extends Spec Kit's Spec-Driven Development workflow with reusable AI skills, prompts, engineering standards and automation workflows to enable consistent, reliable and maintainable software development.

## Onyx constitution

Use the Onyx constitution workflow to create or amend a project constitution from the shared [Onyx Base Constitution](docs/constitution/constitution.md).

The current target environment is Windows, PowerShell 7 or later, and Spec Kit `1.5.2.dev0` at commit `571736d35db0f0611f2faf90bc0703f2eb632670` with the Codex integration and PowerShell scripts. Install the pinned Specify CLI with uv if needed.

```powershell
uv tool install specify-cli --from 'git+https://github.com/github/spec-kit.git@571736d35db0f0611f2faf90bc0703f2eb632670'
specify version
specify init C:/Projects/my-project --integration codex --script ps --non-interactive
```

From the initialized project, run the bootstrapper once. If the project is new to Git, initialize Git first. Replace `C:/Projects/onyxkit` with the path to your OnyxKit checkout.

```powershell
Set-Location C:/Projects/my-project
git init # For a new Git repository only
& C:/Projects/onyxkit/build/Start-OnyxKitBootstrapper.ps1 -Init
```

The bootstrapper installs the OnyxKit constitution skill, its publishing script, the shared base, and the Spec Kit template override. Bootstrap preserves the project's live constitution. If setup reports a conflicting file, review that file before retrying.

To create or amend the live constitution, open Codex at the project root and enter `onyx.constitution` or explicitly select `$onyxkit-constitution`. You can supply project details or describe an amendment as a desired end state. The workflow writes the result to `.specify/memory/constitution.md`. Requested governance changes take effect when merged to `main`. If the workflow reports a missing prerequisite, restore the specified installed asset and rerun. If it reports a policy conflict, follow the approval route it identifies.

See the [setup verification guide](specs/016-bootstrapper-constitution-setup/quickstart.md) for the fresh-project checks.
