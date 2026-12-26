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

Run the initialiser from the OnyxKit checkout, passing the root of the configured project.

```powershell
& ./build/Initialize-OnyxKit.ps1 -ProjectRoot C:/Projects/my-project
```

The initialiser copies the versioned base and installs the Onyx skill and Spec Kit template override. You can rerun setup when the installed assets are identical. If setup reports a conflicting file, review that file before retrying.

Open Codex at the configured project root. Enter `onyx.constitution` or explicitly select `$onyxkit-constitution`. You can supply project details or describe an amendment as a desired end state. The result is written to `.specify/memory/constitution.md`. Requested governance changes take effect when merged to `main`. If the workflow reports a missing prerequisite, restore the specified installed asset and rerun. If it reports a policy conflict, follow the approval route it identifies.

See the [validation guide](specs/001-onyx-constitution/quickstart.md) for fixture checks and verification status.
