# Feature Specification: OnyxKit Build Workflow Automation

**Source**: https://onyxdigital.atlassian.net/jira/browse/OK-27

## User Scenarios & Testing

### User Story 1 - Start or resume work from a Jira issue (Priority: P1)

An engineer starts with a Jira key or link. OnyxKit establishes the issue branch once, records the verified association, then lets the engineer resume from another conversation.

**Why this priority**: Every later stage depends on the correct issue and branch.

**Independent Test**: Start a story, task and bug in a disposable repository, interrupt one after branch creation and resume.

1. **Given** a clean repository and verified integration branch, **when** the engineer starts an issue, **then** the appropriate branch begins at the fetched commit and Jira confirms In Progress with one kickoff report (AC-01).
2. **Given** an unsafe start, ambiguous association or partial external failure, **when** the engineer attempts to continue, **then** OnyxKit preserves existing work and resumes only after it verifies the association and identifies the missing action (AC-02, AC-04, AC-14).

### User Story 2 - Run a stage independently (Priority: P1)

An engineer invokes a single stage against the active issue and receives an attributable result, validation evidence and a next action in Jira.

**Why this priority**: Standalone stages are the shared execution path for all Build modes.

**Independent Test**: Run Tasks and Analyse against valid inputs, then exercise a missing task list, a blocker and an unavailable configured model.

1. **Given** valid prerequisites, **when** a stage runs, **then** the configured fresh agent invokes the installed command and publishes one verified report with the required native mention (AC-03, AC-10).
2. **Given** an unanswered clarification, blocking analysis, missing tasks or unavailable model, **when** a stage is requested, **then** the workflow reports the blocker and prevents downstream changes (AC-05, AC-06, AC-13).
3. **Given** convergence finds missing work, **when** the workflow corrects it, **then** new tasks are retained and Implement runs before the next bounded convergence attempt. Clean convergence requires current passing evidence before In Review (AC-07, AC-08).

### User Story 3 - Coordinate delivery and closure (Priority: P1)

An engineer selects a Build mode or runs Gitflow and EndBuild independently. All paths preserve review, UAT and explicit authorization for merge and closure.

**Why this priority**: The workflow must allow automation without overriding delivery policy.

**Independent Test**: Exercise all three modes against a simulated delivery service and resume once after a reviewed revision changes.

1. **Given** a new Build, **when** the engineer selects a mode, **then** manual pauses after each stage, semi pauses at the applicable gates and auto advances eligible work to a verified PR and In Review (AC-18 through AC-21).
2. **Given** an existing lifecycle, **when** the engineer resumes or changes mode, **then** saved progress and pending gates survive. Dependent backlog work waits for its prerequisite merge (AC-16, AC-22).
3. **Given** a delivery candidate, **when** the engineer selects a Gitflow action or explicitly authorizes closure, **then** OnyxKit performs only the eligible action and confirms current acceptance evidence before Done (AC-09, AC-15, AC-23).

### User Story 4 - Reconcile usage and install updates (Priority: P2)

An engineer can explain measured usage and estimated AUD cost across sessions and install updated skills using the established bootstrapper.

**Why this priority**: Reliable reporting and distribution make the lifecycle reusable across projects.

**Independent Test**: Reconcile known token and FX fixtures across several attempts and update an installation with locally edited files.

1. **Given** measured, incomplete and overlapping usage records, **when** the workflow aggregates them, **then** totals count each measured usage scope once, with separate token and AUD cost coverage (AC-11, AC-12).
2. **Given** an installed project with a local edit, **when** the bootstrapper updates it, **then** all new assets install and the conflicting file is retained and reported (AC-17).

## Edge Cases

