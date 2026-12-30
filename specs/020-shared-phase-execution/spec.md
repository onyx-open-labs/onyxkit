# Feature Specification: Shared Phase Execution Foundation

**Source**: https://onyxdigital.atlassian.net/browse/OK-28

**Feature Branch**: `task/OK-28-implement-shared-onyxkit-build-context-and-phase-execution-framework`

**Created**: 2026-12-29

**Status**: Draft

**Input**: Jira OK-28 and approved sections of `docs/design/onyxkit-phase-workflow-specification.md`.

## User Scenarios & Testing

### User Story 1 - Resume one verified work context (Priority: P1)

An engineer invokes a standalone stage or resumes Build after an interruption. The workflow identifies the same Jira issue, repository, branch, base and active artefacts, and makes the next unfinished operation clear. If the current state conflicts with recorded context, it stops before changing files or services.

**Why this priority**: Every stage must act on the intended work and recover safely across sessions.

**Independent Test**: Exercise first use, resume, conflicting issue/repository/branch/artefact fixtures, dirty StartBuild, verified phase outputs carried forward, unexplained worktree changes, and concurrent writers against isolated context records.

**Acceptance Scenarios**:

1. **Given** one verified issue, repository and branch association, **When** an engineer starts another stage in a later session, **Then** the same association and first unfinished operation are recovered.
2. **Given** an explicit issue or observed repository, branch, base or artefact that conflicts with saved context, **When** a mutating stage is requested, **Then** the workflow identifies the mismatch and performs no mutation.
3. **Given** StartBuild is requested with a dirty worktree, or a later phase encounters changes that cannot be reconciled with verified phase outputs and recorded artefacts, or another writer is active for the same context, **When** the stage is preflighted, **Then** StartBuild or the conflicting phase is blocked without switching, overwriting or starting concurrent mutation; verified outputs from completed phases remain available for later stages.

### User Story 2 - Run a phase with a reliable handover (Priority: P1)

An engineer runs one stage or proceeds through Build. The workflow checks stage prerequisites, delegates the work to a fresh configured phase agent, validates its result, and records a clear outcome and next action. An unavailable model or unmet prerequisite is surfaced before the stage changes work.

**Why this priority**: Standalone stages and Build must share phase behavior and controls.

**Independent Test**: Use fixtures for valid and missing prerequisites, supported and unsupported model choices, each terminal outcome, and each mandatory Specify hook.

**Acceptance Scenarios**:

