# Feature Specification: Comments Guidelines Standard

**Feature Branch**: `feat/OK-8-comments-guidelines-standard`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Publish a cross-project-type comments standard at `docs/standards/comments-guidelines.md`, link it from the standards index and documentation and AI guidance, and cover comment use, placement, API documentation, traceable TODOs and workarounds, stale comments, tests, scripts, configuration, sensitive information, .NET XML documentation, and Spec Kit feature artifacts."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Write useful comments (Priority: P1)

As an Onyx contributor, I want guidance on when and where comments help, so that I can preserve important context while keeping code readable.

**Why this priority**: Clear, relevant comments are the central purpose of the standard and apply across project types.

**Independent Test**: A contributor can consult the standard and determine when to add a comment, where to place it, and what context it should explain.

**Acceptance Scenarios**:

1. **Given** code whose names and flow do not explain an important invariant or constraint, **When** a contributor consults the standard, **Then** it explains when a comment should capture that context and where the comment belongs.
2. **Given** a comment that no longer matches changed code, **When** a contributor reviews the change, **Then** the standard directs them to update or remove stale or obsolete comments.

---

### User Story 2 - Document contracts and temporary decisions (Priority: P1)

As a maintainer, I want API documentation and temporary workarounds to retain useful, traceable context, so that callers and future maintainers can understand constraints and follow-up work.

**Why this priority**: Public contracts and temporary decisions can affect users and persist beyond the original change.

**Independent Test**: A maintainer can use the standard to identify useful API documentation and make a TODO or workaround traceable.

**Acceptance Scenarios**:

1. **Given** an API with input constraints, return values, errors, or side effects not clear from its signature, **When** its documentation is reviewed, **Then** the standard describes documenting useful contract details and scopes XML documentation guidance to .NET.
2. **Given** a workaround or deferred task, **When** a contributor records it, **Then** the standard calls for the observed constraint, relevant reference, and follow-up or removal condition where practical.

---

### User Story 3 - Apply guidance across project artifacts (Priority: P2)

As a contributor or reviewer, I want comment guidance for tests, scripts, configuration, sensitive information, and Spec Kit work, so that context is preserved safely and in the right artifact.

**Why this priority**: The standard must work across project types and the artifacts named in the issue, not only production code.

**Independent Test**: A reviewer can use the standard to assess comments in tests, scripts, configuration, and Spec Kit-managed changes.

**Acceptance Scenarios**:

1. **Given** a test, script, or configuration value that needs explanation, **When** it is reviewed, **Then** the standard describes appropriate context and prohibits sensitive information in comments and examples.
2. **Given** a Spec Kit-managed change, **When** a contributor records requirements or design rationale, **Then** the standard directs requirements and public contracts to feature specifications or contracts, rationale to plans or decision records, and nearby code comments to reference those sources where useful.

## Edge Cases

- Guidance must remain applicable when a project does not use .NET; XML documentation rules apply only to applicable .NET APIs.
- Comments and examples must not expose credentials, tokens, connection strings, personal information, or other sensitive values.
- A temporary workaround may lack a Jira issue; the guidance should allow another durable reference or explain what must be verified before removal.
- A Spec Kit project may keep requirements, contracts, and design rationale in separate feature artifacts; comments should not duplicate those artifacts unnecessarily.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The repository MUST publish the proposed cross-project-type comments guidance at `docs/standards/comments-guidelines.md`.
- **FR-002**: The standard MUST explain when comments add context that names, types, and control flow do not communicate, and how to place comments close to the relevant code.
- **FR-003**: The standard MUST explain useful API contract documentation, including input constraints, return values, errors, and side effects, and MUST scope XML documentation guidance to .NET.
- **FR-004**: The standard MUST explain how to make TODOs and workarounds traceable, including the observed constraint, a relevant reference where available, and follow-up or removal verification.
- **FR-005**: The standard MUST address reviewing, updating, or removing stale comments, temporary debugging notes, and obsolete commented-out code.
- **FR-006**: The standard MUST cover comments in tests, scripts, configuration, and examples, including useful context for unusual setup, environment assumptions, values, and operational constraints.
- **FR-007**: The standard MUST prohibit sensitive values, including credentials, tokens, connection strings, and personal information, in comments and examples.
- **FR-008**: The standard MUST explain that Spec Kit requirements and public contracts belong in relevant specifications or contracts, design rationale belongs in plans or decision records, and code comments may reference those sources where useful.
- **FR-009**: The standards index and `docs/standards/documentation-ai.md` MUST link to the new standard, and each reference MUST resolve to the intended repository document.
- **FR-010**: The standard and its links MUST remain consistent with the applicable Onyx constitution and documentation guidance.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The standard is present at the required repository path and is linked from both required guidance locations.
- **SC-002**: All eight content areas named in FR-002 through FR-008 are explicitly addressed in the published standard.
- **SC-003**: Every local link added or changed for this standard resolves to an existing intended repository document.
- **SC-004**: A reviewer can map each Jira acceptance criterion to one or more functional requirements and verify it against the documentation change.

## Assumptions

- The Jira issue's proposed standard text is the source of intended policy content; wording may be edited for clarity while preserving its requirements.
- The standard is cross-project-type guidance. Language-specific examples or requirements apply only where that language ecosystem supports them.
- Repository changes remain proposals until reviewed and merged to `main`, consistent with the Onyx Base Constitution.
- This phase specifies the documentation change; implementation and link checks occur in later workflow phases.