- A branch is created before Jira responds. Resume verifies the branch and repairs the pending Jira operation.
- Publication times out after Jira accepts a comment. Resume finds the correlated comment and verifies its mention before advancing.
- A gate's reviewed revision, a required artefact or an upstream head changes. The workflow revalidates affected evidence.
- A lifecycle is resumed without private telemetry from the prior machine. Verified delivery state remains usable and measurement gaps remain visible.
- The recipient cannot be verified, credentials lack scope, or an external service returns an uncertain result. The workflow records a recoverable blocker and confirms observable state.
- A queued issue depends on an open PR. The queue pauses at the dependency until the required integration is verified.

## Requirements

### Functional Requirements

- **FR-001** The workflow MUST resolve each invocation to one verified Jira issue, repository and branch before mutation.
- **FR-002** Each stage MUST verify its required tools, permissions, standards, hooks, artefacts, model policy and applicable recipient before execution.
- **FR-003** Each phase attempt MUST run in a fresh configured agent, with repository-mutating phases serialized per worktree.
- **FR-004** Each active stage MUST confirm In Progress, invoke applicable hooks, verify its result and classify the observed outcome.
- **FR-005** Every attempt MUST produce one verified Jira report or a recoverable publication blocker.
- **FR-006** Progression MUST pause on blockers, mandatory decisions and failed quality gates, using confirmed In Review where possible.
- **FR-007** Resume MUST reconcile recorded context and restart at the first unfinished operation.
- **FR-008** StartBuild MUST verify the clean worktree and synchronize the integration branch by fast-forward to its fetched commit.
- **FR-009** StartBuild MUST create a validated issue branch from that commit or reuse a verified branch on explicit resume.
- **FR-010** StartBuild MUST verify branch association and base, confirm In Progress and publish one kickoff report.
- **FR-011** Specify MUST run the installed skill on the existing issue branch and verify a testable specification.
- **FR-012** Clarify MUST record engineer decisions and block on unanswered material questions unless properly waived.
- **FR-013** Plan MUST verify the implementation approach, required design artefacts, standards and decisions.
- **FR-014** Tasks MUST verify ordered, traceable tasks with appropriate test coverage.
- **FR-015** Analyse MUST preserve read-only assessment and prevent implementation when findings are blocking.
- **FR-016** Implement MUST run against approved tasks and report passed, failed and unexecuted checks.
- **FR-017** Converge MUST preserve corrective tasks and require Implement before a subsequent convergence attempt within the configured automatic limit.
- **FR-018** Clean convergence MUST require complete work, current passing checks or authorized exceptions, and confirmed In Review.
- **FR-019** Gitflow MUST recommend actions from verified Git and policy state and revalidate the authorized action before executing it.
- **FR-020** Delivery MUST preserve branch protection, scope and applicable authorizations, reuse matching PRs and verify external results.
- **FR-021** EndBuild MUST require current verified convergence, acceptance, integration, completed reports and explicit closure authorization before transitioning to Done.
- **FR-022** EndBuild MUST confirm Done and publish a consolidated report, preserving a recoverable pending report if publication fails.
- **FR-023** Phase execution MUST verify configured models and effort against the runtime and obtain authorization for any substitution.
- **FR-024** Projects MUST be able to configure status, notification, branch, review, delivery, agent, usage and retention policy within mandatory controls.
- **FR-025** Stage reports MUST use the shared template with a verified native Jira mention in Specify, Clarify, Plan, Tasks, Analyse, Implement, Converge and Gitflow, with optional mentions in StartBuild and EndBuild.
- **FR-026** Report retries MUST reconcile the stable attempt marker and verified comment ID before creating a comment.
- **FR-027** Phase usage MUST reuse validated existing telemetry sources and attribute measured attempts and orchestration separately.
- **FR-028** Usage aggregation MUST count cached input, reasoning output and parent/child overlap according to verified provider semantics.
- **FR-029** AUD estimates MUST use verified model-tier rates and dated FX with full calculation precision until aggregation.
- **FR-030** Final reporting MUST aggregate unique measured attempts through a declared cutoff and distinguish token and pricing coverage.
- **FR-031** The workflow MUST persist a versioned issue, repository and branch record supporting safe cross-session recovery and retention.
- **FR-032** Partial failures MUST preserve verified results and invalidate affected stale downstream approvals.
- **FR-033** Build MUST orchestrate the same independently callable stages, with verified engineering handover before review and authorized post-review closure.
- **FR-034** Build MUST accept named issue, mode and resume arguments and preserve positional and saved-mode compatibility.
- **FR-035** Manual mode MUST pause after each stage and require selection for consequential Gitflow actions.
- **FR-036** Semi mode MUST run eligible stages between review gates and preserve blocking analysis and final acceptance controls.
- **FR-037** Auto mode MUST advance eligible work within policy to verified engineering handover and pause at mandatory decisions, failures and closure controls.
- **FR-038** The workflow MUST bind gate decisions to reviewed evidence and preserve mode, resume and ordered backlog semantics.

