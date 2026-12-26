# Feature Specification: Onyx Semantic Versioning Skill

**Source**: https://onyxdigital.atlassian.net/browse/OK-4

## User Scenarios & Testing

### User Story 1 - Choose a release version (Priority: P1)

As an Onyx maintainer, I want agents to apply Semantic Versioning when proposing, reviewing, or updating releases of applications, packages, and engineering standards so that the version communicates the impact on consumers.

**Why this priority**: Maintainers and consumers rely on the version to understand compatibility.

**Independent Test**: Locate the skill by name and use its guidance to review release scenarios covering a breaking change, an addition, a deprecation, a bug fix, an initial release, and a prerelease.

**Acceptance Scenarios**

1. **Given** a stable release, **when** its public contract is broken, extended, deprecated, or preserved by a bug fix, **then** the guidance selects the applicable bump and resets lower components as required.
2. **Given** an initial-development project, **when** a maintainer plans a release, **then** the guidance applies the project's documented versioning scheme, calls out compatibility impact, and identifies the version that establishes the stable contract.
3. **Given** a prerelease, a build identifier, or a change to released contents, **when** the maintainer reviews the version, **then** the guidance explains how the suffixes affect precedence and when a new version is required.
4. **Given** a commit labeled as a fix that removes a supported CLI option, **when** the maintainer reviews a stable release, **then** the guidance bases the bump on the incompatible public change.

### Edge Cases

- Public deprecation requires a minor bump for a stable release even when consumers can still use the deprecated behavior.
- Two versions that differ only in build metadata have equal precedence.
- A compatible commit label can accompany incompatible documented CLI behavior.

## Requirements

### Functional Requirements

- **FR-001**: OnyxKit MUST expose a discoverable skill with the supplied identity and Semantic Versioning 2.0.0 reference.
- **FR-002**: The skill MUST select stable major, minor, and patch bumps based on compatibility impact, including public deprecations and component resets.
- **FR-003**: The skill MUST apply the documented project scheme for initial development, report compatibility impact, and identify how to establish a stable public contract.
- **FR-004**: The skill MUST explain prerelease precedence, build metadata precedence, and publishing a new version for changed release contents.
- **FR-005**: The skill MUST verify the bump against the documented public contract using Conventional Commits as evidence of intent, including supported CLI invocation, options, exit behavior, and documented output and file formats where applicable.

## Success Criteria

### Measurable Outcomes

- **SC-001**: The skill is discoverable by its exact name and links to Semantic Versioning 2.0.0.
- **SC-002**: All four acceptance scenarios produce the expected guidance when checked against the published skill.

## Non-goals

- Release automation, publishing a release, or changing an existing version.

## Change-level rules

- Use the skill name and description supplied in the issue.

## Verification plan

- Verify the skill's discovery path and metadata.
- Check the skill as published against the stable, initial-development, release precedence, and CLI compatibility scenarios above.

## Assumptions

- Discoverability means that Codex can find the skill from the OnyxKit repository root.

## Verbatim Constraints

- Name: `onyx-semantic-versioning`
- Description: `Apply Semantic Versioning when proposing, reviewing, or updating Onyx release versions for applications, packages, or engineering standards.`
- Reference: `https://semver.org/`

## Approach

- Add `.agents/skills/onyx-semantic-versioning/SKILL.md` using the issue's proposed skill content and the existing repository skill layout.
- Check the published skill file against the issue and the linked Semantic Versioning specification.
