# Feature Specification: Clean Code Standard

**Feature Branch**: `feat/OK-6-clean-code-standard`

**Created**: 2026-12-27

**Status**: Draft

**Input**: Jira OK-6, “clean-code standard”

**Source**: https://onyxdigital.atlassian.net/browse/OK-6

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Apply shared coding guidance (Priority: P1)

An Onyx contributor or AI assistant consults the coding standard while changing, refactoring, or reviewing code, tests, scripts, tooling, or examples and can apply consistent guidance across project types.

**Why this priority**: A clear shared baseline helps contributors make focused changes that fit each repository’s adopted architecture and tooling.

**Independent Test**: Read the coding topic and walk through a small behavioural change and a refactor in a repository with a documented stack.

**Acceptance Scenarios**:

1. **Given** a contributor is making a change, **when** they consult the coding topic, **then** they can identify guidance for cohesive responsibilities, intent-revealing names, explicit dependencies and side effects, and proportionate abstractions.
2. **Given** a change crosses an input or state boundary or includes absent values, errors, or asynchronous work, **when** the contributor consults the topic, **then** they can identify applicable guidance for validation, contracts, failure behaviour, and async work.
3. **Given** the consuming repository uses a language-specific example’s stack, **when** a contributor reads that example, **then** its language and applicability are clear; examples for other stacks are not presented as universal requirements.

---

### User Story 2 - Make focused, compatible changes (Priority: P2)

A contributor uses the standard to change or refactor code while preserving existing observable behaviour unless a contract change is intended.

**Why this priority**: Focused change and compatibility guidance helps teams avoid accidental regressions and makes intentional changes reviewable.

**Independent Test**: Walk through a refactor that should preserve behaviour and a separately identified public contract change.

**Acceptance Scenarios**:

1. **Given** a refactor is proposed, **when** a contributor follows the standard, **then** they preserve observable behaviour and keep unrelated changes out of scope.
2. **Given** a public contract or persisted-data change is intended, **when** a contributor follows the standard, **then** they assess compatibility and update affected tests, documentation, and migration guidance as applicable.
3. **Given** behaviour changes, **when** a contributor plans verification, **then** the guidance directs them to behaviour-focused deterministic tests, a regression test for a defect when practical, and an explanation with alternative evidence when automation is impractical.

---

### User Story 3 - Find the standard and related guidance (Priority: P3)

A contributor starts from the adopted standards index or Onyx standards skill and reaches the coding topic and any relevant specialist guidance.

**Why this priority**: Discoverable links let contributors use the coding baseline alongside applicable architecture, testing, logging, error handling, security, and compatibility guidance.

**Independent Test**: Follow the coding topic links from the standards index and skill, then check the relevant specialist references in the target repository.

**Acceptance Scenarios**:

1. **Given** the standards index and Onyx standards skill are available, **when** a contributor selects coding guidance, **then** the links resolve to `docs/standards/coding.md`.
2. **Given** a coding change touches specialist concerns, **when** a contributor follows the coding topic, **then** relevant links to available specialist guidance resolve in the repository.
3. **Given** the change is managed through Spec Kit, **when** a contributor uses the standard, **then** they can identify `spec.md` as the place for requirements and acceptance criteria, `plan.md` for design boundaries and standards decisions, and `tasks.md` for implementation and verification work.

### Edge Cases

- A consuming project uses a language or capability not shown in an example; the general guidance remains applicable and stack-specific advice is limited to its stated context.
- The repository lacks a specialist topic or an approved verification command; contributors identify the unavailable resource and report the resulting verification limit.
- A proposed public contract or persistent-data change has compatibility or migration consequences; these are assessed and documented where applicable.
- A check cannot run or automation is impractical; the contributor reports the reason and the alternative evidence available.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The coding standard MUST be published at `docs/standards/coding.md`, be listed in `docs/standards/README.md`, and be reachable through the Onyx standards skill when that skill is available.
- **FR-002**: The standard MUST apply to readable, maintainable code in production code, tests, scripts, tooling, and examples across Onyx project types, and MUST direct contributors to the consuming project’s supported language, tooling, architecture, instructions, constitution where present, and adopted standards.
- **FR-003**: The standard MUST give guidance for cohesive responsibilities, intent-revealing names, explicit dependencies and side effects, proportionate abstractions, input validation, and explicit handling of required values, absence, errors, and asynchronous work.
- **FR-004**: Language-specific examples MUST be labelled and limited to projects using the relevant stack. The standard MUST distinguish shared guidance from stack-specific conventions.
- **FR-005**: Change guidance MUST direct contributors to preserve observable behaviour during refactoring, assess compatibility when an intended public contract or persistent-data change is made, keep changes focused, and update affected tests, documentation, and migration guidance as applicable.
- **FR-006**: Verification guidance MUST promote deterministic, behaviour-focused tests, regression tests for defects when practical, and accurate reporting of checks that passed, failed, were blocked, or were omitted, including alternative evidence when automation is impractical.
- **FR-007**: For Spec Kit projects, the standard MUST identify `spec.md` for intended behaviour and acceptance criteria, `plan.md` for design boundaries and relevant standards decisions, and `tasks.md` for implementation and verification work.
- **FR-008**: The standard MUST link to relevant available specialist guidance for architecture, testing, logging, error handling, security, and compatibility. All links in the standard and its index/skill entry points MUST resolve in the target repository.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 8 functional requirements are represented in the published coding topic and can be mapped to an observable section or link.
- **SC-002**: 100% of links from the standards index and Onyx standards skill to the coding topic resolve in the target repository.
- **SC-003**: Walkthroughs for a focused refactor, an intended contract change, and a change with a blocked check identify the expected behaviour, applicable change guidance, and actual verification evidence without relying on implementation details.
- **SC-004**: In a Spec Kit walkthrough, contributors correctly identify all three artifacts and their respective responsibilities: `spec.md`, `plan.md`, and `tasks.md`.
- **SC-005**: Reviewers can distinguish shared requirements from recommendations and language-specific examples throughout the standard.

## Assumptions

- The existing abbreviated `docs/standards/coding.md` is the starting point and will be substantively expanded to meet OK-6.
- The standards index, Onyx standards skill, constitution, and specialist topic pages are the authority and integration context; this feature updates coding guidance and any references needed for its discoverability, not unrelated topics.
- Shared mandatory guidance derives from the adopted Onyx Base Constitution. Practices beyond those obligations are presented as recommendations or examples rather than new universal policy.
- Stack-specific details, project commands, and operational targets remain governed by the consuming repository’s supported tooling and documented decisions.

## Non-goals

- Changing the Onyx Base Constitution or introducing new universal governance requirements.
- Rewriting specialist standards outside the coding topic or changing project-specific tooling and architecture.
- Implementing product/runtime behaviour.
