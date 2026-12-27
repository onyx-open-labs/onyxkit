# Feature Specification: README Guidelines Standard

**Feature Branch**: `feat/OK-9-readme-guidelines-standard`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Publish a README standard that fits different project types. Help readers understand a repository, get started with accurate instructions, and find maintained engineering and support guidance. Link the standard from the standards index and documentation guidance, and use it alongside the documentation maintenance skill when assessing README impact."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create a useful project README (Priority: P1)

As a repository maintainer, I want a project type appropriate README standard, so that readers can understand a repository and complete its first supported use without following inaccurate or unsafe instructions.

**Why this priority**: Accurate onboarding is the main reader outcome and the core purpose of the standard.

**Independent Test**: A maintainer can use the standard to review a README for overview, first use, configuration, navigation, and applicable deployment and support guidance across a large project and a small library or script.

**Acceptance Scenarios**:

1. **Given** a reader unfamiliar with a repository, **When** they follow its documented first-use path, **Then** the README identifies relevant prerequisites, steps, commands, and expected result that match the repository's supported tools and paths.
2. **Given** a small library or script, **When** its README is assessed against the standard, **Then** the maintainer can keep it concise while covering the information applicable to that project.
3. **Given** a deployed project with established support guidance, **When** a reader needs operational or security information, **Then** the README points to the applicable deployment, ownership, security, and support guidance.

---

### User Story 2 - Navigate maintained project guidance (Priority: P2)

As a contributor, I want README links to lead to maintained instructions and feature artifacts, so that I can find authoritative detail without treating the README as the source for every procedure.

**Why this priority**: Clear navigation supports onboarding while keeping detailed guidance in its maintained home.

**Independent Test**: A reviewer can follow the local guidance links in the new standard and verify that a README can point to the configured agent instructions and Spec Kit artifacts without duplicating their contents.

**Acceptance Scenarios**:

1. **Given** an Onyx repository with configured agent instructions and Spec Kit artifacts, **When** the README explains contributor navigation, **Then** it points to the actual instruction file and relevant feature artifacts while remaining focused on onboarding and supported usage.
2. **Given** the standards index and documentation guidance, **When** a reader follows their README standard references, **Then** both links resolve to the intended repository standard.

## Edge Cases

- A project has no deployed component, CI checks, automated tests, or established support channel; only applicable guidance is required, and expected but unavailable checks are stated plainly.
- A first-use command depends on a particular working directory, shell, platform, permission, service, or environment value; the README identifies the relevant condition.
- A setup example needs credentials or other sensitive configuration; it uses placeholders and points to the approved configuration method without exposing sensitive values.
- A detailed procedure already has an authoritative home; the README provides a concise summary and a link instead of duplicating details that can drift.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The repository MUST publish a cross-project-type README standard at `docs/standards/readme-guidelines.md`.
- **FR-002**: The standard MUST explain that the root README helps readers understand what a repository provides, who uses it, and the problem it solves, with architecture or integration detail linked where useful.
- **FR-003**: The standard MUST cover prerequisites and a concise supported path to first use, including applicable setup steps, commands, expected results, and build, test, or run instructions; it MUST allow a short README for a small project.
- **FR-004**: The standard MUST cover user-facing configuration purpose, requirement status, relevant defaults, and approved setup for secrets, and MUST prohibit exposing sensitive configuration in prose, output samples, or copyable commands.
- **FR-005**: The standard MUST guide readers to relevant repository paths, maintained architecture, contribution, standards, and release guidance, and the actual instruction file for the configured agent integration.
- **FR-006**: For repositories with deployed components, the standard MUST direct readers to applicable deployment and promotion instructions, operational health guidance, ownership, support channels, and project-specific security guidance.
- **FR-007**: The standard MUST require checking README instructions against the current repository tree, manifests, supported scripts, and CI, including platform, shell, working directory, and permissions when relevant.
- **FR-008**: The standard MUST require checking changed paths and local links, including case, and verifying commands and examples when practical; delivery reporting MUST state verification limits and missing maintainer inputs.
- **FR-009**: The standard MUST describe how Spec Kit projects can link to relevant constitution, standards, and feature documentation while keeping requirements and acceptance criteria in specifications or contracts, implementation details in plans, and delivery work in tasks.
- **FR-010**: The standards index and `docs/standards/documentation-ai.md` MUST link to the new standard, and both references MUST resolve to that document.
- **FR-011**: README-impact assessment guidance MUST direct maintainers to use this standard alongside the `onyx-docs-maintenance` skill.
- **FR-012**: The standard and its references MUST remain consistent with the applicable Onyx constitution and documentation guidance.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The standard exists at the required path and is linked from both required guidance locations.
- **SC-002**: All nine content and maintenance areas in FR-002 through FR-009 and FR-011 are explicitly addressed by the standard.
- **SC-003**: 100% of local links added or changed for the standard resolve to their intended repository documents.
- **SC-004**: A reviewer can map each of the four Jira acceptance criteria to at least one functional requirement and verify it against the documentation change.

## Assumptions

- The proposed README standard in Jira is the source of intended policy content; wording may be clarified while preserving its requirements.
- Guidance applies across Onyx project types. Deployment, CI, tests, support channels, and other project capabilities are documented only when relevant.
- The README remains an onboarding and supported-usage entry point; maintained detailed procedures remain in their authoritative documents.
- Repository changes remain proposals until reviewed and merged to `main`, consistent with the Onyx Base Constitution.
- This phase specifies the documentation change; implementation and link checks occur in later workflow phases.
