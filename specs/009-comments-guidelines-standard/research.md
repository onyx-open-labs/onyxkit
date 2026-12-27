# Research: Comments Guidelines Standard

**Feature**: [spec.md](./spec.md)

**Date**: 2026-12-27

## Decisions

### Keep the standard in the existing standards topic directory

- **Decision**: Add `docs/standards/comments-guidelines.md`; link from the standards index and `docs/standards/documentation-ai.md`.
- **Rationale**: Jira OK-8 names these paths, the standards index lists topic documents, and the current documentation and AI guidance directs readers to authoritative documentation. This preserves the existing navigation model.
- **Alternatives considered**: Add the content to the documentation and AI page; rejected because the issue explicitly calls for a companion standard at a dedicated path. Add a separate architecture decision record; rejected because this is topic guidance rather than a significant architecture choice.

### Treat Jira's proposed standard as the content source

- **Decision**: Use the proposed text in OK-8 as the baseline, retaining its cross-project scope and required content while editing for clarity.
- **Rationale**: The specification records this as the intended policy source and maps the Jira acceptance criteria to functional requirements. Related Jira OK-5 and OK-6 are complete and establish repository expectations for standards discovery, adoption, and Spec Kit artifact placement.
- **Alternatives considered**: Derive new policy beyond the proposal; rejected because it would expand the authorized scope and could conflict with adopted guidance.

### Validate static documentation directly

- **Decision**: Use a requirement-to-content review and local Markdown link checks; do not add or run application tests for a static documentation change.
- **Rationale**: The feature changes no executable behaviour. The constitution and delivery guidance require evidence proportionate to impact, and the documentation guidance calls for checking changed links and examples.
- **Alternatives considered**: Run all application builds and tests; rejected as unrelated to the changed surface unless repository CI defines a documentation check that requires them.

## Research findings

- The repository index is `docs/standards/README.md`, which lists one Markdown topic per standard.
- `docs/standards/documentation-ai.md` covers accurate documentation, context inspection, and reporting verification limits; it is the requested companion location.
- The Jira proposal already includes the required cross-project content, an example, and the distinction between specifications/contracts and design rationale.
- The repository constitution is version 0.5.0. The standards index identifies that constitution as baseline authority and says proposals become adopted on merge to `main`.
- The available local `main` ref does not contain `docs/standards/README.md`, so the current standards pages cannot be confirmed as an adopted `main` baseline from this checkout. Treat this branch's topic guidance as proposed pending merge, per the constitution.
- Jira OK-5 (onyx-standards skill) and OK-6 (clean-code standard) were reachable and marked Done. They support using the local index/constitution and Spec Kit artifacts as sources of guidance.
- A Confluence read attempt for the source URL was rejected by connector schema validation because the required `cloudId` argument was not accepted by that invocation. The Jira issue contains the proposed source text, so this did not leave a content decision unresolved; Confluence contents were not independently verified in this phase.

## Open questions

None. Link resolution and final document review are implementation validation items, not unresolved design choices.
