# Feature Specification: Logging Guidelines Standard

**Feature Branch**: `feat/OK-10-logging-guidelines-standard`

**Created**: 2026-12-27

**Status**: Draft

**Input**: User description: "Publish the revised logging standard at docs/standards/logging.md, link it from the standards index and the onyx-standards skill, and define safe, searchable, correlated operational logging and Spec Kit verification guidance."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Apply consistent operational logging (Priority: P1)

As an Onyx maintainer, I want a shared logging standard for services, workers, CLIs, scripts, and automation, so operational events can be searched and correlated while protecting sensitive information.

**Why this priority**: Consistent, useful and safe operational records are the primary purpose of the standard.

**Independent Test**: A maintainer can use the standard to assess representative events from supported project types for structure, stable naming, severity, correlation, safe exception handling and bounded indexed dimensions.

**Acceptance Scenarios**:

1. **Given** an operation emits a significant diagnostic event, **When** a maintainer applies the standard, **Then** the record has meaningful structured fields, a stable event name, appropriate severity, and available correlation context.
2. **Given** an event includes exception or contextual data, **When** a maintainer checks it against the standard, **Then** the record contains sufficient safe diagnostic information without secrets or sensitive data, and the same failure is not reported redundantly at multiple layers.
3. **Given** a project indexes diagnostic dimensions, **When** a maintainer applies the standard, **Then** dimensions are bounded and suitable for search without unbounded high-cardinality labels.

---

### User Story 2 - Operate diagnostics, audit and command output safely (Priority: P2)

As an operator or CLI user, I want logging guidance to cover data protection, audit obligations, production handling and machine-readable output, so records remain useful without disrupting required workflows.

**Why this priority**: Operational controls and output compatibility protect downstream users and applicable audit requirements.

**Independent Test**: A reviewer can assess applicable production collection and retention, audit event handling, redaction, and documented CLI output using the standard.

**Acceptance Scenarios**:

1. **Given** a project has required audit events, **When** diagnostic logging is sampled or unavailable, **Then** the guidance preserves audit requirements and describes the applicable failure policy.
2. **Given** a CLI emits machine-readable results, **When** diagnostic records are enabled, **Then** the documented output format and exit behaviour remain usable.
3. **Given** a project deploys to production, **When** its logging requirements apply, **Then** the standard addresses levels, sinks, collection, access, redaction, retention and sampling as appropriate to that project.

---

### User Story 3 - Specify and verify logging behaviour (Priority: P3)

As a feature author or reviewer, I want Spec Kit guidance for documenting and checking logging obligations, so requirements and representative evidence stay aligned.

**Why this priority**: Repeatable specification and verification make the standard actionable across feature work.

**Independent Test**: A reviewer can trace logging acceptance in a Spec Kit feature through its specification, design decisions and proportionate verification tasks.

**Acceptance Scenarios**:

1. **Given** a feature has operator-visible diagnostics, audit obligations or output compatibility requirements, **When** its Spec Kit artefacts are reviewed, **Then** those obligations are captured in the specification or relevant contract, design choices in the plan, and checks in tasks.
2. **Given** representative success, degradation and failure events, **When** the feature is verified, **Then** checks cover field stability, correlation and redaction, plus applicable collection or audit behaviour, and report unexecuted checks and limits.

### Edge Cases

- A project type has no production collector, required audit events, or deployed component; the standard applies production and audit controls only where those capabilities and obligations exist.
- A diagnostic sink fails; handling follows the project's explicit diagnostic policy, while mandatory audit delivery follows its approved failure policy.
- An exception includes sensitive text or payloads; the event omits or redacts them while retaining a safe error type or code and useful context.
- A CLI reserves a stream for machine-readable output; diagnostic events use the designated separate stream or sink.
- Existing dashboards or alerts depend on event names or field meanings; changes preserve them or update consumers intentionally.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The repository MUST publish the revised shared logging standard at `docs/standards/logging.md` for diagnostics and audit events across Onyx services, workers, CLIs, scripts and automation.
- **FR-002**: The standard MUST be discoverable from `docs/standards/README.md` and `.agents/skills/onyx-standards/SKILL.md`.
- **FR-003**: The standard MUST define structured event content, including significant event timestamps, severity, concise message, stable event name and emitting application or component, with environment and version where available; it MUST preserve adopted exporter schema and equivalent native fields.
- **FR-004**: The standard MUST explain stable event naming and field semantics, keeping searchable context in fields and requiring intentional updates to affected dashboard or alert consumers when semantics change.
- **FR-005**: The standard MUST describe severity levels for detailed diagnostics, meaningful expected events, recoverable degradation, failures requiring attention, and severe availability or integrity impact.
- **FR-006**: The standard MUST describe carrying available trace and span context across supported boundaries and including useful request, job, message or workflow identifiers as structured context.
- **FR-007**: The standard MUST limit indexed labels to bounded dimensions and avoid high-cardinality values as indexed labels.
- **FR-008**: The standard MUST require deliberate, non-duplicative exception reporting with safe error types or codes and useful context, including exception text or stack traces only when safe and useful.
- **FR-009**: The standard MUST prohibit credentials, secrets, sensitive personal or commercial data, and unapproved raw payloads in log fields, messages, exception details and scopes; it MUST describe allowlisting, approved references or redaction and representative leak checks.
- **FR-010**: The standard MUST distinguish required audit events logically from diagnostic logging and describe applicable audit fields, policy-controlled access, integrity, retention and delivery failure handling; diagnostic sampling MUST NOT drop required audit events.
- **FR-011**: The standard MUST address applicable production levels, sinks, collection, access, redaction, retention and sampling, default high-volume Trace and Debug output off in production, and deliberate handling of diagnostic sink failures.
- **FR-012**: The standard MUST preserve documented CLI output and exit behaviour by keeping diagnostic records on the designated stream or sink so machine-readable output remains usable.
- **FR-013**: The standard MUST explain how Spec Kit projects capture operator-visible diagnostics, audit obligations and output compatibility in specifications or contracts, design fields, correlation boundaries and sinks in plans, and proportionate checks in tasks.
- **FR-014**: The standard MUST recommend verifying representative success, degradation and failure records, field stability, correlation, redaction, and applicable collection or audit behaviour, with unexecuted checks and known verification limits reported.
- **FR-015**: The standard MUST remain consistent with the applicable Onyx constitution, adopted project standards, data classification and platform requirements, and apply production collection and audit controls only to relevant capabilities.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The revised standard is present at the required path and linked from both the standards index and the `onyx-standards` skill.
- **SC-002**: 100% of the four Jira acceptance criteria map to one or more functional requirements and can be reviewed against the resulting documentation.
- **SC-003**: Every required standard topic in FR-003 through FR-014 is explicitly addressed by the published guidance.
- **SC-004**: 100% of local references added or changed for this feature resolve to the intended repository documents.
- **SC-005**: A reviewer can identify applicable event, correlation, redaction and production or audit checks from the Spec Kit guidance without prescribing a specific implementation technology.

## Assumptions

- The proposed logging guidance in Jira OK-10 and its linked source material express the intended policy; wording can be clarified while preserving those requirements.
- Existing project logging infrastructure, exporter schemas, data classification and platform policies remain authoritative; this standard does not select a replacement.
- Production collection and retention and audit controls apply according to project capability and approved policy; the feature does not invent universal retention periods.
- Diagnostic records must not corrupt documented machine-readable CLI output; each repository's designated stream or sink is authoritative.
- This phase specifies the documentation change. Authoring the standard, updating references and checking links occur in later workflow phases.
