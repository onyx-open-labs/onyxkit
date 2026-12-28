# Implementation Plan: Restrict OnyxKit Bootstrapper Payload

**Branch**: `feat/OK-15-bootstrapper-payload` | **Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

## Summary

Make `Start-OnyxKitBootstrapper.ps1 -Init` and `-Update` stage only the curated OnyxKit skill, standards, and constitution paths. Replace recursive repository-wide payload roots with a source allowlist and use that same allowlist for state validation and both actions. Keep Spec Kit base assets outside the managed set so standard Spec Kit initialization owns them and existing target files remain untouched.

## Technical Context

**Language/Version**: Windows PowerShell 5.1-compatible script.
**Primary Dependencies**: Existing PowerShell/.NET Framework APIs, Git, and the bootstrapper's existing HTTPS archive retrieval; no new dependency.
**Storage**: Target repository files and `.onyxkit/installation.json`; temporary archive and transaction files remain outside the target until apply.
**Testing**: Existing standalone PowerShell test script at `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`; run through its Windows PowerShell 5.1 host where available.
**Target Platform**: Windows PowerShell 5.1 and a local Git work tree.
**Project Type**: Repository utility script.
**Performance Goals**: No numeric target specified; retain one source revision and archive retrieval per operation.
**Constraints**: Preserve current `-Init` and `-Update` switches, existing managed-file conflict and rollback behavior, standard Spec Kit assets, and unrelated target content. Source and target allowlists must be the same for initialisation, update, and installation-state validation.
**Scale/Scope**: One bootstrapper, its focused test suite, and feature planning artifacts; one finite curated source path set.

## Constitution Check

| Principle | Assessment | Plan evidence |
|---|---|---|
| I. Proportionate architecture and explicit boundaries | PASS | Keep the existing script and transaction flow; enforce the payload boundary with a finite allowlist. |
| II. Clear code and focused changes | PASS | Change payload selection and relevant tests only; preserve the established CLI and avoid changing payload contents. |
| III. Behaviour-focused testing | PASS | Verify observable installed paths and hashes for clean initialization and update against Spec Kit fixtures. |
| IV. Safe failure and data integrity | PASS | Retain stage-before-write, conflict preflight, rollback, and success reporting only after eligible changes apply. |
| V. Structured, correlated and safe observability | PASS | Keep existing logging behavior and verify reported success reflects the curated operation. |
| VI. Secure configuration and inputs | PASS | Continue validating archive paths and destination containment; never trust source-tree membership as eligibility. |
| VII. Accurate documentation and responsible AI assistance | PASS | Document the exact payload allowlist and test scenarios; update the existing CLI contract without changing flag names. |

## Project Structure

```text
build/Start-OnyxKitBootstrapper.ps1             # changed: curated payload allowlist and managed-path checks
tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1 # changed: clean-target and protected-Spec-Kit coverage
specs/015-bootstrapper-payload/
├── plan.md                                     # new: implementation plan
├── research.md                                 # new: payload-boundary decisions
├── quickstart.md                               # new: validation scenarios
└── contracts/bootstrapper-cli.md               # new: retained CLI and payload contract
```

**Structure Decision**: Keep the existing production script and standalone test entry point. Plan artifacts stay with the OK-15 specification.

## Call paths

```calls Init and Update payload selection
  Invoke-OnyxKitAction() @ build/Start-OnyxKitBootstrapper.ps1:664
~   Get-StagedPayload() @ build/Start-OnyxKitBootstrapper.ps1:394
~   Test-ManagedPath() @ build/Start-OnyxKitBootstrapper.ps1:379
~   New-ChangePlan() @ build/Start-OnyxKitBootstrapper.ps1:501
```

```calls Isolated payload verification
  Invoke-Bootstrapper() @ tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1:164
~   New-Archive() @ tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1:75
```
note: Source filtering, update state validation, and target verification must share the same curated path boundary.

## Design

### Curated payload boundary

The eligible source-to-destination paths are:

| Source path | Destination path | Included content |
|---|---|---|
| `.agents/skills/onyx-conventional-commits/` | Same | Maintained Onyx commit guidance and supporting files. |
| `.agents/skills/onyx-docs-maintenance/` | Same | Maintained Onyx documentation guidance and supporting files. |
| `.agents/skills/onyx-semantic-versioning/` | Same | Maintained Onyx versioning guidance and supporting files. |
| `.agents/skills/onyx-standards/` | Same | Maintained Onyx standards guidance and supporting files. |
| `.agents/skills/onyxkit-build/` | Same | OnyxKit build workflow and supporting files. |
| `.agents/skills/onyxkit-constitution/` | Same | OnyxKit constitution workflow and supporting files. |
| `.agents/skills/onyxkit-usage-reporting/` | Same | OnyxKit usage reporting workflow and supporting files. |
| `.agents/skills/speckit-companion-*/` | Same | OnyxKit Companion workflow commands and supporting files. |
| `.specify/extensions/companion/` | Same | OnyxKit Companion extension scripts, workflow definitions, and support assets. |
| `docs/standards/` | Same | Shared standards index and topic documents. |
| `docs/constitution/constitution.md` | Same | Shared Onyx constitution. |

Select archive entries only when they match these roots. Use the exact resulting relative-path set for the managed-path predicate, manifest baselines, and content staging. Exclude every `.specify/` path outside `.specify/extensions/companion/`, generic `.agents/skills/speckit-*` base skills, `.codex/config.toml`, `specs/001-onyx-constitution/`, and all other source paths. Do not delete or rewrite previously installed files that fall outside the new allowlist: they are no longer managed and may include a target's existing Spec Kit installation. Do not add allowlisted roots that are absent from a source revision; fail before target writes if a required curated root or required payload file is missing.

### Initialization and update behavior

Both actions retrieve and validate the curated payload before target writes. Initialization may create only eligible destination files and their required parent directories. Existing files at eligible destinations keep the current conflict policy. Update may refresh only paths in the current curated allowlist whose existing baselines pass the established conflict checks. Existing standard Spec Kit assets and unrelated project files remain outside the change set, even when they occupy similarly named trees or were recorded by an earlier broader installation manifest. Publish success only after the eligible change set and manifest update complete; preserve the existing transaction rollback path.

The tests should create archive fixtures containing eligible files plus clearly excluded sentinels, including `.specify/scripts/`, `.specify/templates/`, `.specify/extensions.yml`, a generic base skill under `.agents/skills/speckit-plan/`, `.codex/config.toml`, and unrelated source files. Verify a clean initialization adds only allowlisted paths. For update, snapshot existing Spec Kit base assets and unrelated target files before the run and compare paths and contents afterward while verifying eligible OnyxKit files and Companion extension files refresh.

### Verification

Use the actual `-Init` and `-Update` entry points in the isolated Git targets already supported by the test harness. Assert exact destination inventories, content hashes, manifest membership, preserved excluded sentinels, no unrelated target modifications, and no false success on incomplete required payload. Run the focused PowerShell suite and `git diff --check`; report unavailable Windows PowerShell 5.1 verification explicitly.

## Standards and exceptions

Apply repository architecture, testing, configuration/security, contracts/compatibility, documentation/AI guidance, and delivery/review standards. The standards index in `main` identifies constitution 0.5.0 as the source baseline; no applicable principle is violated and no exception is proposed.
