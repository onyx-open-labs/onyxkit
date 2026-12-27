# Feature Specification for Onyx Standards Skill

**Source**: https://onyxdigital.atlassian.net/jira/browse/OK-5

## User Scenarios & Testing

### User Story 1 - Find applicable standards (Priority: P1)

A contributor opens the standards skill for a change and finds the local instructions, governance and topic guidance that apply to the work.

**Why this priority**: Contributors need an authoritative starting point before making decisions.

**Independent Test**: Open the skill for a repository change and follow its links in both a complete checkout and a checkout with missing guidance.

**Acceptance Scenarios**:

1. **Given** a complete checkout, **when** a contributor opens the skill, **then** the index and all named topics resolve and the contributor can identify the local instructions, constitution where present, stack and approved tools.
2. **Given** a proposal on a feature branch or a missing topic file, **when** the contributor evaluates it, **then** they can identify its adoption or availability and proceed with applicable guidance they can verify.

### User Story 2 - Apply standards in scope (Priority: P2)

A contributor uses the relevant standards to plan and implement a change or to review someone else's work.

**Why this priority**: The guidance must translate repository rules into actions appropriate to the change.

**Independent Test**: Walk through a planned CLI contract change and a review of a documentation-only change.

**Acceptance Scenarios**:

1. **Given** a proposed change to observable behaviour, **when** the contributor plans it, **then** they identify affected boundaries, applicable rules, expected behaviour, proportionate checks, exclusions and any conflicts or exceptions.
2. **Given** an implementation or review request, **when** the contributor follows the guidance, **then** implementation uses local patterns within scope and review findings cite the file, rule, consequence and remedy.

### User Story 3 - Report verification evidence (Priority: P3)

A contributor finds the repository's approved checks and reports what was verified, including results and limitations.

**Why this priority**: Reviewers need to assess delivery and compatibility from actual evidence.

**Independent Test**: Walk through a change with one applicable check and one blocked or omitted check.

**Acceptance Scenarios**:

1. **Given** a change and documented check commands, **when** verification finishes, **then** the contributor reports actual results, blocked or omitted checks, compatibility implications and unresolved assumptions or exceptions.

## Edge Cases

- A consuming repository may lack a constitution, index, topic or approved verification command. Identify the missing resource and report the resulting limitation.
- A change may include proposed standards or an unresolved exception. Apply the verified adopted baseline and surface the item for the appropriate authority.
- Documentation-only and review-only requests call for evidence and actions within their respective scope.

## Requirements

### Functional Requirements

- **FR-001** The toolkit MUST provide a discoverable standards skill with resolvable links to an authority index and all 12 issue topics.
- **FR-002** The skill MUST guide contributors to discover local instructions, the constitution where present, the stack, supported tools and relevant standards, report unavailable resources, and distinguish adopted rules, recommendations and proposals.
- **FR-003** The skill MUST guide planning to identify affected boundaries, expected behaviour, applicable requirements, proportionate verification, relevant exclusions and policy conflicts or exceptions.
- **FR-004** The skill MUST guide scoped implementation and review using existing patterns and findings that cite the file, rule, consequence and remedy.
- **FR-005** The skill MUST guide discovery of approved checks and reporting of actual results, blocked or omitted checks, compatibility implications and unresolved assumptions or exceptions.

## Success Criteria

### Measurable Outcomes

- **SC-001** The skill resolves its authority index and all 12 named topics in the intended layout.
- **SC-002** A walkthrough of a missing resource and a proposed rule produces an explicit availability or adoption finding for each.
- **SC-003** Walkthroughs for planning, implementation, review and verification cover every action listed in FR-003 through FR-005.

## Non-goals

- Runtime behaviour, delivery automation and changes to the governing constitution.

## Change-level rules

- Derive baseline guidance from the constitution and identify topic recommendations as such.
- Treat feature-branch additions as proposals pending adoption on main.
- Keep stack-specific tooling conditional on the consuming project's approved tools.

## Verification plan

- Check skill discovery metadata, links, topic coverage and the authority wording.
- Walk through a missing-resource checkout, a planned contract change, a behavioural implementation and a documentation-only review with a blocked check.

## Assumptions

- The missing index and topic resources are in scope because the linked issue requires all of them to resolve in this layout.
- The topic pages can be concise baseline guidance derived from the constitution, with project-specific thresholds and tools delegated to each project.

## Verbatim Constraints

- `onyx-standards`
- `.agents/skills/onyx-standards/`
- `docs/standards/README.md`
- `main`
