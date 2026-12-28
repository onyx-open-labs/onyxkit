# Implementation Plan: Error-Handling Standard

**Branch**: `feat/OK-11-error-handling-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish technology-agnostic error-handling guidance for Onyx applications, APIs, CLIs, jobs, integrations, scripts, and automation. Integrate it with the standards index, logging and testing standards, and the Onyx standards skill. Keep caller-facing behavior tied to each project's existing contract, and explain safe diagnostics, bounded recovery, and feature-level verification without adding runtime dependencies or project-specific mechanisms.

## Technical Context

**Language/Version**: Not applicable; documentation applies across project types.

**Primary Dependencies**: None. The plan uses existing Markdown standards, Spec Kit artifacts, and repository conventions.

**Storage**: Not applicable; no managed data or persistence changes.

**Testing**: Documentation review, local-reference checks, requirement-to-guidance coverage, and `git diff --check`.

**Target Platform**: Onyx projects of any language, framework, or application type.

**Project Type**: Shared engineering documentation and Spec Kit planning artifacts.

**Performance Goals**: Not applicable.

**Constraints**: Preserve published API and CLI contracts; apply retry, cancellation, and dead-letter guidance only where supported; keep recommendations distinct from requirements; avoid prescribing one technology or recovery mechanism.

**Scale/Scope**: Add one shared standard and update four existing guidance entry points: the standards index, logging standard, testing standard, and Onyx standards skill. Do not change product code, project runtime behavior, dependencies, or other standards.

## Constitution Check

| Principle / gate | Assessment | Plan response |
|---|---|---|
| I. Proportionate Architecture and Explicit Boundaries | PASS | Documentation only; retain the existing standards layout and use links between related topics. |
| II. Clear Code and Focused Changes | PASS | No code or public runtime contract changes; limit edits to OK-11's named documentation surfaces and plan artifacts. |
| III. Behaviour-Focused Testing | PASS | No runtime behavior changes. Validate the guidance through requirement coverage, representative scenarios, references, and documentation checks. |
| IV. Safe Failure and Data Integrity | PASS | Make classification, safe boundary handling, bounded retry, duplicate protection, and partial recovery explicit in the standard. |
| V. Structured, Correlated and Safe Observability | PASS | Align diagnostic and correlation obligations with the logging standard; prohibit sensitive data in caller-facing errors and logs. |
| VI. Secure Configuration and Inputs | PASS | Address safe public details, protected-resource disclosure, input rejection, and startup validation without adding project-specific policy. |
| VII. Accurate Documentation and Responsible AI Assistance | PASS | Update linked guidance with the new source of truth and verify links, scope, and claims against the specification. |
| Quality gates and exceptions | PASS | No exception is needed. Use the applicable documentation checks in [quickstart.md](./quickstart.md) and report unavailable or skipped checks. |

## Project Structure

```text
docs/standards/
├── error-handling.md # new: shared error classification, caller safety, recovery, and verification guidance
├── README.md # changed: link to the new standard
├── logging.md # changed: align diagnostic boundary and correlation guidance
└── testing.md # changed: align failure-path verification guidance
.agents/skills/onyx-standards/
└── SKILL.md # changed: select error-handling guidance for external failures and recovery
specs/012-error-handling-standard/
├── research.md # new: planning decisions and verified baseline
├── plan.md # this plan
├── quickstart.md # new: documentation validation guide
└── contracts/
   └── standard-consumption.md # new: consumer-facing scope and requirements of the published guidance
```

**Structure Decision**: Keep the normative guidance in the existing standards topic directory and link it from the current index and relevant guidance surfaces. The feature introduces no data entity or runtime API; the contract artifact describes how projects consume the human-readable standard.

## Complexity Tracking

No constitution violations or exceptions were identified.
