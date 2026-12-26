# Feature Specification: OnyxKit Constitution

**Feature Branch**: `feat/OK-1-onyxkit-constitution`  
**Created**: 2026-12-26  
**Status**: Draft  
**Input**: [OK-1 — OnyxKit Constitution](https://onyxdigital.atlassian.net/browse/OK-1)

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create a project constitution (Priority: P1)

As a maintainer of a project set up with Spec Kit and OnyxKit, I want to run `onyx.constitution` so my project adopts the shared Onyx engineering rules and records its own decisions.

**Why this priority**: Teams need a shared governance baseline before they can apply it to project work.

**Independent Test**: Run the command in a disposable project with the documented setup and no authored constitution. Review the generated constitution against the shared base and the supplied project facts.

**Acceptance Scenarios**:

1. **Given** a project with the documented setup and no authored constitution, **when** the maintainer runs `onyx.constitution` with project details, **then** the constitution at `.specify/memory/constitution.md` incorporates all seven core principles and the applicable standards, quality gates and governance rules from the shared base, identifies the base version and records the supplied project decisions.
2. **Given** incomplete project details, **when** the maintainer runs the command, **then** the constitution records facts supported by the inputs or repository and identifies each required project detail that still needs confirmation.
3. **Given** a maintainer starting with a disposable Spec Kit project, **when** they follow the published setup and invocation instructions for the documented version and agent integration, **then** they can run the command and find the generated constitution at the documented location.

### User Story 2 - Amend a constitution and repeat safely (Priority: P2)

As a maintainer of an existing project, I want to apply an amendment while keeping applicable local decisions and authorised exceptions, so reviewers can see what changed and when it takes effect.

**Why this priority**: Teams need to evolve their constitutions without losing decisions or generating spurious governance changes.

**Independent Test**: Start with an authored constitution containing a local decision and an authorised exception. Request a compatible amendment, then repeat the same request with unchanged project facts and the same shared base.

**Acceptance Scenarios**:

1. **Given** an existing constitution and a compatible amendment, **when** the maintainer runs the command, **then** the resulting constitution incorporates the amendment, retains applicable local decisions and authorised exceptions, and records the reason, affected rules, compatibility impact and transition work. The maintainer can see the resulting constitution version, amendment date and reason for the version increment.
2. **Given** a completed creation or amendment, **when** the same request is repeated with the same project facts and shared base, **then** the constitution contents, version and amendment date remain identical.
3. **Given** a proposed governance amendment, **when** it is reviewed on a feature branch and subsequently merged to `main`, **then** the governance change takes effect on merge.

### User Story 3 - Resolve blockers before updating governance (Priority: P3)

As a maintainer, I want the command to identify missing prerequisites and conflicting amendments so I can resolve them before project governance changes.

**Why this priority**: An incomplete setup or unauthorised weakening of a mandatory rule can produce a misleading constitution.

**Independent Test**: Use a disposable project with an authored constitution. Test each missing prerequisite independently, then restore both prerequisites and submit an amendment that weakens a mandatory rule. Compare the file before and after each run.

**Acceptance Scenarios**:

1. **Given** the installed Spec Kit constitution workflow or the shared Onyx base is unavailable, **when** the maintainer runs the command, **then** it identifies the unavailable prerequisite and leaves the existing constitution intact. If no constitution exists, none is created.
2. **Given** an amendment would weaken a mandatory rule without the required approval, **when** the maintainer submits it, **then** the command identifies the affected rule and directs the maintainer to the applicable governance process before applying the amendment. The constitution remains intact.

### Edge Cases

- An untouched Spec Kit scaffold at the output location follows the creation flow.
- An amendment request that is already reflected in the constitution follows the repeat flow when the project facts and shared base are unchanged.
- Where supplied project facts are missing, the maintainer can distinguish details supported by repository evidence from details that still require confirmation.
- An unavailable or unresolved shared base triggers the missing-prerequisite outcome even when a prior constitution exists.
- An amendment with both compatible and unauthorised changes remains pending as a whole until the conflict is resolved.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001** — Maintainers MUST be able to invoke `onyx.constitution` in a configured Spec Kit project, with or without project details or requested amendments. The command MUST use the installed Spec Kit constitution workflow with the shared Onyx base, the maintainer’s inputs and relevant repository context.
- **FR-002** — OnyxKit setup MUST provide the versioned Onyx Base Constitution under `docs/constitution` in the project. The initial supported base is v0.5.0, as supplied in OK-1.
- **FR-003** — In a project without an authored constitution, the workflow MUST create `.specify/memory/constitution.md` with all seven core principles and the shared rules for applicable engineering standards, development workflow, quality gates and governance.
- **FR-004** — The constitution MUST identify its shared base version and record project ownership, applicable standards and their versions, architecture, toolchain and operational constraints. Each required detail that cannot be established from inputs or repository evidence MUST be explicitly identified as requiring confirmation.
- **FR-005** — An amendment MUST preserve applicable local decisions and authorised exceptions. It MUST record the reason, affected rules, compatibility impact and transition work, update affected guidance, and explain the constitution version increment and amendment date under the shared governance rules. Incompatible principle changes or removals require a major increment, new or materially expanded guidance requires a minor increment, and non-semantic clarifications require a patch increment.
- **FR-006** — Changes to project governance MUST become effective when merged to `main`. Content on a feature branch is a proposal.
- **FR-007** — Repeating a completed invocation with the same request, project facts and shared base MUST preserve the exact constitution contents, including its version and amendment date.
- **FR-008** — If the installed Spec Kit constitution workflow or the shared base cannot be resolved, the command MUST identify the missing prerequisite and leave the constitution file in its previous state, including absent when no file existed.
- **FR-009** — If a requested amendment would weaken a mandatory rule without the required authorisation, the command MUST identify the rule, direct the maintainer to the responsible technical lead and, for an organisational policy departure, the authorised policy owner, and leave the constitution in its previous state.
- **FR-010** — OnyxKit documentation MUST identify the supported Spec Kit version and agent integration and explain setup, invocation and the constitution’s output location. Release verification in a disposable Spec Kit project MUST cover creation, amendment, repeat invocation and each missing prerequisite, using the documented setup.

### Key Entities *(include if feature involves data)*

- **Onyx Base Constitution** — The shared, versioned policy that defines core principles, standards obligations, quality gates and governance for adopting projects.
- **Project constitution** — The project’s governance document. It records its own version and amendment date, the shared base version, local decisions and applicable authorised exceptions.
- **Project decision** — A documented choice about project ownership, applicable standards, architecture, toolchain or operations, supported by maintainer input or repository evidence.
- **Authorised exception** — A recorded departure identifying the rule, reason, risk, compensating controls, owner, approver and review date, plus a remediation condition where applicable.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001** — A fresh configured project produces a constitution containing all seven core principles and the shared standards, quality gates and governance sections. It identifies the shared base version and records or flags every required project detail.
- **SC-002** — In a review of one compatible amendment, all seeded applicable decisions and authorised exceptions remain present. The reviewer can identify the amendment reason, affected rules, compatibility impact, transition work, version change, amendment date and effective event in the proposed output and workflow result.
- **SC-003** — A repeat run after creation and a repeat run after amendment each produce zero differences in constitution contents, version or amendment date.
- **SC-004** — In three independent failure trials covering a missing workflow, a missing base and an unauthorised policy conflict, every trial identifies its blocker and preserves the prior constitution state. The policy conflict trial identifies the applicable approval route.
- **SC-005** — A maintainer can follow the published instructions from a disposable Spec Kit project through OnyxKit setup, first invocation and locating the constitution without undocumented steps.

## Assumptions

- The supported compatibility scope is the Spec Kit version and agent integration named in the release documentation. Resolving the installed workflow and the versioned Onyx base is a prerequisite for constitution generation and amendment.
- The project’s initial inputs may be incomplete. The workflow carries forward confirmed facts and flags gaps for maintainers to resolve.
- An untouched scaffold counts as a project without an authored constitution. A request that mixes compatible and unauthorised amendments is deferred in full so it can be reviewed as a single proposal.
- This feature covers project adoption and amendment through the documented command. Authoring a new shared policy, distributing the engineering standards themselves and managing governance approvals are outside this feature’s scope.