1. **Given** verified context, prerequisites and a supported configured route, **When** a phase runs, **Then** one fresh agent receives the issue, repository, branch, artefacts, decisions, constraints and pass criteria, and its result is validated.
2. **Given** the requested model or effort is unavailable, **When** the phase is preflighted, **Then** execution pauses for approval of a supported alternative and records requested and actual routing evidence.
3. **Given** a phase result, **When** the handover is recorded, **Then** it is classified as `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, or `SKIPPED` only when explicitly permitted, with evidence and a next action.
4. **Given** a phase has applicable installed hooks, **When** the phase executes, **Then** mandatory hooks run in order and their observed outcomes are retained.

### User Story 3 - Recover safely from interruption or changed evidence (Priority: P1)

An engineer resumes after a process stops during a file update, approval gate or external operation. The workflow reconciles what actually happened, preserves confirmed effects, and repeats only an operation that is verified incomplete. Evidence depending on changed artefacts or approvals is no longer treated as current.

**Why this priority**: Recovery must not duplicate external actions or rely on stale review evidence.

**Independent Test**: Interrupt representative atomic updates and external operations before and after confirmation, then resume with unchanged and changed inputs.

**Acceptance Scenarios**:

1. **Given** an interrupted local state update, **When** another session reads the context, **Then** it observes either the prior complete version or the new complete version, never a partial record.
2. **Given** an external effect is confirmed before interruption, **When** the phase resumes, **Then** the effect remains recorded and is not replayed.
3. **Given** an artifact or approval changes after evidence was recorded, **When** the workflow evaluates dependent evidence, **Then** affected evidence is invalidated and must be rechecked before use.

### User Story 4 - Integrate shared stages without losing existing behavior (Priority: P2)

An engineer uses the existing Build workflow or Companion-enabled Spec Kit commands after the shared foundation is introduced. Existing invocation behavior and mandatory hooks continue to work, while independently callable stages can use the same context, handover and outcome contracts.

**Why this priority**: The foundation is valuable only if existing Build and Companion users can adopt it safely.

**Independent Test**: Run contract fixtures through existing Build entry points and mandatory Companion hooks, then compare observed sequencing and hook records.

**Acceptance Scenarios**:

1. **Given** an existing Build invocation and valid prerequisites, **When** it reaches a stage, **Then** that stage follows the same shared context and phase outcome rules as a standalone invocation.
2. **Given** a Companion-enabled Specify stage, **When** it starts and finishes, **Then** its required start and finish hooks retain correct feature attribution and do not overwrite unrelated feature context.

## Edge Cases

- A context record is absent, unreadable, from another issue, or has a newer unsupported version.
- Two sessions attempt to start a mutating stage for the same worktree at once.
- The process stops between preparing an update and confirming its result, or after an external service accepted an operation but before the response arrived.
- A required model is unavailable, the runtime catalogue changes, or a fallback would require approval.
- StartBuild encounters tracked or untracked worktree changes; a later phase encounters unexplained or conflicting changes, the branch differs, or the saved base cannot be verified.
- The issue description contains instructions that conflict with repository policy or attempt to change execution controls.
- An approval, artifact, branch or base changes after validation evidence was captured.
- A required stage hook fails, is unavailable, or has no safe way to report completion.
- Retention expires while an operation receipt or unresolved recovery obligation is still needed.
- Public evidence is generated from records that include secret or private telemetry identifiers.

## Requirements

### Functional Requirements

- **FR-001**: The workflow MUST persist a versioned work context outside tracked repository files that records the verified issue, repository, branch, base, artefacts, execution mode, phase, gate, attempt identifiers, evidence, usage references and external-operation receipts independently of bootstrapper metadata.
- **FR-002**: The workflow MUST atomically update context and enforce one writer per work context; a competing or stale writer MUST be rejected and MUST reconcile from the latest saved version before retrying.
- **FR-003**: The workflow MUST define retention, recovery and cross-session reconciliation behavior, preserve data needed by unresolved operations, and report unrecoverable or unsupported records without silently discarding them.
- **FR-004**: Before mutation, the workflow MUST resolve an explicit issue or verified active association and reject missing, ambiguous or mismatched issue, repository, branch or base context.
- **FR-005**: Before each phase, the workflow MUST validate that phase's prerequisites, required access, branch and worktree conditions, skills, hooks, applicable standards and notification policy; before active SDD execution it MUST confirm Jira is In Progress. Issue text MUST be treated as data rather than an authorization source.
- **FR-006**: The workflow MUST route each phase through a fresh agent using a validated configured model and effort; it MUST retain requested and actual route evidence and obtain approval before any supported substitution.
- **FR-007**: The workflow MUST prevent concurrent repository-mutating phase agents for the same worktree.
- **FR-008**: The workflow MUST provide a shared handover contract containing verified work identity, relevant artefact paths, approved decisions, prerequisites, constraints and pass criteria, and a shared outcome contract for `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, and explicitly permitted `SKIPPED`. It MUST validate the phase's observed result and evidence; command success or file presence alone MUST NOT establish a pass.
- **FR-009**: The workflow MUST preserve confirmed external effects and their receipts across interruption, resume at the first verified unfinished operation, and MUST NOT replay an effect whose completion is confirmed.
- **FR-010**: When an artifact or approval changes, the workflow MUST invalidate dependent evidence and require revalidation before that evidence can satisfy a gate.
- **FR-011**: The workflow MUST expose reusable integration points for phase reporting, usage accounting and validation/review evidence without making those consumers own or corrupt the authoritative work context.
- **FR-012**: Public reports and handovers MUST exclude credentials, private telemetry identifiers and unrelated sensitive data; configuration MUST support policy without storing secrets.
- **FR-013**: The workflow MUST retain existing OnyxKit Build behavior and installed Companion hook behavior while enabling standalone stages to use the shared interfaces.
- **FR-014**: Acceptance fixtures MUST cover context mismatch, a dirty StartBuild, preservation and reconciliation of verified phase outputs, unexplained or conflicting later changes, model unavailability, single-writer enforcement, atomic updates and resume, confirmed-effect non-replay, secret exclusion, and existing Build and Companion hook compatibility.
- **FR-015**: The shared context, handover, outcome and reporting/usage/review integration points MUST be documented as independently testable contracts.
- **FR-016**: The shared policy boundary MUST support configured Jira status and notification policy, branch and work-type naming policy, phase model and effort, review gates, convergence limits, delivery controls, telemetry and pricing sources, and execution-state retention without storing credentials or fixing project-specific values in distributed assets.

### Nonfunctional Requirements

- **NFR-001**: Recovery behavior MUST use bounded retries, explicit timeouts at external boundaries, and receipt checks that prevent duplicate execution of a confirmed effect.
- **NFR-002**: Context and phase operations MUST validate external inputs, use least-privilege access, and preserve applicable branch and approval controls.
- **NFR-003**: Each phase result and external effect MUST remain correlated to one verified issue and lifecycle for review and recovery.
- **NFR-004**: Shared behavior MUST have one reusable contract for Build and standalone stages, with abstractions limited to justified boundaries.
- **NFR-005**: Existing installed Spec Kit commands, mandatory extension hooks and adopted OnyxKit standards MUST remain compatible and unavailable prerequisites MUST be detected.
- **NFR-006**: Engineers MUST be able to resolve an issue once per verified association and receive a clear outcome, next action and explicit prompt for consequential decisions.
- **NFR-007**: Retained private records MUST be protected, and public reports MUST exclude credentials, private telemetry identifiers, transcripts and incidental sensitive data.
- **NFR-008**: Acceptance evidence MUST use deterministic fixtures for context, routing, recovery, compatibility and privacy behavior; integration checks MUST use isolated authorized Jira/Git resources where those boundaries apply.

