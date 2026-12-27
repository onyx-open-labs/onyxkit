# Feature Specification: Naming Conventions Standard

**Feature Branch**: `feat/OK-7-naming-conventions-standard`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "OK-7 naming-conventions standard — publish a companion naming conventions standard, link it from the standards index and coding standard, and cover the supplied requirements and examples."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Find naming guidance (Priority: P1)

As an Onyx contributor, I can find the naming standard from the standards index and coding guidance so that I can apply consistent, discoverable naming conventions.

**Why this priority**: Discoverability is the primary outcome of publishing the standard.

**Independent Test**: A contributor follows the naming links from both the standards index and coding standard and reaches the naming guidance.

**Acceptance Scenarios**:

1. **Given** a contributor is reading the standards index, **When** they follow its naming conventions link, **Then** the naming standard is available at the linked repository path.
2. **Given** a contributor is reading the coding standard, **When** they follow its naming conventions link, **Then** the same standard is available at the linked repository path.

---

### User Story 2 - Choose clear names within the project (Priority: P1)

As an Onyx contributor, I can use guidance for domain terminology, intent, side effects, casing, paths, and test names that respects my repository's language and tooling.

**Why this priority**: Contributors need actionable naming guidance that fits their supported ecosystem.

**Independent Test**: A reviewer can use the standard to assess representative domain, operation, boolean, path, and test names and identify which conventions apply to the project's ecosystem.

**Acceptance Scenarios**:

1. **Given** a contributor is naming a concept or operation, **When** they consult the standard, **Then** it explains how names express domain meaning, intent, and side effects.
2. **Given** a contributor is naming a path or test, **When** they consult the standard, **Then** it explains casing and path conventions and how test names communicate expected behaviour and conditions.
3. **Given** a repository uses a supported language or toolchain, **When** a contributor applies examples, **Then** ecosystem-specific examples are clearly scoped and existing repository conventions remain applicable.

---

### User Story 3 - Rename an externally referenced name safely (Priority: P2)

As an Onyx contributor, I can assess an intentional public rename and align feature contracts with the decision so that consumers and specifications stay consistent.

**Why this priority**: Public naming changes can affect consumers and need explicit compatibility decisions.

**Independent Test**: A reviewer can use the standard to identify relevant consumers, compatibility implications, affected references, and the Spec Kit artifacts that need alignment for a proposed public rename.

**Acceptance Scenarios**:

1. **Given** a public identifier or other externally referenced name is proposed for renaming, **When** the change is reviewed, **Then** the guidance calls for identifying consumers, assessing compatibility, and deciding whether migration or an alias is needed.
2. **Given** a feature contract changes a public name, **When** its artifacts are reviewed, **Then** the standard requires documenting the name change and compatibility implications and aligning affected specifications and contracts.

### Edge Cases

- A repository is case-sensitive and a file or path is renamed: guidance must account for references whose case differs.
- A name is referenced by external consumers, serialized data, configuration, CLI usage, events, or documentation: guidance must treat those references as potential contracts.
- A .NET example is read in a repository using another ecosystem: the example must be clearly scoped and not presented as a universal convention.
- Existing local conventions conflict with a general recommendation: contributors follow supported ecosystem and repository conventions, while preserving applicable adopted requirements.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The repository MUST provide a naming conventions standard at `docs/standards/naming-conventions.md` as a companion to the coding standard.
- **FR-002**: The naming standard MUST explain how domain terminology and names communicate intent, roles, predicates, and operation side effects.
- **FR-003**: The naming standard MUST address casing, repository paths, and test names, including how names convey expected behaviour and relevant conditions.
- **FR-004**: The naming standard MUST direct repositories to follow their supported language and ecosystem and established repository conventions.
- **FR-005**: Any .NET project, namespace, identifier, and test conventions MUST be clearly scoped as .NET guidance and examples.
- **FR-006**: The naming standard MUST explain how to assess deliberate changes to externally referenced names, identify affected consumers and references, and account for compatibility, migration, or aliases as appropriate.
- **FR-007**: The naming standard MUST explain how intentional public name changes and compatibility implications are recorded and kept aligned with relevant Spec Kit specifications and feature contracts.
- **FR-008**: The standards index and coding standard MUST link to the naming standard, and each repository link MUST resolve to the intended document.
- **FR-009**: The naming standard MUST preserve the authority model of the adopted constitution and standards, and MUST distinguish requirements from recommendations and ecosystem-scoped examples.

### Key Entities *(include if data involved)*

- **Naming standard**: Repository guidance describing naming principles, ecosystem-scoped conventions, public-name compatibility, and review expectations.
- **Externally referenced name**: A name used by consumers or persisted or communicated through an interface, configuration, schema, event, serialized field, CLI, or documented path.
- **Feature contract**: Requirements and design artifacts that state intended names and behaviour for a change.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 3 intended documentation locations (the naming standard, standards index, and coding standard) exist and contain the required direct links or guidance.
- **SC-002**: 100% of the repository-relative links added for this feature resolve to an existing intended document.
- **SC-003**: A review against the supplied acceptance criteria confirms coverage of all 5 requested topic groups: terminology and intent, casing and paths, tests, public-name compatibility, and Spec Kit contract alignment.
- **SC-004**: Every .NET-specific convention in the standard is explicitly identified as applying to .NET repositories or examples.

## Assumptions

- The standard is repository documentation for Onyx contributors and uses the authority and adoption model already established by the constitution and standards index.
- The existing coding standard and standards index remain the entry points; this feature adds discoverability links rather than changing their existing guidance beyond the companion link.
- The supplied Jira description is the approved scope and examples; no additional language-specific convention set is required beyond clearly scoped .NET guidance.
- Publicly referenced names are treated as contracts when consumers or persisted/communicated data depend on them; exact migration choices depend on the affected interface and consumers.
