# Feature Specification: Bootstrapper Constitution Setup

**Feature Branch**: `feat/OK-16-bootstrapper-constitution-setup`

**Created**: 2026-12-29

**Status**: Draft

**Input**: Jira OK-16 — Set up OnyxKit.Constitution through the OnyxKit bootstrapper

## User Scenarios & Testing

### User Story 1 - Install constitution workflow assets (Priority: P1)

After standard Spec Kit initialization, a project maintainer runs the OnyxKit bootstrapper once to install the OnyxKit constitution workflow assets into the project. They no longer need to run the separate constitution initializer.

**Why this priority**: The bootstrapper is the single OnyxKit setup entry point requested by this issue; without the required workflow assets, maintainers cannot use the constitution workflow.

**Independent Test**: In a freshly initialized Spec Kit project, run the documented bootstrapper initialization action and confirm that the constitution skill, its publishing script, the shared Onyx Base Constitution, and the Onyx-specific constitution template override are available.

**Acceptance Scenarios**:

1. **Given** a project with standard Spec Kit initialization and no OnyxKit constitution assets, **When** the maintainer runs `Start-OnyxKitBootstrapper.ps1 -Init`, **Then** all four required constitution workflow assets are installed.
2. **Given** the bootstrapper has installed the required assets, **When** the maintainer completes setup, **Then** they do not need to run `Initialize-OnyxKit.ps1` to make the constitution workflow available.

---

### User Story 2 - Invoke constitution setup only when requested (Priority: P2)

A maintainer can choose whether to create or amend the project's live constitution after bootstrap. Installing the workflow must not itself change the live constitution or start the constitution workflow.

**Why this priority**: Governance content must remain under the maintainer's explicit control while the reusable workflow is made available.

**Independent Test**: Record the live constitution before bootstrap, run the bootstrapper, and confirm the file is unchanged and no constitution workflow has run. Then invoke the installed workflow manually and confirm it is available for the maintainer's request.

**Acceptance Scenarios**:

1. **Given** a project has an existing live constitution, **When** the maintainer bootstraps OnyxKit, **Then** the live constitution remains unchanged.
2. **Given** bootstrap has completed, **When** the maintainer has not manually invoked the constitution workflow, **Then** no constitution creation or amendment has occurred.
3. **Given** the workflow assets are installed, **When** the maintainer invokes `onyx.constitution` or explicitly selects `$onyxkit-constitution`, **Then** the installed OnyxKit constitution workflow is available to run.

---

### User Story 3 - Follow the supported setup instructions (Priority: P3)

A maintainer follows the README from standard Spec Kit initialization through one OnyxKit bootstrapper invocation, with the optional manual constitution workflow clearly shown.

**Why this priority**: Clear, accurate setup instructions let a new maintainer complete the requested flow without guessing at setup commands or triggering governance changes unintentionally.

**Independent Test**: Follow the README in a freshly initialized Spec Kit project and verify that its bootstrapper command installs the workflow and its optional manual invocation is supported by the installed skill.

**Acceptance Scenarios**:

1. **Given** a maintainer is following the README, **When** they perform setup, **Then** the documented order is standard Spec Kit initialization, one OnyxKit bootstrapper invocation, and an optional manual constitution workflow invocation.
2. **Given** a maintainer follows the documented flow in a fresh Spec Kit project, **When** they check the project after bootstrap, **Then** the constitution workflow can be invoked manually and the live constitution has not been changed by bootstrap.

## Edge Cases

- A project already has a live constitution when bootstrap runs; the file must remain unchanged.
- A project has standard Spec Kit initialization but is missing one or more OnyxKit constitution workflow assets; the bootstrapper must make the complete required set available.
- A maintainer skips the optional constitution invocation; setup still completes without creating or amending a live constitution.
- A maintainer follows the README in a freshly initialized Spec Kit project; the documented commands and manual invocation must match the installed workflow.

## Requirements

### Functional Requirements

- **FR-001**: Running `Start-OnyxKitBootstrapper.ps1 -Init` in a standard Spec Kit project MUST install the OnyxKit constitution skill, its publishing script, the shared Onyx Base Constitution, and the Onyx-specific constitution template override.
- **FR-002**: The documented bootstrapper setup MUST allow maintainers to omit `Initialize-OnyxKit.ps1`.
- **FR-003**: Bootstrapping MUST leave the project's live constitution unchanged.
- **FR-004**: Bootstrapping MUST NOT automatically create, amend, or otherwise run the constitution workflow; the maintainer must invoke it manually.
- **FR-005**: Standard Spec Kit initialization MUST remain responsible for installing core Spec Kit files, consistent with OK-15.
- **FR-006**: The README MUST document standard Spec Kit initialization, one OnyxKit bootstrapper invocation, and the optional manual constitution step.
- **FR-007**: The README's manual constitution invocation MUST match an invocation supported by the installed OnyxKit constitution skill.
- **FR-008**: The documented flow MUST be verifiable in a freshly initialized Spec Kit project, including manual availability of the constitution workflow after bootstrap.

### Key Entities

- **OnyxKit constitution workflow assets**: The skill, publishing script, shared base constitution, and Onyx-specific constitution template override installed for maintainers to invoke.
- **Project live constitution**: The project's current governance document, which bootstrap must preserve until a maintainer manually invokes the workflow.

## Success Criteria

### Measurable Outcomes

- **SC-001**: In a fresh Spec Kit project, one `Start-OnyxKitBootstrapper.ps1 -Init` invocation makes all four required OnyxKit constitution workflow assets available.
- **SC-002**: In setup verification, 100% of observed bootstrap runs leave the live constitution byte-for-byte unchanged and do not run the constitution workflow automatically.
- **SC-003**: A maintainer can follow the README's documented sequence from standard Spec Kit initialization to manual invocation without requiring `Initialize-OnyxKit.ps1` or an undocumented setup step.
- **SC-004**: After bootstrap in a fresh Spec Kit project, the documented manual constitution invocation is accepted by the installed skill.

## Assumptions

- The target project has completed standard Spec Kit initialization before OnyxKit bootstrap, as required by OK-15.
- `Start-OnyxKitBootstrapper.ps1 -Init` is the intended single OnyxKit setup invocation named by the Jira acceptance criteria.
- The installed constitution skill supports both `onyx.constitution` and `$onyxkit-constitution` as documented in `.agents/skills/onyxkit-constitution/SKILL.md`.
- “Live constitution” means the target project's `.specify/memory/constitution.md`.
- Fresh-project verification uses the Spec Kit version and Codex integration supported by this repository's setup guidance.
