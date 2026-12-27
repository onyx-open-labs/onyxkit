# Research: Testing Guidelines Standard

## Decision: Extend the existing Markdown topic

**Rationale**: `docs/standards/testing.md` already holds the testing guidance. The standards index and `.agents/skills/onyx-standards/SKILL.md` already route readers to that canonical path, so the feature needs no new documentation surface or link destination.

**Alternatives considered**: A new topic file or duplicated content would create competing guidance and require redirects or extra navigation. Neither is needed.

## Decision: Preserve the critical workflow coverage bullet verbatim

**Rationale**: The OK-11 branch expands that specific requirement with an error-handling cross-reference. Keeping the existing sentence as an unchanged anchor and adding OK-12 detail in separate bullets or paragraphs allows the two independent changes to merge in either order and retains the error-handling guidance in PR #12.

**Alternatives considered**: Rewriting or combining that bullet with OK-12's new details would overlap the OK-11 edit and could conflict. Copying OK-11-only wording into this branch would duplicate another issue's change and is unnecessary.

## Decision: Validate documentation and merge behavior without runtime tests

**Rationale**: The scope consists only of Markdown. Requirement inspection, local link and example review, `git diff --check`, and read-only merge previews provide evidence appropriate to the change. No runtime, performance, or coverage percentage target is defined for this static guidance.

**Alternatives considered**: Build or application test execution would not exercise the changed files and adds no relevant evidence. An automated Markdown link checker may be used if the repository has an approved existing command; no new dependency is planned.

## Decision: No external contract or data model

**Rationale**: This feature defines contributor guidance rather than an API, CLI, event, schema, or persistent entity. Model the documentation surfaces and their links in [data-model.md](./data-model.md), and omit `contracts/`.

**Alternatives considered**: Treating prose sections as a public machine-readable contract would imply a consumer or format that the specification does not identify.