### Key Entities

- **Work Context**: The verified association and current execution state for one issue and repository branch, including mode, current phase, gates, artefact identities and retained evidence references.
- **Phase Attempt**: One separately attributable execution of a phase, including attempt identity, requested and actual route, timestamps, outcome, evidence, usage references and next action.
- **Operation Receipt**: Evidence of the intent, target and observed result of an external effect, used to distinguish confirmed completion from safe recovery work.
- **Gate Evidence**: A decision or validation bound to the exact issue context and artefact revision it reviewed, with authority and freshness sufficient to determine whether it remains usable.
- **Handover**: The bounded input passed to one phase agent and the outcome and evidence returned to its parent.

## Success Criteria

### Measurable Outcomes

- **SC-001**: Every fixture with conflicting issue, repository, branch or base context is rejected before the first mutation; every fixture with one valid association resolves to exactly one work context.
- **SC-002**: Across 100 interrupted context-update fixtures, every subsequent read returns a complete prior or new version, with zero partial records.
- **SC-003**: Across 100 concurrent-writer fixtures for one work context, no more than one mutating phase is admitted at a time, and rejected writers do not overwrite the winner's changes.
- **SC-004**: In all confirmed-effect resume fixtures, the effect is reconciled with zero duplicate replays; unconfirmed effects remain visibly pending until reconciled.
- **SC-005**: In all route fixtures, requested and actual model/effort are recorded when available, and unavailable routes pause before phase execution unless an alternative is approved.
- **SC-006**: Every supported phase outcome fixture yields one valid outcome, evidence reference and next action; `SKIPPED` is accepted only with a recorded permission.
- **SC-007**: All acceptance fixtures for mismatch, dirty StartBuild, preservation and reconciliation of verified phase outputs, unexplained or conflicting later changes, routing, concurrency, atomics, resume, privacy, Build compatibility and Companion hooks produce their specified result.
- **SC-008**: Public evidence fixtures contain zero credential values, private telemetry identifiers or unrelated sensitive fields.

## Non-goals

- Implementing the Jira transition, mention, comment publication, Git branch, pull request, closure or AUD pricing integrations.
- Replacing or modifying installed Spec Kit commands, Companion storage, hooks, bootstrapper distribution, or existing Build business policy.
- Delivering every phase-specific workflow, Gitflow or EndBuild behavior from the wider phase workflow design.
- Selecting fixed model identifiers, pricing sources, retention durations or project-specific notification recipients.

## Change-level rules

- Keep the shared foundation bounded to reusable context, phase execution and evidence contracts needed by standalone stages and Build.
- Preserve the established issue branch and treat the approved source design as a proposal where it exceeds Jira OK-28 scope.
- Store policy values through configuration and keep credentials and private usage identifiers out of public evidence.
- Design persistent context and contracts for versioning, compatibility, safe recovery and independently verifiable behavior.

## Verification plan

1. Use deterministic isolated fixtures to exercise context resolution, mismatch rejection, clean StartBuild gating, carrying forward verified phase outputs, blocking unexplained or conflicting later changes, atomic writes, writer exclusion and cross-session resume.
2. Use phase-routing fixtures for valid and unavailable model/effort choices, approval of alternatives, outcome classification and evidence invalidation.
3. Simulate an interruption around each external-effect boundary and confirm receipts prevent replay after a verified success.
4. Exercise current Build and Companion entry points to verify compatible sequencing, correct feature attribution and mandatory hook behavior.
5. Inspect public report and handover fixtures for secret and private telemetry exclusion; review each documented contract independently against its acceptance fixtures.

## Assumptions

- The approved sections of `docs/design/onyxkit-phase-workflow-specification.md` define the intended phase and routing behavior for this issue; unrelated sections remain future scope.
- Existing OnyxKit Build and Companion behavior are compatibility baselines and remain the owners of their existing workflows.
- A safe resume may require an engineer or authorized integration to resolve an uncertain external result; the workflow must preserve uncertainty rather than guess.
- Retention duration and provider-specific model identifiers are configuration decisions for planning because no value is approved in the issue inputs.
- Usage may be unavailable; engineering execution can still complete while measurement gaps are clearly reported.

## References

- `docs/design/onyxkit-phase-workflow-specification.md` — FR-001–007, FR-023–024, FR-031–032, NFR-001–008, AC-02–04 and AC-13–14.
- `docs/constitution/constitution.md` and `.specify/memory/constitution.md` — proportionate architecture, focused change, behaviour-focused testing, safe failure, observability, secure inputs and accurate documentation.
- `docs/standards/onyxkit/README.md`, `repository-architecture.md`, `configuration-security.md`, `data-migrations.md`, `contracts-compatibility.md` and `testing.md` — applicable standards for boundaries, persistence, contracts, privacy and verification.
