# Implementation Plan: OnyxKit PowerShell Bootstrapper

**Branch**: `feat/OK-13-create-powershell-script` | **Date**: 2026-12-28 | **Spec**: [spec.md](./spec.md)

## Summary

Add a PowerShell 5.1 compatible `build/Start-OnyxKitBootstrapper.ps1` that installs or updates the explicitly mapped OnyxKit payload into the current local Git repository. Reuse the reference script's banner and opt-in logging/session lifecycle, replacing its scaffold prompt with `-Init`/`-Update` actions, an interactive Initialise/Update/Cancel menu, and transaction-safe payload handling. Resolve `main` once and only resolve `develop` if `main` cannot be resolved; download and validate the complete payload from the selected immutable commit before touching the target.

## Technical Context

**Language/Version**: Windows PowerShell 5.1 syntax and runtime APIs; no PowerShell 7-only syntax.
**Primary Dependencies**: PowerShell/.NET Framework built-ins, Git executable for local repository root detection, and GitHub HTTPS endpoints; no added modules.
**Storage**: Target repository files plus a small tool-owned `.onyxkit/installation.json` installation record; temporary staging and rollback copies outside the target until commit.
**Testing**: Existing PowerShell test conventions and isolated temporary Git repositories; plan for Windows PowerShell 5.1 scenarios from FR-014. Confirm available test harness during implementation.
**Target Platform**: Windows PowerShell 5.1 on Windows; local filesystem Git repository.
**Project Type**: Repository utility script.
**Performance Goals**: No numeric target specified. One source revision resolution and one payload retrieval per operation; no unnecessary writes on an identical run.
**Constraints**: Preserve Git metadata and unrelated files; reject linked/reparse paths; one immutable source SHA; full preflight before writes; actionable errors; bounded network timeouts; preserve opt-in JSON/text logs and redact sensitive content.
**Scale/Scope**: One local repository, one fixed payload mapping, and the documented managed files per run.

## Constitution Check

- **I. Proportionate architecture and explicit boundaries**: Pass. A single script has clear phases (argument/action selection, target validation, source resolution/retrieval, staging, conflict analysis, apply/rollback, reporting); no new runtime dependency.
- **II. Clear code and focused changes**: Pass. Add the requested bootstrapper and its tests/docs; preserve established repository paths and reference script session/log contracts.
- **III. Behaviour-focused testing**: Pass with required implementation evidence. Use isolated repositories and observable content, logs, and exit outcomes for every FR-014 scenario, including material failure paths.
- **IV. Safe failure and data integrity**: Pass by design. Validate and stage before writes, enumerate all conflicts first, snapshot affected destinations, apply only nonconflicting files, and restore snapshots on failure; report exact residual paths if rollback fails.
- **V. Structured, correlated and safe observability**: Pass by design. Preserve opt-in per-session JSON/text logging and sequence/correlation fields; log stable safe action/failure events and omit credential-bearing URLs, raw responses and payload contents.
- **VI. Secure configuration and inputs**: Pass by design. Validate switches, repository root, commit SHA, archive paths and destination containment; use HTTPS, explicit timeouts, no credentials in source or logs, and reject reparse-point traversal.
- **VII. Accurate documentation and responsible AI assistance**: Pass. Update the feature design and quickstart with actual commands and known limits; verify against the reference and repository tree.

## Design

### Boundaries and operation flow

Keep the new user-facing bootstrapper in `build/Start-OnyxKitBootstrapper.ps1`. The repository already has `build/Initialize-OnyxKit.ps1`, a separate PowerShell 7 constitution setup helper; preserve its purpose and do not reuse it for this feature. Separate internal functions for validating the action and current Git root, resolving one source commit, retrieving/extracting a commit-pinned archive into a private temp directory, validating payload completeness, checking paths and prior state, building the change set, applying writes, rollback, and lifecycle output. Interactive choices dispatch to the same action path as switches. Cancellation exits before source or target mutation.

Resolve the repository's `main` branch to a full SHA with an explicit short network timeout. If and only if the branch reference cannot be resolved, try `develop`; if a resolved commit's archive or required payload is invalid, fail without fallback. Fetch the archive addressed by that SHA, not by a moving branch name. Check archive entries for traversal/reparse hazards and required files before using it. Stage the selected payload once so every installed file is from the same revision.

### Payload and destination map

The map is explicit and version-controlled in the script. Copy only the following mappings; recurse within each listed source directory while retaining relative paths:

