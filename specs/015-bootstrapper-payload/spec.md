# Specification: Restrict OnyxKit Bootstrapper Payload

**Source**: [OK-15](https://onyxdigital.atlassian.net/browse/OK-15)

**Feature Branch**: `feat/OK-15-bootstrapper-payload`

**Created**: 2026-12-28

**Status**: Draft

**Input**: User description: "OnyxKit bootstrapper copies files outside the OnyxKit payload"

## User Scenarios & Testing

### User Story 1 - Initialise a project with the OnyxKit payload (Priority: P1)

As a project maintainer, I want to initialise OnyxKit in a clean Git repository and receive only the maintained Onyx and OnyxKit skills, documentation, and standards, so unrelated files from the source repository do not become part of my project.

**Why this priority**: Initialisation is the primary way a new project receives the shared OnyxKit content.

**Independent Test**: Run initialisation against a clean test repository, then compare every added path with the maintained OnyxKit payload and confirm unrelated source paths are absent.

**Acceptance Scenarios**:

1. **Given** a clean target Git repository, **When** the maintainer runs `Start-OnyxKitBootstrapper.ps1 -Init`, **Then** only maintained Onyx and OnyxKit skills, documentation, and standards are added.
2. **Given** a clean target Git repository, **When** initialisation completes, **Then** unrelated source repository files and standard Spec Kit assets are not copied by the OnyxKit bootstrapper.

### User Story 2 - Update OnyxKit without disturbing Spec Kit (Priority: P1)

As a project maintainer with an existing standard Spec Kit installation, I want to update OnyxKit content while keeping Spec Kit assets intact, so the two installations can be maintained independently.

**Why this priority**: Updates must not replace or remove the existing project tooling while refreshing shared OnyxKit content.

**Independent Test**: Prepare a target with standard Spec Kit assets and an existing OnyxKit payload, run update, then verify the Spec Kit assets are unchanged and unrelated source paths were not added.

**Acceptance Scenarios**:

1. **Given** a target with a standard Spec Kit installation and an OnyxKit payload, **When** the maintainer runs `Start-OnyxKitBootstrapper.ps1 -Update`, **Then** eligible OnyxKit content is updated and all pre-existing Spec Kit files remain unchanged.
2. **Given** a target with a standard Spec Kit installation, **When** an update would encounter a destination occupied by a Spec Kit file, **Then** the bootstrapper leaves that file unchanged.
3. **Given** a target with unrelated project content, **When** the maintainer updates OnyxKit, **Then** unrelated project files remain unchanged.

## Edge Cases

- The source repository contains files outside the maintained Onyx and OnyxKit payload.
- A target already contains standard Spec Kit files at paths also present in the source repository.
- A clean target has no Spec Kit installation; the bootstrapper must not install Spec Kit base assets.
- An update runs when the target has local or unrelated files alongside the OnyxKit payload.
- A payload path is missing from the source; the operation must not treat unrelated repository contents as a replacement payload.

## Requirements

### Functional Requirements

- **FR-001**: Both `-Init` and `-Update` MUST install only the curated `onyxkit-*` skills, `docs/constitution/constitution.md`, and `docs/standards/onyxkit/`, and write the installation record under `.onyxkit/`. Spec Kit Companion skills and extension files MUST be excluded.
- **FR-002**: The bootstrapper MUST exclude unrelated source repository files from both initialisation and update.
- **FR-003**: The bootstrapper MUST NOT install, replace, or remove standard Spec Kit base skills, scripts, templates, or configuration; standard Spec Kit initialisation supplies those assets.
- **FR-004**: The bootstrapper MUST leave pre-existing standard Spec Kit files unchanged during initialisation and update.
- **FR-005**: The bootstrapper MUST preserve unrelated target project files during initialisation and update.
- **FR-006**: The bootstrapper MUST report success only when the eligible payload has been applied without changing excluded source content or protected target content.
- **FR-007**: Verification MUST cover the files installed into a clean target and confirm an update preserves a pre-existing standard Spec Kit installation.

## Success Criteria

### Measurable Outcomes

- **SC-001**: In a clean target, 100% of files added by initialisation belong to the maintained Onyx and OnyxKit skills, documentation, or standards payload.
- **SC-002**: In both initialisation and update, zero unrelated source repository files are copied to the target.
- **SC-003**: Across update verification, 100% of pre-existing standard Spec Kit files retain their original contents and paths.
- **SC-004**: Across initialisation and update verification, zero unrelated target project files are modified or removed.

## Non-goals

- Installing or updating standard Spec Kit assets; that remains the responsibility of standard Spec Kit initialisation.
- Changing the contents or behavior of the OnyxKit skills, documentation, or standards themselves.
- Copying application source, tests, deployment assets, or other unrelated repository content.

## Change-level rules

- Keep the OnyxKit bootstrapper's payload limited to maintained Onyx and OnyxKit skills, documentation, and standards.
- Treat standard Spec Kit files already present in a target as protected content.
- Apply the same payload boundary to initialisation and update.

## Verification plan

1. Initialise a clean test Git repository and inventory all added files.
2. Confirm every added file belongs to the maintained Onyx and OnyxKit skills, documentation, or standards payload, and confirm unrelated source files are absent.
3. Prepare a target with a standard Spec Kit installation and an OnyxKit payload, record the Spec Kit file paths and contents, and run update.
4. Confirm the eligible OnyxKit payload is updated while all recorded Spec Kit files and unrelated project files remain unchanged.

## Assumptions

- The maintained Onyx and OnyxKit payload is the project-curated set of skills, documentation, and standards; repository presence alone does not make a file eligible for copying.
- Existing standard Spec Kit assets belong to the target project and are never managed by the OnyxKit bootstrapper.
- `-Init` and `-Update` retain their existing user-facing action meanings.

## Verbatim Constraints

- CLI flags: `-Init`, `-Update`
- Bootstrapper path: `Start-OnyxKitBootstrapper.ps1`
