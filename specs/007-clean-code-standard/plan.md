# Implementation Plan: Clean Code Standard

**Branch**: `feat/OK-6-clean-code-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Expand `docs/standards/coding.md` into the shared, stack-neutral coding baseline proposed by Jira OK-6. Organize it around proportionate design, visible intent and effects, explicit contracts and failure behaviour, and focused verification. Label the supplied C# example as stack-specific. Keep the existing standards index and Onyx standards skill links as discovery paths, and link to the existing architecture, testing, logging, error handling, security, and compatibility topics.

## Technical Context

**Language/Version**: Markdown; no production language selected

**Primary Dependencies**: Existing Onyx standards index, standards topics, constitution, and Onyx standards skill; no new dependency

**Storage**: N/A

**Testing**: Documentation review and local Markdown link checks; no runtime test suite applies

**Target Platform**: Onyx repositories of any project type; this feature changes the OnyxKit standards documentation

**Project Type**: Shared engineering standards documentation

**Performance Goals**: N/A

**Constraints**: Retain the standards index authority/adoption model; requirements derive from the proposed OK-6 scope and constitution 0.5.0; distinguish shared requirements from recommendations and labelled stack examples; remain within the coding topic and its discovery references

**Scale/Scope**: One coding topic covering production code, tests, scripts, tooling, examples, refactoring, contracts, and verification across project types

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **I. Proportionate architecture and explicit boundaries**: Pass. This is a documentation-only change; no software layers, dependencies, or interfaces are added.
- **II. Clear code and focused changes**: Pass. The change is limited to the coding topic and its existing discovery paths. Guidance preserves observable behaviour and requires deliberate compatibility assessment for intended public contract or persistent-data changes.
- **III. Behaviour-focused testing**: Pass. The topic will call for deterministic, behaviour-focused and practical regression tests for behaviour changes, while documenting reasons and alternative evidence when automation is impractical. Documentation validation will check links and examples.
- **IV. Safe failure and data integrity**: Pass. The topic will cover explicit failure handling, preserved causes, visible partial failure, and relevant specialist guidance. No operational code or data is changed.
- **V. Structured, correlated and safe observability**: Pass. The topic will direct readers to the logging guidance and include safe diagnostic handling without duplicating specialist rules.
- **VI. Secure configuration and inputs**: Pass. The topic will cover boundary input validation, domain invariants, configuration, and the security topic.
- **VII. Accurate documentation and responsible AI assistance**: Pass. The topic applies to contributors and AI assistants, labels examples by stack, and keeps Spec Kit artifact responsibilities accurate.
- **Measurable criteria and exceptions**: Pass. The feature spec supplies five measurable success criteria. No policy exception is needed.

## Project Structure

### Documentation (this feature)

```text
specs/007-clean-code-standard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── tasks.md                 # Created by the tasks workflow, not this plan
```

### Source Content (repository root)

```text
docs/standards/
├── README.md                # Existing coding-topic index entry
├── coding.md                # Expanded by this feature
├── repository-architecture.md
├── testing.md
├── error-handling.md
├── logging.md
├── configuration-security.md
└── contracts-compatibility.md

.agents/skills/onyx-standards/
└── SKILL.md                 # Existing coding-topic entry point
```

**Structure Decision**: Update the existing `docs/standards/coding.md` in place. Preserve the current `Coding` topic entry in `docs/standards/README.md` and the coding row in `.agents/skills/onyx-standards/SKILL.md`; both already resolve to the topic. Link from the topic to specialist pages that exist in this repository. Do not add code, tests, a new dependency, or a contract directory.

## Complexity Tracking

No constitution violations or complexity exceptions.
