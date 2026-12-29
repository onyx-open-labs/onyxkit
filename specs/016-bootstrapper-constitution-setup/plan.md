# Implementation Plan: Bootstrapper Constitution Setup

**Branch**: `feat/OK-16-bootstrapper-constitution-setup` | **Date**: 2026-12-29 | **Spec**: [spec.md](./spec.md)

## Summary

Extend the bootstrapper's existing curated payload so one `Start-OnyxKitBootstrapper.ps1 -Init` installs all four assets required by the OnyxKit constitution workflow. Keep standard Spec Kit initialization responsible for its own core files, and leave `.specify/memory/constitution.md` untouched during bootstrap. Update the README to show standard Spec Kit initialization, one bootstrapper invocation and the optional manual constitution command, then verify the flow in an isolated freshly initialized project.

## Technical Context

**Language/Version**: Windows PowerShell 5.1-compatible script.
**Primary Dependencies**: Existing PowerShell and .NET APIs, Git and the bootstrapper's existing HTTPS archive retrieval; no new dependency.
**Storage**: Files in the target repository and the existing `.onyxkit/installation.json` manifest; staging remains in the existing temporary workspace.
**Testing**: Existing standalone PowerShell test at `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`; fresh-project verification uses the pinned Spec Kit CLI and Codex integration documented in the README.
**Target Platform**: Windows, PowerShell 5.1-compatible bootstrapper and a local Git working tree.
**Project Type**: Repository utility script and documentation.
**Performance Goals**: No numeric target is specified; preserve the existing one-revision-per-operation source flow.
**Constraints**: Keep `-Init` as the single OnyxKit setup action; install the constitution skill, its `scripts/Publish-Constitution.ps1`, `docs/constitution/constitution.md`, and `.specify/templates/overrides/constitution-template.md`; preserve standard Spec Kit assets, user content and the live constitution; do not invoke the constitution workflow.
**Scale/Scope**: Bootstrapper payload declarations and required-entry validation, focused bootstrapper tests, README setup sequence, and this feature's design artifacts.

## Constitution Check

| Principle | Assessment | Plan evidence |
|---|---|---|
| I. Proportionate architecture and explicit boundaries | PASS | Extend the existing curated payload and transaction flow; do not create a second initializer or provision Spec Kit core files. |
| II. Clear code and focused changes | PASS | Keep the current CLI and payload mechanism; limit changes to the four required assets, their tests and setup documentation. |
| III. Behaviour-focused testing | PASS | Verify exact installed asset paths, unchanged live constitution and manual workflow availability through the documented flow in a fresh project. |
| IV. Safe failure and data integrity | PASS | Keep source validation, conflict preflight, rollback and success reporting; assert bootstrap never writes the live constitution. |
| V. Structured, correlated and safe observability | PASS | Preserve current bootstrapper logging and diagnostics; no new operational telemetry is required. |
| VI. Secure configuration and inputs | PASS | Keep the existing archive and destination path validation and transaction boundary; no new configuration or secret handling is introduced. |
| VII. Accurate documentation and responsible AI assistance | PASS | Document the tested command order and the skill-supported optional manual invocation. |

## Project Structure

```text
build/Start-OnyxKitBootstrapper.ps1                         # changed: curated payload and required-entry inventory
tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1     # changed: constitution asset and preservation scenarios
README.md                                                   # changed: standard Spec Kit then one bootstrapper setup flow
specs/016-bootstrapper-constitution-setup/
├── plan.md                                                 # new: implementation plan
├── research.md                                             # new: design decisions
└── data-model.md                                           # new: installed asset and live-constitution invariants
```

**Structure Decision**: Keep the existing bootstrapper and standalone PowerShell suite as the implementation and verification entry points. Add no new runtime component or dependency; keep design artifacts beside the feature specification.

## Call paths

```calls Bootstrapper initialization
  Invoke-OnyxKitAction() @ build/Start-OnyxKitBootstrapper.ps1:652
~   Get-StagedPayload() @ build/Start-OnyxKitBootstrapper.ps1:390
~     Test-ManagedPath() @ build/Start-OnyxKitBootstrapper.ps1:376
```
note: The curated payload and required entry-point inventory must include the publisher and override while excluding Spec Kit core files and the live constitution.

## Screens

```screen setup README setup sequence
title: Onyx constitution (changed) (1)
text: Install the pinned Spec Kit CLI and initialize the target with the Codex integration.
text: Run Start-OnyxKitBootstrapper.ps1 -Init once from the initialized target.
text: Optionally invoke onyx.constitution or select $onyxkit-constitution in Codex.
```
1: The optional manual workflow must be clearly separated from bootstrap so setup does not imply an automatic governance change.

## Design

The existing bootstrapper already filters a curated source archive into managed destination paths and validates required payload entry points before writes. Add the missing publisher script and Spec Kit constitution template override to that same allowlist and required inventory, alongside the already included constitution skill and shared base. Preserve existing source staging, conflict reporting, manifest baselines, transactional writes and rollback. Keep all other `.specify` core assets outside the payload so standard Spec Kit initialization remains their owner.

Treat `.specify/memory/constitution.md` as user-owned target state and exclude it from the payload. Bootstrap installs workflow capability only: it does not call a constitution command or create/amend the live document. Document `onyx.constitution` and explicit `$onyxkit-constitution` selection as optional manual invocations supported by the installed skill.

Verification must cover a fresh standard Spec Kit target with an absent or sentinel live constitution, all four exact OnyxKit assets installed after one `-Init`, standard Spec Kit files preserved, and the live constitution byte-for-byte unchanged. Then confirm the installed skill advertises the documented manual command. Extend existing isolated fixture scenarios to include all required paths and failure when any required path is missing; keep existing conflict, unrelated-content and rollback coverage. Run the existing Windows PowerShell suite where its host is available and record the fresh-project environment and observed results.

## Standards and exceptions

Apply the adopted repository and architecture, testing, configuration/security, documentation/AI, contracts/compatibility, and delivery/review standards. The standards index and Onyx Base Constitution are the authority; no exception or departure is planned. Fresh-project setup is a required acceptance check because the bootstrapper depends on standard Spec Kit ownership and an installed Codex integration.
