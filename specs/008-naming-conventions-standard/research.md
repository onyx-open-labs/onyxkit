# Research: Naming Conventions Standard

## Decision: Use the existing standards topic layout

**Decision**: Add `docs/standards/naming-conventions.md` beside `coding.md` and link to it from both `README.md` and `coding.md`.

**Rationale**: OK-7 specifies this location and both entry points. The current standards index is organized as one link per topic, and the coding standard already has a related-standards section.

**Alternatives considered**: Put all naming guidance in `coding.md` (does not provide the requested companion standard); place a second copy in the index (duplicates and risks drift).

## Decision: Keep the shared guidance ecosystem-neutral

**Decision**: Make supported language/toolchain and established local conventions authoritative for ecosystem details; scope C# examples and naming rules explicitly to .NET repositories.

**Rationale**: The standards apply across Onyx projects, while OK-7 supplies .NET-specific examples and forbids presenting them as universal.

**Alternatives considered**: Prescribe one casing or test convention for all ecosystems (conflicts with project-specific conventions); omit examples (less actionable than the supplied .NET guidance).

## Decision: Review public names through the contracts and Spec Kit workflow

**Decision**: Treat identifiers and names relied on by APIs, CLI, configuration, schemas, events, serialized fields, or documented paths as potential contracts. Require consumer/reference discovery, compatibility assessment, an appropriate migration or alias decision, and alignment of relevant specifications and feature contracts.

**Rationale**: This follows constitution Principle II and the adopted contracts and compatibility guidance, while meeting the feature's requirements for intentional renames.

**Alternatives considered**: Limit compatibility advice to source identifiers (misses externally communicated or persisted names); require an alias for every rename (the correct strategy depends on interface and consumers).

## Decision: Validate the documentation directly

**Decision**: Use requirement-based content review and repository-relative link/case checks. Do not add runtime tests, contracts, or dependencies.

**Rationale**: The deliverable is shared Markdown guidance and two links. Documentation link and content checks measure the stated outcomes; this feature has no application behavior to execute.

**Alternatives considered**: Add an application test suite or build dependency (no runtime behavior exists to exercise and this would expand scope); create a contracts directory (no external interface is introduced).

## Context reviewed

- OK-7 issue description and proposed content.
- `specs/008-naming-conventions-standard/spec.md` and requirements checklist.
- Project constitution 0.5.0; standards index, coding, repository/architecture, testing, documentation/AI, contracts/compatibility, and delivery/review guidance.
- Repository README and installed Spec Kit 1.5.2.dev0 integration metadata.

The shared standards are proposals on this feature branch until merged. The repository `main` branch exists, but `docs/standards/README.md` and `docs/standards/coding.md` are absent from that branch in the available checkout, so their adopted versions cannot be confirmed from the `main` baseline during this plan. The local standards content and constitution 0.5.0 were reviewed; verify adoption/version records during implementation/review and report this baseline limitation.