| Source in `onyx-open-labs/onyxkit` | Destination in target repository | Notes |
|---|---|---|
| `.agents/skills/` | `.agents/skills/` | All shared skill files and nested support files. |
| `.specify/` | `.specify/` | Spec Kit scripts, templates, extensions, integrations, workflows and configuration. |
| `specs/001-onyx-constitution/` | `specs/001-onyx-constitution/` | Constitution workflow specification and its support guide. |
| `docs/standards/` | `docs/standards/` | Shared engineering standards and index. |
| `docs/constitution/constitution.md` | `docs/constitution/constitution.md` | Shared constitution. |
| `.codex/config.toml` | `.codex/config.toml` | Repository configuration needed by commands. |
| generated tool state (no source file) | `.onyxkit/installation.json` | Schema version, source repository, branch, commit SHA and per-destination SHA-256 baseline. |

The repository inspection confirmed all mapped source roots exist in the current tree. The `.specify/` and `.agents/skills/` mappings include their nested assets. Payload validation must require each mapping root and at least one regular file per directory mapping; preserve empty directories only when needed by files. No other OnyxKit source-tree paths are copied.

### State, conflicts, and writes

Initialise requires an existing writable Git work tree and treats each existing destination file as a conflict, even when its content happens to match, unless the policy establishes it as already managed. Update requires a valid installation record and verifies its path set and recorded hashes. Compare each managed destination with its recorded prior hash before preparing writes: unchanged managed files are eligible for refresh; locally edited files are conflicts. If state is absent or invalid, differing files at managed destinations are conflicts; report all conflicts before any payload writes. Identical files need no write. Continue refreshing eligible managed files while leaving conflict paths untouched, and report both outcomes.

Create a complete staged change set and a backup of every existing file to be replaced before applying. Create only parent directories needed by the selected payload. Apply files through same-volume temporary files and replace/move operations supported by .NET Framework; record each created/replaced path. On a write error, restore replacements from backups and delete files/directories created by this run in reverse order. If restoration itself fails, do not claim rollback success: report each remaining changed path and a concrete recovery location/action. Publish the new state record atomically only after payload application; preserve conflict-file prior state in a way that continues to identify local edits on a later run. Treat a fully identical run as a no-op except for any state metadata that actually needs correction.

### Interface and logging

Keep `-EnableLogging` and `-EnableTextLogging` independent and opt-in. Add `-Init` and `-Update`; reject both before I/O. Without either, require an interactive supported host and display Initialise, Update, Cancel; redirected input without a switch is an actionable error. Keep machine-readable diagnostics off JSON result output. Continue the reference script's session start/completion and safe error boundary, adapting event names and user-facing text to OnyxKit. Do not log archive URLs with tokens, response bodies, file contents, or raw dependency exceptions.

### Project Structure

```text
build/
├── Initialize-OnyxKit.ps1      # existing constitution setup helper, unchanged
└── Start-OnyxKitBootstrapper.ps1
tests/
└── onyxkit-bootstrapper/
    └── Test-OnyxKitBootstrapper.ps1 # follow the existing standalone test-script style
specs/014-powershell-bootstrapper/
├── plan.md
├── research.md
├── data-model.md
└── quickstart.md
```

**Structure Decision**: Keep the new production entry point under the existing `build/` folder and preserve the separate constitution setup helper. Follow the existing `tests/onyxkit-constitution/Test-OnyxKitConstitution.ps1` naming, custom assertion-helper style and directory convention. Do not introduce Pester or another test framework unless repository conventions change.

## Verification strategy

Use Windows PowerShell 5.1 and isolated temporary Git work trees with a controlled source fixture or injectable internal source boundary. Exercise interactive Initialise, Update and Cancel; redirected `-Init`/`-Update`; both switches; source resolution and fallback; malformed/incomplete pinned payload; initialisation collisions; update with a recorded baseline and local edits; missing/invalid state; idempotent repeat; file and directory link traversal; and injected failures during staging, replacement, state publication and rollback. Assert complete conflict reporting before writes, source SHA consistency, content hashes, unchanged unrelated files and `.git` metadata, rollback outcomes, stable success/failure events, no sensitive values in logs, and actionable exit/error output. Run `git diff --check` and the focused PowerShell test suite. Record unsupported 5.1/runtime checks as a blocker rather than inferring compatibility from a newer PowerShell version.

## Standards and exceptions

Apply the local Onyx standards index topics for repository/architecture, coding, testing, error handling, logging, security/configuration, CLI contracts/compatibility, documentation, dependency/supply-chain and release readiness. The local index points to constitution version 0.5.0; this branch is based on `develop`, so the repository's current proposal status relative to `main` must be confirmed at implementation/review. No exception is proposed. The reference script and the in-repository utility were inspected; exact supported 5.1 test host availability remains to be checked during implementation.

## Complexity Tracking

No constitution violations or additional architecture layers are proposed.
