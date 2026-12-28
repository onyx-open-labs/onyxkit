# Implementation Plan: Comments Guidelines Standard

**Branch**: `feat/OK-8-comments-guidelines-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish the Jira-proposed cross-project comments guidance at `docs/standards/comments-guidelines.md`, then link it from `docs/standards/README.md` and `docs/standards/documentation-ai.md`. Keep the standard as the source of its own policy and preserve the established standards index and documentation guidance. Verify the required content and all changed local links with repository files and tooling; no application code, runtime contract, persistent state, dependency, or deployment change is required.

## Technical Context

**Language/Version**: Markdown; no runtime language change

**Primary Dependencies**: Existing standards documentation and repository links; no new dependency

**Storage**: Version-controlled Markdown files; no runtime or persistent data

**Testing**: Documentation review, acceptance-criteria mapping, local-link checks, and applicable repository documentation checks; no application test suite is in scope

**Target Platform**: Repository documentation, independent of consuming project platform

**Project Type**: Cross-project engineering documentation

**Performance Goals**: Not applicable; static documentation

**Constraints**: Follow the adopted constitution and standards guidance; scope XML documentation advice to .NET; do not include sensitive information in examples; preserve existing local workflow and standards navigation

**Scale/Scope**: Three documentation files: one new standard and two links; feature planning artefacts under `specs/009-comments-guidelines-standard/`

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **I. Simple architecture**: Pass. The change adds static guidance and two navigation links. It introduces no modules, dependencies, or runtime boundaries.
- **II. Clear code and focused changes**: Pass. The scope is limited to the three specified documentation files and their feature artefacts; public behaviour is unaffected.
- **III. Behaviour-focused testing**: Pass as not applicable to runtime behaviour. Validate the documentation content and local links directly; no application tests are warranted.
- **IV–VI. Failure handling, observability, and secure configuration**: No runtime or configuration surface changes. The standard itself must prohibit sensitive values in comments and examples (FR-007).
- **VII. Accurate documentation and responsible AI**: Pass when the guidance matches the Jira proposal and links resolve in this repository.
- **Workflow quality gates**: Define proportionate documentation checks in [quickstart.md](./quickstart.md). No exception is needed.

**Post-design gate**: Pass. Design remains documentation-only, introduces no contract or data migration, addresses applicable documentation and security requirements, and has no unresolved design clarification.

## Project Structure

### Documentation (this feature)

```text
specs/009-comments-guidelines-standard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── spec.md
```

### Source Code (repository root)

```text
docs/standards/
├── README.md                    # Add index entry
├── documentation-ai.md          # Add companion link
└── comments-guidelines.md       # New authoritative comments guidance
```

**Structure Decision**: Use the existing `docs/standards/` layout. The standard is a new topic document beside the existing documentation and AI guidance, and its two incoming links belong in the explicitly named existing navigation documents. No code or contract directories are affected.

## Scope and implementation approach

1. Create `docs/standards/comments-guidelines.md` from the Jira proposal, editing only for clarity and consistency while retaining all required guidance: purpose and placement of comments; useful API documentation; traceable TODOs and workarounds; stale comment maintenance; tests, scripts, configuration, examples, and sensitive information; .NET-only XML documentation; and Spec Kit artifact placement and references.
2. Add a concise entry to the standards index and a relevant link in documentation and AI guidance.
3. Review each changed paragraph against FR-001–FR-010 and the Jira acceptance criteria. Resolve each new or changed local Markdown link to an existing repository target.
4. Report documentation checks and any unavailable repository check accurately. Do not add unrelated changes or create runtime tests for static guidance.

## Boundaries and exclusions

- No public API, CLI, event, file-format, or runtime behaviour changes.
- No database, persistent state, dependency, deployment, or operational changes.
- No language-wide requirement beyond the ecosystem-conditional .NET XML documentation advice.
- No migration of the referenced Confluence source; the authorized target is repository documentation.

## Requirements-to-design mapping

| Requirement | Planned evidence |
| --- | --- |
| FR-001, FR-002, FR-005 | New standard at the required path; guidance on when, where, and how to maintain comments |
| FR-003 | API contract documentation guidance with XML documentation explicitly scoped to .NET |
| FR-004 | Traceable workaround and TODO guidance, including constraint and follow-up/removal verification |
| FR-006, FR-007 | Sections/examples for tests, scripts, configuration, and examples; explicit sensitive-value prohibition |
| FR-008 | Spec Kit requirements/contracts and design-rationale locations with optional nearby references |
| FR-009 | Index and documentation and AI links; local-link validation |
| FR-010 | Content review against constitution, documentation guidance, and standards index |

## Complexity Tracking

No constitution violations or added architecture complexity.
