# Implementation Plan: Logging Guidelines Standard

**Branch**: `feat/OK-10-logging-guidelines-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish the revised cross-project logging guidance at `docs/standards/logging.md`, linking it from the standards index and the `onyx-standards` skill. Keep the guidance technology-neutral and subordinate to adopted platform, classification and audit requirements. Plan and verify a documentation-only change with explicit coverage for event shape, stable semantics, severity, correlation, cardinality, safe exceptions, audit boundaries, applicable production controls, CLI output and Spec Kit checks.

## Technical Context

**Language/Version**: Markdown documentation; no application language change
**Primary Dependencies**: Existing repository documentation and Spec Kit artefacts; no new dependencies
**Storage**: Markdown files in the repository; no runtime or persistent data changes
**Testing**: Documentation review and local-reference checks; no behavioural code tests are in scope
**Target Platform**: Repository-hosted Markdown for maintainers and operators
**Project Type**: Engineering standards documentation
**Performance Goals**: Not applicable
**Constraints**: Reuse existing logging infrastructure and adopted exporter schemas; do not prescribe universal collectors, retention periods or technology; keep audit obligations policy-controlled; preserve existing CLI output and exit contracts
**Scale/Scope**: One new standard and two discoverability references, with Spec Kit planning and verification guidance

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **I. Proportionate Architecture and Explicit Boundaries**: Pass. Documentation-only change; no runtime architecture, dependency or storage boundary changes.
- **II. Clear Code and Focused Changes**: Pass. Scope is the new standard and the two specified links, plus this feature's planning artefacts.
- **III. Behaviour-Focused Testing**: Pass with documentation evidence. No runtime behaviour changes; verify document coverage, local references and representative examples. Record any unavailable automated Markdown/link checker as a limit.
- **IV. Safe Failure and Data Integrity**: Pass. Explain deliberate diagnostic and audit sink failure handling without asserting one universal policy.
- **V. Structured, Correlated and Safe Observability**: Pass. The standard directly operationalises structured, correlated, safe logging, with audit requirements remaining applicable-policy driven.
- **VI. Secure Configuration and Inputs**: Pass. Specify secret and sensitive-data exclusion, allowlisting/redaction and leak checks without exposing values.
- **VII. Accurate Documentation and Responsible AI Assistance**: Pass. Keep references resolvable and distinguish requirements from recommendations and project-specific policy.

No constitution exception or complexity justification is required.

## Project Structure

### Documentation (this feature)

```text
specs/011-logging-guidelines-standard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── tasks.md             # Created by the later Tasks phase
```

### Source files in scope

```text
docs/standards/
├── README.md            # Add a link to logging.md
└── logging.md           # Publish the revised shared standard
.agents/skills/onyx-standards/
└── SKILL.md             # Keep the Logging row linked to the standard
```

**Structure Decision**: Keep the normative content in one standards topic at the existing `docs/standards/logging.md` path. The index and skill are discoverability/selection entry points and should link to that source instead of duplicating policy. No code, tests, contracts or new tooling are needed.

## Phase 0: Research Decisions

Research found no unresolved technology, platform or policy choice for this documentation scope. See [research.md](./research.md).

## Phase 1: Design

- Model the document's guidance domains and their links to requirements in [data-model.md](./data-model.md); these are documentation concepts, not runtime entities.
- No external interface or machine-consumed contract changes are introduced, so `contracts/` is not applicable.
- Use [quickstart.md](./quickstart.md) for proportionate static and editorial validation scenarios.
- Keep production collection, audit integrity/access/retention, and mandatory audit failure handling conditional on project capability and approved policy. Avoid selecting vendors, schemas or universal retention durations.
- Review semantic stability and consumer impact for event names and fields; check every new or changed local Markdown reference against its intended repository file.

## Post-Design Constitution Check

All gates remain passed. The design adds no runtime behaviour or external contract. Verification is focused on the observable documentation outcomes, security wording and reference integrity. No exceptions or extra dependencies were introduced.
