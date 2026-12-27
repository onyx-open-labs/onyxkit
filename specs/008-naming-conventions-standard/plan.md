# Implementation Plan: Naming Conventions Standard

**Branch**: `feat/OK-7-naming-conventions-standard` | **Date**: 2026-12-27 | **Spec**: [spec.md](./spec.md)

## Summary

Publish a repository-wide naming conventions standard at `docs/standards/naming-conventions.md`, link it from the standards index and coding standard, and verify the guidance and repository-relative links against OK-7. Keep the document ecosystem-neutral at its core, scope C# examples explicitly to .NET, and explain the compatibility review and Spec Kit artifact updates needed for intentional public renames.

## Technical Context

**Language/Version**: Markdown documentation; repository workflows target Windows with PowerShell 7 or later (no application language applies)
**Primary Dependencies**: Existing Onyx constitution, standards pages, and Spec Kit `1.5.2.dev0` documentation workflow; no new dependency
**Storage**: None; repository documentation only
**Testing**: Documentation review and repository-relative Markdown link checks; no runtime tests
**Target Platform**: Git repository documentation consumed across supported Onyx ecosystems
**Project Type**: Engineering standards documentation in a Spec Kit repository
**Performance Goals**: Not applicable; no runtime behavior changes
**Constraints**: Preserve the constitution authority/adoption model, existing standards structure, and established ecosystem conventions. Label .NET-specific examples. Keep scope to the new standard and the two discoverability links.
**Scale/Scope**: Three documentation locations: the new naming standard, standards index, and coding standard; no source code, API, schema, or dependency changes.

## Constitution Check

**Pre-design gate: PASS.**

- Principle I: documentation-only change; no new layers, dependencies, or architecture boundaries.
- Principle II: keep changes focused and preserve existing guidance; clearly identify effects and compatibility concerns for intentional public-name changes.
- Principle III: verify the observable documentation outcome with link and content checks; runtime tests do not apply.
- Principles IV–VI: no runtime operations, data changes, external calls, secrets, or security boundary changes are introduced.
- Principle VII: keep the standard accurate, align it with approved requirements and local guidance, and report verification limits.
- Development workflow and quality gates: plan measurable checks for all requirements and the three intended document locations. No performance or operational target applies.
- Governance: preserve MUST/SHOULD authority and adoption language; treat this branch's standard edits as proposals until merged to `main`.

No exception or complexity justification is required.

## Design Decisions

1. **Add one companion topic page and two direct links.** The authoritative guidance lives in `docs/standards/naming-conventions.md`; `docs/standards/README.md` and `docs/standards/coding.md` remain entry points. This meets discoverability without duplicating the standard.
2. **Keep general guidance ecosystem-neutral.** State that supported language/toolchain and repository conventions govern casing, paths, and tests. Put C# project, namespace, identifier, and test examples in a clearly labeled .NET section.
3. **Treat externally depended-on names as contracts.** For deliberate changes, identify consumers and references, assess compatibility and migration/alias needs, then align tests, documentation, and relevant Spec Kit specification/contract artifacts. No contract file is needed for this documentation-only feature.
4. **Verify documentation outcomes directly.** Review coverage against FR-001–FR-009 and acceptance scenarios; check that both new repository-relative links resolve to the intended file and inspect casing-sensitive references. Do not add runtime code or dependencies.

## Project Structure

### Documentation (this feature)

```text
specs/008-naming-conventions-standard/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── spec.md
```

No `contracts/` directory is planned: the feature changes shared repository guidance and introduces no public software interface or feature-specific contract format.

### Source Code (repository root)

```text
docs/standards/
├── README.md                    # standards index; add naming-standard link
├── coding.md                    # coding guidance; add companion link
└── naming-conventions.md        # new standard
```

No source or test directory changes are planned.

**Structure Decision**: Keep the standard beside existing topic pages under `docs/standards/`; update only the two existing discovery pages. Keep feature design and validation artifacts in the active Spec Kit directory.

## Complexity Tracking

No constitution violations or added architectural complexity.

## Validation Plan

- Check the naming page covers domain terminology, intent and side effects, casing and paths, test names, ecosystem/local conventions, public-name compatibility, and Spec Kit alignment.
- Confirm every .NET-specific convention is inside an explicitly .NET-scoped section or example.
- Confirm the standards index and coding page link directly to `./naming-conventions.md` and the target exists with matching case.
- Review proposed standard authority and wording against constitution version 0.5.0 and relevant repository standards; confirm the relevant `main` baseline before implementation if available.
- Report link/content checks actually run; no build or runtime test is applicable.
