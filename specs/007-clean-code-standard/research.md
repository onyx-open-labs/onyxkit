# Research: Clean Code Standard

## Decision: Treat this as a shared documentation standard

**Rationale**: OK-6 asks for version-controlled coding guidance across Onyx project types. The repository already has the standards index, a coding topic, specialist topics, and an Onyx standards skill. Its product is guidance and discoverability, not runtime behaviour.

**Alternatives considered**: Add a runtime analyzer or language-specific lint rules. Rejected because the issue asks for a cross-project standard and explicitly leaves project tooling to each consuming repository.

## Decision: Derive mandatory content from the constitution and label other advice as recommendations or examples

**Rationale**: The standards index says the constitution is authoritative and distinguishes requirements from recommended practice. The OK-6 proposal directly covers proportionate design, intent, visible effects, contracts, failure handling, async work, focused changes, and verification. Its C# details are applicable only to .NET projects.

**Alternatives considered**: Introduce new universal requirements for every language or tool. Rejected because the feature spec excludes new governance and project-specific tooling decisions.

## Decision: Reuse the existing index, skill, and specialist guidance

**Rationale**: `docs/standards/README.md` already links `coding.md`, and `.agents/skills/onyx-standards/SKILL.md` already routes coding and refactoring work there. Existing specialist pages cover architecture, testing, error handling, logging, security/configuration, and contracts/compatibility.

**Alternatives considered**: Duplicate specialist rules in the coding topic or create new topic pages. Rejected because duplication risks drift and OK-6 asks for links to available guidance.

## Decision: Validate with documentation walkthroughs and local-link review

**Rationale**: The success criteria ask for a focused refactor walkthrough, an intended contract change, a blocked-check case, a Spec Kit artifact walkthrough, and working links. This feature does not change executable behaviour, so runtime tests do not apply.

**Alternatives considered**: Add a code test suite or claim a runtime test result. Rejected because neither would validate this documentation-only deliverable.

## Open questions

None. The spec, current topic and index, standards skill, constitution, and OK-6 proposal provide the necessary scope and decisions.
