# Feature Specification: OnyxKit PowerShell Bootstrapper

**Source**: https://onyxdigital.atlassian.net/browse/OK-13

**Feature Branch**: `feat/OK-13-create-powershell-script`

**Created**: 2026-12-28

**Status**: Draft

## User Scenarios & Testing

### User Story 1 - Initialise a repository (Priority: P1)

An Onyx project maintainer installs the shared OnyxKit assets in an existing local Git repository so the project can use the shared skills, Spec Kit resources, and commands.

**Why this priority**: Initialisation is the first-use path and is required before an installation can be updated.

**Independent Test**: Run initialisation against an existing writable Git repository and verify that the documented assets are installed from one resolved source revision, the revision is reported, and unrelated repository content and Git metadata remain unchanged.

**Acceptance Scenarios**:

1. **Given** an existing writable Git repository and an available valid OnyxKit source, **When** the maintainer chooses Initialise, **Then** the documented payload is installed from one resolved `main` revision and that revision is reported.
2. **Given** no action switch and an interactive session, **When** the maintainer selects Initialise, **Then** the same initialisation behavior as the unattended initialisation action runs.
3. **Given** an existing repository with unrelated files, **When** initialisation succeeds, **Then** only required OnyxKit asset paths are created or populated and the unrelated files and Git metadata are preserved.

### User Story 2 - Update an existing installation (Priority: P1)

An Onyx project maintainer refreshes managed OnyxKit assets while preserving project files and local customisations.

**Why this priority**: Existing projects need a safe way to receive shared asset updates without losing local work.

**Independent Test**: Update a repository with an existing OnyxKit installation and verify that managed assets reflect one resolved source revision, the revision is reported, and customisations and unrelated files remain intact.

**Acceptance Scenarios**:

1. **Given** a repository with an existing OnyxKit installation and an available valid source, **When** the maintainer chooses Update, **Then** managed assets are refreshed from one resolved `main` revision and that revision is reported.
2. **Given** no action switch and an interactive session, **When** the maintainer selects Update, **Then** the same update behavior as the unattended update action runs.
3. **Given** a repository without an existing OnyxKit installation, **When** the maintainer requests Update, **Then** the tool reports that initialisation is required and makes no changes.
4. **Given** a repeat update with an identical payload, **When** the update completes, **Then** it makes no duplicate copies or unnecessary changes.
5. **Given** an update source has changed and one installed asset has a local edit, **When** the maintainer requests Update, **Then** unchanged managed assets are refreshed, the local edit is preserved, and the conflict is reported before writes.

### User Story 3 - Choose or cancel an action (Priority: P2)

An Onyx project maintainer can choose Initialise or Update interactively, or cancel before any repository changes occur.

**Why this priority**: The prompt makes the script usable for both first-time and returning maintainers while preserving a safe exit.

**Independent Test**: Exercise both interactive choices and cancellation, then compare each selected action with its switch-driven behavior and confirm cancellation leaves the target unchanged.

**Acceptance Scenarios**:

1. **Given** neither action switch is supplied and an interactive session is available, **When** the prompt is shown, **Then** the maintainer can choose Initialise, Update, or Cancel.
2. **Given** the action prompt is shown, **When** the maintainer cancels, **Then** the target repository is unchanged.
3. **Given** either action switch is supplied, **When** the script starts with redirected input, **Then** it runs the requested action without selection or confirmation prompts.
4. **Given** both action switches are supplied, **When** the script starts, **Then** it returns an actionable error before changing the target.

## Edge Cases

- The target path is missing, is not a Git repository, or is not writable.
- The preferred source branch is unavailable and the fallback branch must be considered.
- The source cannot be reached, the required payload is absent, or payload validation fails.
- A managed destination file conflicts with an existing project file or local customisation.
- A write fails after some files have been installed; rollback may itself fail.
- The source changes while retrieval is in progress; one resolved revision must remain the basis for the complete operation.
- The action prompt receives invalid input or input ends before a choice is made.
- An installation is already identical to the source payload.
- A target contains links or other filesystem entries that could redirect writes outside the repository.

## Requirements

### Functional Requirements

- **FR-001**: The script MUST retain the reference script's header, welcome/banner, opt-in JSON and text logging switches, and session lifecycle and failure handling, with help, prompt, and completion messages describing OnyxKit initialisation and updates.
- **FR-002**: The script MUST provide dedicated initialisation and update actions and MUST NOT create generic repository-folder scaffolding or the generated repository-structure guide.
- **FR-003**: With no action switch, the script MUST offer Initialise, Update, and Cancel; choosing an action MUST use the same behavior as its corresponding unattended switch.
- **FR-004**: The script MUST accept `-Init` and `-Update` to perform the selected action without selection or confirmation prompts, including when input is redirected.
- **FR-005**: The script MUST reject simultaneous `-Init` and `-Update` with an actionable error before changing the target.
- **FR-006**: Initialisation MUST require an existing writable local Git repository and install the documented OnyxKit payload into that repository, creating only directories required by the payload.
- **FR-007**: The payload definition MUST name the source paths and corresponding destination paths for shared skills, Spec Kit assets, commands, and each supporting asset those items require.
- **FR-008**: Each successful install or update MUST use one resolved source revision and report the revision installed. The source is `onyx-open-labs/onyxkit` on `main`, with `develop` considered only as a fallback when `main` cannot be resolved.
- **FR-009**: Update MUST refresh managed OnyxKit assets while preserving local customisations and unrelated project files; if no existing OnyxKit installation is present, it MUST report that initialisation is required without changing the target.
- **FR-010**: Before writing, the script MUST identify destination conflicts, including local edits to previously managed files and existing files at initialisation destinations, and report all conflicts without overwriting them. It MUST leave unrelated files and Git metadata unchanged.
- **FR-011**: Repeating an action with an identical payload MUST NOT create duplicate copies or unnecessary changes.
- **FR-012**: A missing or invalid target, unavailable source, missing payload, validation failure, or write failure MUST produce an actionable failure and MUST NOT report success. Failed retrieval or validation MUST leave the target untouched. A write failure MUST roll back changes made by the run or report exactly what remains and how to recover.
- **FR-013**: The script MUST retain compatibility with the reference script's PowerShell 5.1 baseline.
- **FR-014**: Verification MUST cover both interactive actions, cancellation, unattended initialisation and update with redirected input, mutually exclusive switches, repeat runs, file conflicts, and source and write failures.

