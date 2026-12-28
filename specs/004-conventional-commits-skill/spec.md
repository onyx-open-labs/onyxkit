# Feature Specification: Conventional Commits Skill

**Source**: https://onyxdigital.atlassian.net/browse/OK-2

## User Scenarios & Testing

### User Story 1 - Use consistent commit messages (Priority: P1)

An Onyxkit contributor asks the agent to draft, review, or write a regular or squash commit message. The guidance helps the agent identify the purpose of the change and communicate any compatibility impact.

**Why this priority**: Contributors need a readable, consistent commit history.

**Independent Test**: Locate the skill through repository skill discovery and use its guidance to check regular and squash commit message examples.

**Acceptance Scenarios**:

1. **Given** a contributor requests a regular or squash commit message, **when** the agent drafts, reviews, or writes it, **then** the skill applies Conventional Commits by default and honors explicit user or repository message requirements.
2. **Given** a change with or without a useful scope, **when** the agent formats its message, **then** the subject conveys the change type and summary, includes a scope when useful, and uses blank lines to separate any body and footers.
3. **Given** a breaking change, **when** the agent prepares the message, **then** it uses a supported breaking-change marker and describes the impact and any action users need to take.

## Edge Cases

- A scope that adds no context is omitted.
- Repository-specific types may apply to changes other than features or fixes.
- An explicit message format can override the default even for a squash commit.

## Requirements

### Functional Requirements

- **FR-001**: Onyxkit MUST provide a discoverable skill with the exact name and description listed under Verbatim Constraints.
- **FR-002**: The skill MUST default to Conventional Commits for drafting, reviewing, or writing regular and squash commit messages while honoring explicit user or repository requirements.
- **FR-003**: The skill MUST explain subject structure, optional scope, type selection, and blank-line separation of subjects, bodies, and footers.
- **FR-004**: The skill MUST explain both breaking-change markers and call for the impact and any action users need to take.

## Success Criteria

### Measurable Outcomes

- **SC-001**: The skill is discoverable with the exact name and description from the issue.
- **SC-002**: All three acceptance scenarios can be verified using the published skill guidance.

## Non-goals

- Automated commit message enforcement.

## Change-level rules

- The change uses the repository's existing skill discovery convention.

## Verification plan

- Check the public skill file and its frontmatter.
- Compare the guidance with the acceptance scenarios, including regular and squash messages, explicit format overrides, and both breaking-change markers.

## Assumptions

- The proposed Jira text is the content baseline.

## Verbatim Constraints

- `onyx-conventional-commits`
- `Apply Conventional Commits when drafting, reviewing, or writing Git commit messages, including squash commit messages.`
- `type(scope): summary`
- `!`
- `BREAKING CHANGE: <description>`

## Approach

- Add `.agents/skills/onyx-conventional-commits/SKILL.md` using the existing repository skill layout and the wording in OK-2.
- Verify discovery metadata and the guidance directly through the public skill file. The change requires no dependencies.
