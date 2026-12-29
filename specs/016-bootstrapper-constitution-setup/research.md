# Research: Bootstrapper Constitution Setup

## Decision: Extend the existing curated payload

**Rationale**: `build/Start-OnyxKitBootstrapper.ps1` already stages a finite allowlist, checks required entry points before target changes, and applies changes through its current manifest and file transaction. The constitution skill and shared base are already represented in the payload; the missing publisher and Spec Kit override belong in that same mechanism. A second initializer would add a setup step and create competing ownership.

**Alternatives considered**: Keep `Initialize-OnyxKit.ps1` as a separate required command, which conflicts with the one-bootstrapper acceptance criteria; or recursively copy all Spec Kit files, which crosses the OK-15 boundary and could overwrite project-managed content.

## Decision: Treat installation as workflow provisioning only

**Rationale**: The live constitution is `.specify/memory/constitution.md`; the installed constitution skill requires an explicit user request before drafting and publishing governance. Bootstrap must not create or amend this file. Existing target writes remain limited to the four named workflow assets plus the bootstrapper's installation manifest.

**Alternatives considered**: Run the constitution skill as part of `-Init` or copy the shared base into the live constitution. Both would change governance without a maintainer request and violate the specification.

## Decision: Keep standard Spec Kit initialization first and verify in a fresh target

**Rationale**: The README pins the Spec Kit CLI and Codex integration and gives a standard `specify init` command. The constitution override is an OnyxKit extension installed afterwards; standard Spec Kit owns its core files. An isolated fresh target can verify the documented ordering, asset inventory, unchanged live state and manual invocation availability.

**Alternatives considered**: Verify only against the OnyxKit source checkout, which already has the assets and cannot prove bootstrap installation; or provision Spec Kit core files from OnyxKit, which violates the OK-15 ownership boundary.

## Context examined

- `build/Start-OnyxKitBootstrapper.ps1`: curated path declarations, required payload validation, managed destination planning and transactional apply.
- `tests/onyxkit-bootstrapper/Test-OnyxKitBootstrapper.ps1`: isolated archive fixtures, exact target inventory, failure, conflict and rollback scenarios.
- `README.md`: pinned fresh-project initialization flow and the currently separate OnyxKit initializer command.
- `specs/015-bootstrapper-payload/plan.md`: established payload boundary and test approach; all `.specify` core assets and `speckit-*` skills are excluded from the OnyxKit payload.
- `.agents/skills/onyxkit-constitution/SKILL.md`: accepted manual invocations and the live constitution path.
- `docs/standards/onyxkit/README.md`, `repository-architecture.md`, `testing.md`, `documentation-ai.md`, and `docs/constitution/constitution.md`: applicable architecture, testing, documentation and governance obligations.

No new dependency, service, persistent schema or public command is required. The exact CLI remains `Start-OnyxKitBootstrapper.ps1 -Init`.
