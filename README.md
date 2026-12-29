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

## Build a Jira issue

In Codex at the initialized project root, invoke OnyxKit Build with a Jira issue key or URL. Keep the project's authorized Jira and Git hosting integrations connected. Build verifies the configured phase models and reasoning effort against the available runtime. Configure a verified Jira account ID or explicitly approve the verified assignee for phase mentions.

```text
$onyxkit-build OK-42
$onyxkit-build --issue OK-42 --mode semi
$onyxkit-build --issue OK-42,OK-43 --mode manual
$onyxkit-build --resume
```

- **Manual** shows each stage's evidence and waits for direction before the next stage.
- **Semi** advances between project gates, including the clarified specification and plan by default.
- **Auto** advances eligible work to a verified pull request and Jira In Review. This is the default for a new build.

Every mode respects mandatory decisions, failed checks, review and UAT. Merge and closure require separate authorization. In an auto backlog, the next independent issue may start after a verified handover. A dependent issue waits for its prerequisite merge.

Use `$onyxkit-start-build <key-or-url>` to establish an issue branch without starting other stages. Run `$onyxkit-specify`, `$onyxkit-clarify`, `$onyxkit-plan`, `$onyxkit-tasks`, `$onyxkit-analyse`, `$onyxkit-implement` and `$onyxkit-converge` independently from the verified branch. Use `$onyxkit-gitflow` for an authorized delivery action and `$onyxkit-end-build` to close an integrated issue after acceptance and explicit closure approval. Each stage verifies its prerequisites and reports its result to Jira.

### Policy and recovery

To override defaults, add `.onyxkit/lifecycle.json` in the initialized project. Use the [distributed defaults](.agents/skills/onyxkit-build/config/lifecycle.json) as the field reference for phase models, review gates, branches, status names, the mention recipient and correction limits. Keep credentials in the authorized integrations. Use the [usage reporting skill](.agents/skills/onyxkit-usage-reporting/SKILL.md) to supply verified pricing and dated FX records. Reports label incomplete token and AUD cost coverage separately.

Build keeps versioned private records under `onyxkit/lifecycle/` in the worktree's Git administrative directory. Resume from the verified issue branch to retain the saved mode and pending backlog. Supply `--issue` when the association is ambiguous or kickoff was interrupted before the issue branch was created. An explicit mode change preserves outstanding gates. After a reporting failure, resume verifies the existing comment or repairs publication using the saved attempt marker.

Keep active and recoverable records. To review records eligible for archival, import the [lifecycle module](.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1) and run `Get-OnyxLifecycleArchiveCandidate -RepositoryPath . -CompletedDays <days>` using the configured retention period. The helper lists only records with confirmed closure and final publication. Archive eligible records under local policy.

For work started with an older Build skill or on a different machine, use explicit resume and confirm the issue, branch, base and existing delivery evidence. Only independently verified outcomes are carried forward. Use the existing bootstrapper to install or update the lifecycle skills. It preserves and reports conflicts with locally edited files.
