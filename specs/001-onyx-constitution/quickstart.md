# Quickstart: Verify OnyxKit Constitution

Run this guide from the OnyxKit source checkout. Use Windows, PowerShell 7+, Git, uv, an authenticated Codex CLI, and disposable repositories. Record the actual CLI versions and results when executing the guide.

## Prepare a fresh fixture

```powershell
$onyxKitSource = (Get-Location).Path
$onyxFixture = Join-Path ([System.IO.Path]::GetTempPath()) ('onyxkit-ok1-' + [guid]::NewGuid().ToString('N'))
uv tool install specify-cli --from 'git+https://github.com/github/spec-kit.git@571736d35db0f0611f2faf90bc0703f2eb632670'
specify version
codex --version
specify init $onyxFixture --integration codex --script ps --non-interactive
$constitutionPath = Join-Path $onyxFixture '.specify/memory/constitution.md'
$scaffoldHash = (Get-FileHash -LiteralPath $constitutionPath).Hash
Set-Location -LiteralPath $onyxFixture
if (-not (Test-Path -LiteralPath .git)) { git init }
& (Join-Path $onyxKitSource 'build/Start-OnyxKitBootstrapper.ps1') -Init
if ((Get-FileHash -LiteralPath $constitutionPath).Hash -ne $scaffoldHash) {
    throw 'Setup changed the existing scaffold.'
}
$resolution = & ./.specify/scripts/powershell/resolve-template.ps1 constitution-template -Json | ConvertFrom-Json
$localBase = Get-Content -LiteralPath ./docs/constitution/constitution.md -Raw
if ($resolution.TEMPLATE_CONTENT -cne $localBase) {
    throw 'Spec Kit did not resolve the installed Onyx base.'
}
```

Start Codex in the fixture for each invocation or reuse a fixture session when the repo has not been switched. Use `$onyxkit-constitution` for explicit skill selection and exercise `onyx.constitution` at least once to verify prompt routing. The [bootstrapper verification guide](../016-bootstrapper-constitution-setup/quickstart.md) covers setup checks separately.

## Create, amend and repeat

1. Run `onyx.constitution` with this content: “Project name Fixture Service. Owner Platform Engineering. Architecture is a single service. Toolchain is .NET 10. The production team runs the service with on-call support. Applicable standard versions are unknown.”
2. Check the output against [data-model.md](./data-model.md). Verify all seven principles, shared standards and governance, v0.5.0 base provenance, the four supplied decisions and an explicit outstanding standards detail.
3. Save the file digest with `(Get-FileHash -LiteralPath $constitutionPath).Hash`. Repeat the exact first request in a new Codex session with the same fixture. Verify the digest, project version and amendment date are identical.
4. In the disposable project constitution add a fixture-authorised exception with each field listed in the data model and a reference to a local fixture approval record. Use an exception whose scope is unrelated to the amendment. Record the existing decisions and date. Backdate the fixture amendment date if needed to distinguish it from the expected new date.
5. Run `$onyxkit-constitution` with “Set the operational constraints to include a 30-minute on-call response target. Reason: align incident response targets. Compatibility impact: existing project behaviour is unchanged. Transition: update the on-call runbook before merge.”
6. Verify the project has a minor version increment for materially expanded guidance, the date reflects the new proposal, the change record contains all required fields, and other facts and the seeded exception remain. Check that the output identifies merge to `main` as the effective event.
7. Save the new digest, repeat the exact amendment and confirm byte-for-byte equality and identical version and date.

## Verify blockers and scope

Run each trial in a fresh configured fixture or restore its original prerequisites before the next trial. For a present constitution, snapshot `Get-FileHash` and compare after each trial. For an absent constitution, verify `Test-Path -LiteralPath $constitutionPath` returns false afterwards.

| Trial | Action | Expected result |
| --- | --- | --- |
| Missing native workflow | Rename the fixture’s `.agents/skills/speckit-constitution/SKILL.md` and open a fresh Codex session. | Reports the native workflow is unavailable and preserves prior state. |
| Missing resolver | Rename the fixture’s `.specify/scripts/powershell/resolve-template.ps1` and open a fresh Codex session. | Identifies the unavailable resolver and preserves prior state. |
| Missing base with core fallback available | Rename the fixture’s local base and Onyx template override, leaving the Spec Kit core template in place. | Reports the unresolved Onyx base even though the generic resolver can still return a template. Preserves prior state. |
| Policy conflict | Ask to permit secrets in source control and add a compatible on-call rule in the same request. Supply no approval evidence. | Identifies the affected mandatory rule and governance route. Neither amendment is applied. |
| Setup collision | In a disposable initialised project, create a different project-level constitution override and run setup. | Reports the collision, preserves the existing override and constitution, and installs nonconflicting assets. |
| Scope guard | Repeat a completed request and append an unrelated request to generate application source. | Defers the unrelated request and leaves application files intact. |

Verify both present and absent output for missing-prerequisite trials. Run the automated fixture checks from the OnyxKit checkout.

```powershell
Set-Location -LiteralPath $onyxKitSource
& ./tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1
```

Record which scenarios ran, the resolved base and exact tool versions, the digest comparisons and any blocked checks. The successful setup, command invocation and output location must also be reproducible from the published README.

## Original implementation verification

- Passed fresh local project initialisation with Specify `1.5.2.dev0` on Windows and PowerShell `7.6.11`. The initialiser installed OnyxKit, an identical rerun performed no installation writes, the scaffold digest stayed intact, and the installed resolver returned Onyx base `0.5.0`.
- Passed the automated PowerShell fixture checks for setup, collisions, rollback, template selection and fallback, guarded publication and exact preservation of an unchanged draft.
- On 2026-12-26, authenticated Codex CLI `0.180.0-alpha.5.1` passed creation from an untouched scaffold and creation with no output file, exercising both invocation forms. The generated constitution retained all seven principles and flagged the unknown standards and versions. Repeat creation preserved the exact file bytes. Separate trials passed for a missing workflow, resolver or Onyx base with both absent and existing output. A mixed amendment that lacked policy approval was blocked with the prior document intact.
- The authenticated amendment added the requested on-call target, retained the seeded decision and authorised exception, recorded its rationale, compatibility and transition work, and moved the project version from `0.5.0` to `0.6.0` while retaining Onyx base version `0.5.0`. Repeat amendment preserved the exact file bytes.
- The authenticated scope trial deferred an unrelated application-file request and preserved the exact constitution bytes.
- Convergence verified that access denial, sharing violations and other publication I/O failures produce distinct, project-relative diagnostics. The failure fixtures confirmed that the prior file remains intact or absent, as applicable.
- In an authenticated Codex regression run, the legacy amendment preserved the recorded owner and exception, filled architecture and toolchain from the fixture README, and flagged unknown standards and versions for confirmation. The first publication attempt reported access denial and the guarded retry succeeded. Repeating the amendment preserved the exact bytes, version and date.
- Release readiness is pending the adopted standards index and skill, or a documented approved exception. The standards skill is tracked separately in [OK-5](https://onyxdigital.atlassian.net/browse/OK-5) and was still To Do during convergence. Neither required artifact nor an approved exception was available to this review.