### Key Entities

- **Target repository**: The existing local Git repository receiving shared assets; includes its existing files, local customisations, and Git metadata.
- **OnyxKit payload**: The source files designated for installation, their destination paths, and any supporting assets required for them to function.
- **Resolved source revision**: The single repository revision used for one complete initialisation or update and reported to the maintainer.
- **Managed asset**: An installed payload file that an update may refresh when it has no local conflict.
- **Installation record**: The previously installed revision and managed-file state used to distinguish normal source updates from local edits.
- **Conflict**: An existing destination file that would overwrite project content or a local edit and therefore requires reporting before writes.

## Success Criteria

### Measurable Outcomes

- **SC-001**: All specified interactive and unattended action scenarios complete with the expected action and no unexpected prompt.
- **SC-002**: A successful operation reports exactly one source revision, and every installed payload file comes from that revision.
- **SC-003**: Cancellation, rejected switches, failed source retrieval, and failed payload validation result in zero target repository changes.
- **SC-004**: Across repeat-run and conflict scenarios, zero unrelated files, local customisations, or Git metadata are overwritten or removed, while every unchanged managed asset is refreshed from the selected revision.
- **SC-005**: Every injected write failure either leaves the target restored to its pre-run state or reports each remaining change and a recovery action.
- **SC-006**: Every specified verification scenario passes on the reference script's supported PowerShell baseline.

## Non-goals

- Creating or modifying a Git repository, changing its branch, or changing its Git metadata.
- Installing project-specific application code or generating a repository folder structure.
- Updating OnyxKit source files outside the documented managed payload.

## Change-level rules

- Preserve the reference script's observable session lifecycle, failure behavior, and opt-in logging while adapting user-facing text and action handling for OnyxKit.
- Preserve local customisations and unrelated repository content; never overwrite a reported conflict.
- Keep the source selection and reported revision consistent across a single operation.

## Verification plan

1. Run each interactive choice and cancellation against an isolated temporary Git repository and compare the chosen action with its switch-driven equivalent.
2. Run `-Init`, `-Update`, and both switches with redirected input; verify prompts, errors, and target changes.
3. Verify source selection, payload completeness, revision consistency, repeated identical runs, pre-write conflict reporting, and preservation of unrelated files and Git metadata.
4. Inject source, validation, and write failures; verify no changes before writes and rollback or actionable recovery reporting after a partial write.
5. Run the complete verification set using the reference script's supported PowerShell baseline.

## Assumptions

- The target is the current local Git repository, and initialisation and update operate only within its root.
- The source payload is selected from one revision of `onyx-open-labs/onyxkit`; `develop` is a fallback only if `main` cannot be resolved, and the selected branch/revision is reported accurately.
- “Managed assets” means only the paths explicitly documented in the payload mapping. Files outside those paths are unrelated and remain untouched.
- Existing installation state distinguishes source changes from local edits. During update, unchanged managed files can refresh, while locally modified files are reported and preserved. If an existing installation has no usable prior state, differing files at managed destinations are treated as conflicts and are preserved for review.
- If `main` is available but its payload is invalid or incomplete, the operation fails without switching to `develop` or modifying the target.
- The payload paths listed below are the shared assets intended for installation; the Plan may refine how they are retrieved and checked but must preserve these source-to-destination mappings unless it documents a requirement-driven correction.

## Verbatim Constraints

- Reference script: `Start-SolutionBootstrapper.ps1`
- Target source repository: `onyx-open-labs/onyxkit`
- Preferred source branch: `main`
- Fallback source branch: `develop`
- Action switches: `-Init`, `-Update`
- PowerShell compatibility baseline: `5.1`
- Payload categories requiring documented source and destination paths: skills, specs, commands, and their supporting assets.

| Payload purpose | Source path in `onyx-open-labs/onyxkit` | Destination path in target repository |
|---|---|---|
| Shared agent skills and command definitions | `.agents/skills/` | `.agents/skills/` |
| Shared Spec Kit configuration, templates, extensions, scripts, integrations, and workflows | `.specify/` | `.specify/` |
| Shared constitution workflow specification and its supporting guide | `specs/001-onyx-constitution/` | `specs/001-onyx-constitution/` |
| Shared engineering standards and constitution | `docs/standards/` and `docs/constitution/constitution.md` | `docs/standards/` and `docs/constitution/constitution.md` |
| Codex repository configuration required by installed commands | `.codex/config.toml` | `.codex/config.toml` |

The payload mapping names only these shared assets; unrelated OnyxKit project files are not part of the installation payload.
