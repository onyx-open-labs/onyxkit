# Implementation Plan: README Guidelines Standard

**Branch**: `feat/OK-9-readme-guidelines-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish a cross-project README standard at `docs/standards/readme-guidelines.md` and link it from the standards index and documentation guidance. Keep the standard as concise, conditional guidance for project capabilities, grounded in the current repository and approved setup methods. Use documentation review and local-link checks to verify the change; no runtime, data, API, dependency, or deployment changes are planned.

## Technical Context

**Language/Version**: Markdown; no runtime language change

**Primary Dependencies**: Existing standards documents and local links; no new dependency

**Storage**: Version-controlled Markdown; no runtime or persistent data

**Testing**: Requirements-to-content review, local-link validation, and applicable documentation checks; no application test suite is in scope

**Target Platform**: Repository documentation, independent of consuming project platform

**Project Type**: Cross-project engineering documentation

**Performance Goals**: None; static guidance

**Constraints**: Follow the available local constitution and documentation guidance. Require approved secret configuration and make project capabilities conditional.

**Scale/Scope**: One new standard and two updated guidance files, plus feature planning artefacts

## Constitution Check

| Principle | Assessment | Basis |
|---|---|---|
| I. Proportionate Architecture and Explicit Boundaries | PASS | Add one standards document and two links in the existing documentation structure. |
| II. Clear Code and Focused Changes | PASS | Scope is the three files named in the specification plus planning artefacts; no public behaviour changes. |
| III. Behaviour-Focused Testing | PASS | No runtime behaviour changes. Verify content, requirements traceability, and changed local links. |
| IV. Safe Failure and Data Integrity | PASS | No operations or persistent state are changed. |
| V. Structured, Correlated and Safe Observability | PASS | No application diagnostics or audit behavior is changed. |
| VI. Secure Configuration and Inputs | PASS | The standard will require approved secret configuration and prohibit sensitive values in README prose, output, and commands. |
| VII. Accurate Documentation and Responsible AI Assistance | PASS | Content will reflect the specification and existing repository guidance; verification limits will be recorded. |
| Development Workflow and Quality Gates | PASS | The quickstart defines proportionate content and link validation. |

**Post-design gate**: PASS. The design remains documentation-only, introduces no external interface or data model, and addresses the applicable documentation and security requirements. No exception is required.

## Project Structure

### Feature documentation

```text
specs/010-readme-guidelines-standard/
├── plan.md          # changed: implementation approach and gates
├── research.md      # new: resolved planning decisions
└── quickstart.md    # new: documentation validation guide
```

### Repository documentation

```text
docs/standards/
├── README.md              # changed: link to the README standard
├── documentation-ai.md    # changed: link and impact-assessment guidance
└── readme-guidelines.md   # new: authoritative README standard
```

**Structure Decision**: Keep the standard beside the existing documentation guidance and add links at the two specified navigation points. No source-code, contract, test, or runtime directories are involved.

## Implementation approach

1. Write the standard to cover repository purpose, supported first use, configuration and secrets, navigation, applicable deployment and support, and accuracy and verification. Make conditional sections explicit so smaller or undeployed projects can stay concise.
2. Add the standard to the topic list in `docs/standards/README.md` and link it from `docs/standards/documentation-ai.md`. Include the direction to use it with `onyx-docs-maintenance` when assessing README impact.
3. Map FR-001–FR-012 and each Jira acceptance criterion to the standard or reference changes. Check local links for target existence and path case, and check examples against the current repository where relevant.
4. Report documentation checks and any unavailable checks without claiming execution that did not occur.

## Boundaries

This change adds static engineering guidance. It does not alter the repository root README, application code, interfaces, persistence, dependencies, deployment, or support processes. Deployment, CI, tests, and support guidance in the standard apply only where a consuming project has those capabilities.

**Standards baseline**: The local feature constitution is version 0.5.0 and the working branch's standards index cites that base. The `main` baseline does not contain the standards index or base constitution at their current paths, so adoption of these topic standards on `main` is unconfirmed. Apply the local guidance during planning and treat the change as a proposal pending merge.

## Requirements-to-design mapping

| Requirements | Planned evidence |
|---|---|
| FR-001–FR-009, FR-011–FR-012 | New standard covers project-appropriate README content, accuracy, secrets, navigation, applicability, and Spec Kit boundaries. |
| FR-010 | Index and documentation guidance link to the new document; local links are checked. |
| SC-004 | Each Jira acceptance criterion maps to one or more functional requirements and is checked against the documentation diff. |

| Jira acceptance criterion | Requirements |
|---|---|
| Standard and references resolve from the index and documentation guidance | FR-001, FR-010 |
| Standard covers overview, first use, configuration, navigation, applicable deployment/support/security/ownership, and concise small-project README | FR-002–FR-006 |
| Instructions match tools and paths, secrets use approved configuration, and verification limits are reported | FR-004, FR-007, FR-008 |
| Configured agent instructions and Spec Kit artifacts are linked while README stays focused on onboarding and supported use | FR-005, FR-009 |
