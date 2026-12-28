# Implementation Plan: Testing Guidelines Standard

**Branch**: `feat/OK-12-testing-guidelines-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish a cross-stack behaviour-focused testing standard at `docs/standards/testing.md`, while preserving the existing critical-workflow success/failure requirement as an unchanged paragraph anchor. Add the topic to the standards index and keep the `onyx-standards` skill's testing link on the same canonical path. The change is documentation-only: no runtime behaviour, public API, persistent state, dependencies, or test framework changes are required. Plan review will check requirement coverage and both navigation links, Markdown hygiene, and read-only merge previews against OK-11 in either merge order.

## Technical Context

**Language/Version**: Markdown documentation; no language runtime change

**Primary Dependencies**: Existing repository documentation, Spec Kit assets, and Git; no new dependencies

**Storage**: Markdown files in the Git repository; no runtime or persistent application data

**Testing**: Documentation review against FR-001–FR-010 and SC-001–SC-004; local-link and example review; `git diff --check`; read-only three-way merge previews with OK-11

**Target Platform**: Git-hosted OnyxKit repository and contributor tooling; cross-stack guidance

**Project Type**: Documentation and engineering-standard maintenance

**Performance Goals**: Not applicable; this change defines no runtime behaviour or performance target

**Constraints**: Preserve the current requirement bullet verbatim: “Test observable behaviour and keep tests deterministic, independent and repeatable. Cover successful and failing paths through critical workflows.” Add broader guidance in separate bullets or paragraphs so OK-11 can expand this anchor with its error-handling cross-reference without an overlapping edit. Keep all navigation pointing to `docs/standards/testing.md`. Do not introduce universal coverage thresholds, stack assumptions, new tooling, or implementation-phase work.

**Scale/Scope**: Three documentation surfaces: the testing topic, standards index, and `onyx-standards` skill. Plan artifacts stay under `specs/013-testing-guidelines-standard/`.

## Constitution Check

*Gate before research: PASS.* Scope is a focused documentation update with no runtime architecture or dependency changes (Principles I and II). The content records behaviour-oriented verification, success and failure on critical workflows, and proportionate alternatives (Principle III). It does not change failure handling or application diagnostics (Principles IV and V), input or secret boundaries (Principle VI), or project execution controls. The proposed standard and its navigation must accurately describe existing guidance and remain cross-stack (Principle VII). Applicable quality gates are documentation review, link/example checks, and merge compatibility evidence.

*Post-design gate: PASS.* The design uses the existing standards topic and index/skill navigation, adds no contracts, data migrations, dependencies, or nonfunctional targets, and preserves the existing critical-path requirement as a merge anchor. All relevant requirements have a planned inspection or validation check. No exception or unresolved clarification is required.

## Research Summary

See [research.md](./research.md). Repository evidence resolves the relevant choices: the target topic and both navigation surfaces already exist, the project uses Markdown for standards, and Git is available for a read-only merge preview. No external research or additional dependency is needed.

## Project Structure

### Documentation (this feature)

```text
specs/013-testing-guidelines-standard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── spec.md
```

### Source documentation (repository root)

```text
docs/standards/
├── README.md                 # topic index link
└── testing.md                # canonical testing standard
.agents/skills/onyx-standards/
└── SKILL.md                  # testing topic link
```

**Structure Decision**: Update the existing topic and its two existing discovery links. Keep feature planning artifacts together in the assigned Spec Kit feature directory. The change does not create a new documentation hierarchy or add a `contracts/` directory because it changes no external interface or machine-readable contract.

## Design Decisions

1. **Keep the critical-workflow requirement as a stable text anchor.** Leave the existing bullet about observable behaviour, deterministic independent repeatable tests, and successful and failing critical paths unchanged in OK-12. Add the expanded test-scope, regression, repeatability, quarantine, reporting, and Spec Kit guidance in other bullets or paragraphs. This allows OK-11's edit of that one bullet, including its error-handling-standard cross-reference, to merge cleanly with the independent OK-12 additions in either order.
2. **Use one canonical topic path.** The standards index and skill link to `docs/standards/testing.md`; do not duplicate the topic or add redirects.
3. **Document proportionate evidence, not a universal threshold.** Coverage is a way to find risk gaps; project-specific adopted thresholds remain local decisions.
4. **Keep contracts and implementation out of scope.** This is static contributor guidance. There is no external API, runtime entity, or application behavior to model.

## Validation Plan

- Inspect each standard section against FR-001–FR-009 and SC-002–SC-004; inspect the index and skill paths against FR-010 and SC-001.
- Confirm that success and failure coverage through critical workflows remains explicit and the preserved bullet was not rewritten on OK-12.
- Review cross-references, Markdown examples, and affected local links. Run `git diff --check`.
- Preview the merge of OK-12 and `feat/OK-11-error-handling-standard` using read-only three-way merge checks in both argument orders. Require no conflict and verify the combined testing standard retains the OK-11 error-handling cross-reference and the OK-12 additions. Do not checkout, merge, or modify either topic branch as part of this phase.
- Runtime builds and automated application tests are not applicable because the scope changes only Markdown. If implementation later changes executable assets, reassess and add the checks required by those assets.

## Complexity Tracking

No constitution violations or added complexity.
