# Planning Research: README Guidelines Standard

## Decision: Use one cross-project topic document

**Decision**: Put the policy in `docs/standards/readme-guidelines.md` and link to it from the existing standards index and documentation and AI guidance.

**Rationale**: The specification names those paths, and the repository already organizes reusable guidance as topic documents under `docs/standards/`. The standards index is the topic navigation point; `documentation-ai.md` is the relevant documentation-maintenance guidance.

**Alternatives considered**: Expanding `documentation-ai.md` with the full README policy would mix distinct topics and duplicate the requested standalone standard. A new docs hierarchy is unnecessary.

## Decision: Keep the standard capability-aware and concise

**Decision**: Require core onboarding, configuration safety, navigation, and verification guidance while making deployment, support, CI, testing, and other project capabilities conditional.

**Rationale**: The specification explicitly covers multiple project types and permits a short README for a small library or script. The constitution and documentation guidance require accuracy against actual project behavior and proportionate verification.

**Alternatives considered**: Requiring every section for every project would produce irrelevant or inaccurate guidance for projects without deployment, support channels, CI, or tests. A minimal overview alone would not meet first-use and security requirements.

## Decision: Reuse current repository links and existing maintenance workflow

**Decision**: Reference the actual configured agent instructions and relevant Spec Kit artifacts, keep details in their authoritative pages, and require changed-link checks. Direct README-impact assessment to use `onyx-docs-maintenance` with the new standard.

**Rationale**: FR-005, FR-009, and FR-011 require navigation without duplicating maintained procedures. The repository's documentation-maintenance skill already assigns authoritative content to README, standards, and feature-spec paths.

**Alternatives considered**: Copying procedures into the README risks drift. Introducing a new validation dependency is unnecessary for three static documents; the repository has no documented link-check command in its build or CI paths.

## Decision: Do not add a data model or contract

**Decision**: Treat this as static policy documentation with no data model or consumer-facing interface contract.

**Rationale**: The specification introduces no entity, API, CLI, schema, or UI. It explicitly bounds the work to documentation and references.

**Alternatives considered**: Creating empty design artefacts would add no requirement coverage or implementation value.

## Planning constraints

- The local feature constitution is version 0.5.0 and the working branch's standards index cites the same base. The repository `main` baseline does not contain `docs/standards/README.md` or `docs/constitution/constitution.md`, so adoption of these local standards on `main` cannot be confirmed. Apply the available local guidance for planning and treat it as a proposal pending merge.
- No `.spec-context.json` was present for this feature, so Companion size defaults to `normal`; the selected design is still documentation-only.
- The Companion metadata scripts require `python3`, which is unavailable in this environment. Per the Companion instructions, context recording is skipped; no context file was edited manually.
