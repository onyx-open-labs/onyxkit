# Research: Restrict OnyxKit Bootstrapper Payload

## Decision: Replace recursive repository roots with a curated allowlist

**Decision**: Include `.agents/skills/onyx-conventional-commits/`, `.agents/skills/onyx-docs-maintenance/`, `.agents/skills/onyx-semantic-versioning/`, `.agents/skills/onyx-standards/`, `.agents/skills/onyxkit-build/`, `.agents/skills/onyxkit-constitution/`, `.agents/skills/onyxkit-usage-reporting/`, `.agents/skills/speckit-companion-*/`, `.specify/extensions/companion/`, `docs/standards/`, and `docs/constitution/constitution.md`, preserving source-relative destinations.

**Rationale**: These are maintained Onyx and OnyxKit skills, standards, and constitution assets. Repository membership alone does not establish payload eligibility. The source tree contains general Spec Kit skills and many unrelated files alongside these maintained assets.

**Alternatives considered**: Copying the full `.agents/skills/` tree includes standard `speckit-*` skills; copying the full `.specify/` tree imports Spec Kit scripts, templates, configuration, and unrelated extensions. Both violate the requested payload boundary. Omitting `.specify/extensions/companion/` would leave the maintained OnyxKit Companion skills without their extension implementation. Including `.codex/config.toml` or `specs/001-onyx-constitution/` would add repository configuration or a spec tree outside the specified skills, documentation, and standards set.

## Decision: Apply the same path predicate to archive extraction and manifest validation

**Decision**: Filter source archive members before staging and use the identical path boundary when validating `.onyxkit/installation.json` entries.

**Rationale**: Filtering only writes could still accept out-of-scope paths as managed state. One predicate keeps initialization and update eligibility consistent and prevents an old or malformed manifest from expanding the managed set.

**Alternatives considered**: Separate source and state path checks risk drift; trusting prior manifest entries permits obsolete broad roots such as `.specify/` to affect update behavior.

## Decision: Leave files outside the new allowlist untouched, including older installed Spec Kit files

**Decision**: Stop managing out-of-allowlist entries without pruning them. Preserve existing paths and contents in the target.

**Rationale**: Standard Spec Kit initialization owns its files, and OK-15 explicitly protects pre-existing Spec Kit installations and unrelated project content. Removing files that an older bootstrapper installed would still mutate protected target content.

**Alternatives considered**: Pruning stale manifest entries would delete assets from the target and could remove or replace files maintained by standard Spec Kit. Keeping the old broad allowlist would continue copying unrelated source content.

## Decision: Keep the public switches and verify path-level behavior through the existing harness

**Decision**: Retain `-Init`, `-Update`, the existing PowerShell 5.1 baseline, and the standalone isolated-repository test harness. Extend fixtures to include eligible and excluded source files and a pre-existing Spec Kit installation.

**Rationale**: The feature changes what the actions may copy, not how callers invoke them. Existing test seams already provide controlled archive and target state for observable file-level checks.

**Alternatives considered**: A new test dependency or CLI redesign adds scope without improving evidence for the acceptance criteria.
