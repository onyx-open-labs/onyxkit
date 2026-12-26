# Feature Specification for Onyx Documentation Maintenance

**Source**: https://onyxdigital.atlassian.net/browse/OK-3

## User Scenarios & Testing

### User Story 1 - Keep CLI guidance current (Priority: P1)

A Solution Bootstrapper CLI maintainer uses the documentation maintenance skill to identify documentation impact while planning a change, update guidance during implementation, and report any gaps during review. The same skill supports standalone documentation maintenance.

**Why this priority**: Maintainers need guidance that matches the CLI and its support procedures throughout delivery.

**Independent Test**: Open the skill from the repository skill directory and apply its instructions to a proposed switch and a scaffold guide change.

**Acceptance Scenarios**:

1. **Given** a change to CLI behaviour, setup, architecture, or support procedures, **when** a maintainer plans it, **then** the skill directs them to the applicable standards, README, decisions, contracts, and mentions of affected commands, options, paths, and examples.
2. **Given** an implementation changes the scaffold layout or generated guide, **when** the maintainer applies the skill, **then** they update the authoritative guidance, link related pages where useful, and verify affected local links, commands, and examples.
3. **Given** a change under review, **when** guidance is missing or stale, **then** the skill directs the maintainer to report the affected file and observable behaviour and record documentation impact and verification limits in the delivery summary.

## Edge Cases

- A checkout may lack the project-specific standards or scaffold files named in the examples. Use the current governance guidance and report any source or verification that could not be checked.

## Requirements

### Functional Requirements

- **FR-001** The toolkit MUST include a discoverable documentation maintenance skill covering CLI behaviour, setup, architecture, support procedures, and standalone documentation maintenance, with pointers to documentation and delivery standards.
- **FR-002** The skill MUST identify documentation work during planning by checking the README, relevant decisions and feature contracts, and existing references to affected commands, options, paths, and examples.
- **FR-003** The skill MUST direct maintainers to update the source of truth, link related pages as needed, and verify changed local links, commands, and examples during implementation.
- **FR-004** The skill MUST direct reviewers to report stale or missing guidance by affected file and observable behaviour, and to record documentation impact and verification limits in the delivery summary.
- **FR-005** The skill MUST illustrate a new CLI switch and a change to the scaffold layout or generated guide.

## Success Criteria

### Measurable Outcomes

- **SC-001** A maintainer can find the skill by name and identify the applicable standards and documentation work for both examples.
- **SC-002** The skill gives maintainers a concrete action for planning, implementation, and review, including instructions for reporting verification limits.

## Non-goals

- Changing CLI behaviour, authoring new standards, or adding the example scaffold assets to OnyxKit.

## Change-level rules

- Follow the Onyx constitution's requirements for accurate documentation, proportional verification, and delivery reporting.

## Verification plan

- Validate discovery metadata and resolve the skill's local Markdown links and section anchors.
- Walk through the switch and scaffold examples against the skill's planning, implementation, and review instructions.

## Assumptions

- The standards and scaffold paths from the Jira example belong to a consuming project. Use the Onyx Base Constitution as the local reference when the project standards are unavailable, and name the example paths as project-relative references.

## Verbatim Constraints

- `onyx-docs-maintenance`

## Approach

- Add `.agents/skills/onyx-docs-maintenance/SKILL.md` using the supplied trigger and documentation map. Include the consuming project's standards and scaffold paths, plus working links to Onyx documentation and delivery requirements.
- Verify the skill's public Markdown, discovery metadata, reference targets, and the actions produced by each example. The feature adds no runtime dependencies.
