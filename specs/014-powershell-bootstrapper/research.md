# Research: OnyxKit PowerShell Bootstrapper

## Decision: Add a dedicated PowerShell entry point under `build/`

**Rationale**: The existing repository has a constitution setup helper at `build/Initialize-OnyxKit.ps1`, which declares PowerShell 7 and has a distinct purpose. This feature needs a separate user-facing `build/Start-OnyxKitBootstrapper.ps1` based on `Start-SolutionBootstrapper.ps1`. It does not justify a module or runtime package. Preserve the feature's PowerShell 5.1 compatibility.

**Alternatives considered**: Reusing the existing constitution helper would conflate unrelated behaviors and conflict with its PS 7-only contract; a module split adds packaging and import behavior without a current reuse requirement.

## Decision: Resolve a branch once, then retrieve by immutable commit SHA

**Rationale**: The specification requires all files in an operation to come from one revision. Resolve `main` to a SHA, then use an archive URL addressed by that SHA. Try `develop` only when resolving `main` fails. A missing/invalid payload at a resolved SHA is an operation failure, not a reason to silently change source.

**Alternatives considered**: Downloading each file from a branch URL can mix revisions as the branch moves; cloning the full repository is heavier and requires a working Git/network configuration beyond the local target validation.

## Decision: Stage and validate the full fixed payload before changing the target

**Rationale**: The source-to-destination mapping is small and fixed. A single pinned archive provides a coherent snapshot. Validate all required roots, archive member paths and destination containment before applying any files. Use a private temporary directory and clean it on every completion path.

**Alternatives considered**: Incremental per-file requests would complicate revision consistency, timeout behavior and partial retrieval recovery.

## Decision: Use a per-target installation record with SHA-256 baselines

**Rationale**: Update must tell an unchanged prior managed file from a local edit. Store the selected source/commit and each installed destination's content hash under the explicitly tool-owned `.onyxkit/installation.json`. Compare current content with the prior baseline before writes; report conflicts up front and preserve them.

**Alternatives considered**: Git status alone cannot distinguish intended user edits from changes to unrelated files and can be affected by staging/ignore rules. Timestamps are not content evidence.

## Decision: Apply a precomputed change set with backups and compensating rollback

**Rationale**: Filesystem writes do not provide a multi-file transaction. Back up all replacements and stage all incoming bytes before writes, then apply tracked operations. On failure restore backups and remove files and directories created by this run; expose exact residual paths if rollback fails.

**Alternatives considered**: Copying directly from source leaves partial payloads on failure; replacing the entire target subtree would delete unrelated/custom content and violate the scope.

## Decision: Retain reference logging contract but adapt event vocabulary

**Rationale**: The GitHub reference script `Start-SolutionBootstrapper.ps1` (main commit `d01e018f416200f709b1a1c4253ea4520c4b65e4`) contains the required opt-in JSON and text log controls, per-sink failure latches, session IDs/sequences, UTC timestamps, safe event records and top-level error handling. Preserve these observable lifecycle properties while changing service/event names and messages to the OnyxKit actions.

**Alternatives considered**: New logging dependencies would violate the no-dependency, single-script scope; retaining Solution Bootstrapper event names would misidentify the OnyxKit tool.

## Decision: No separate public contract directory

**Rationale**: This is a repository-local script, not a service or package with a separate schema. Its CLI switches, prompt outcomes, diagnostics and exit behavior are documented in the specification and data model. Keep contracts close to the implementation plan and tests.

**Alternatives considered**: A contract file would duplicate the feature specification without creating an independently consumed interface artifact.

## Evidence and open verification

- Inspected the referenced `Start-SolutionBootstrapper.ps1` from `onyx-open-labs/solution-bootstrapper-cli` main; retrieved blob SHA is recorded above.
- Inspected the repository's existing `build/Initialize-OnyxKit.ps1` and confirmed the mapped source roots `.agents/skills/`, `.specify/`, `specs/001-onyx-constitution/`, `docs/standards/`, `docs/constitution/constitution.md`, and `.codex/config.toml` exist in the current checkout.
- Local standards index lists the relevant topics and identifies constitution 0.5.0 as the baseline. Whether that baseline is already adopted on `main` must be verified before implementation/review; this plan follows the supplied local standards meanwhile.
- Confirm availability of an actual Windows PowerShell 5.1 host and the existing test harness during implementation.