### Nonfunctional Requirements

- **NFR-001** External operations MUST use bounded retries and timeouts with no replay of verified effects.
- **NFR-002** The workflow MUST validate external input, use least privilege and preserve approval and branch policy.
- **NFR-003** Each result and external side effect MUST be attributable to one lifecycle.
- **NFR-004** Standalone and coordinated stages MUST share execution and reporting rules.
- **NFR-005** The workflow MUST retain installed Spec Kit commands and hooks and report unavailable prerequisites.
- **NFR-006** Each phase MUST communicate its outcome and next action.
- **NFR-007** Public reports MUST exclude credentials, transcripts, private telemetry identifiers and incidental sensitive data.
- **NFR-008** Critical behavior MUST have deterministic simulations and a way to verify authorized Jira and Git integration.

## Key Entities

- **Build context** records issue, repository, branch, base commit, mode, artefacts and pending work.
- **Phase attempt** records execution and model evidence, result, validation and next action.
- **Usage record** records measured scope, counters, coverage, rates, exchange rates and cutoff.
- **External receipt** records a confirmed transition, comment, commit, remote revision, PR or merge.
- **Review evidence** records the authorized decision and the exact artefact or revision it covers.

## Success Criteria

- **SC-001** Verify all 23 acceptance scenarios in the approved design or record applicable authorized exceptions.
- **SC-002** Resume after an uncertain external write without duplicating a verified branch, comment, commit or PR.
- **SC-003** Verify all three modes preserve mandatory acceptance, merge and closure controls.
- **SC-004** Reconcile known usage and cost fixtures and label each incomplete total by measured coverage.
- **SC-005** Install or upgrade every distributed workflow asset and preserve each conflicting local file.

## Non-goals

- Jira workflow reconfiguration.
- Automatic approval, deployment, release promotion or closure.
- Paid-service provisioning or replacement of Spec Kit.

## Change-level Rules

- Preserve the installed Spec Kit hooks, the OnyxKit constitution and established standards.
- Preserve completed Jira issues and reuse their established behavior where applicable.
- Apply the operation details, phase report fields, configuration scope and AC-01 through AC-23 from the [approved workflow design](../../docs/design/onyxkit-phase-workflow-specification.md).

## Verification Plan

Run deterministic simulations for each acceptance scenario, test Git branch and recovery behavior against disposable local repositories, verify bootstrapper install and conflicts, and record which live connector checks ran with authorization.

## Assumptions

- Default integration and closure target is the project's `develop` branch.
- The baseline is the installed Build and usage guidance plus existing Jira state rules.
- Semi gates default to clarified specification, technical plan and engineering review. Stronger project policy takes precedence.
- A configured account ID or explicitly approved assignee supplies required mentions.

## Verbatim Constraints

- `--issue`, `--mode`, `--resume`, `manual`, `semi`, `auto`
- `In Progress`, `In Review`, `Done`
- `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, `SKIPPED`
- `feat/`, `task/`, `fix/`
- `Estimated API-equivalent cost (AUD)`
