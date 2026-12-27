# Quickstart: Validate the Error-Handling Standard

This is a documentation-only change. Run these checks from the repository root after the standard and its integrations are written.

## Prerequisites

- The repository checkout contains the OK-11 feature files.
- PowerShell and Git are available. `rg` is used for reference searches when installed.

## Validate scope and requirement coverage

1. Review `docs/standards/error-handling.md` against FR-001 through FR-011 in [spec.md](./spec.md) and [contracts/standard-consumption.md](./contracts/standard-consumption.md). Confirm that all requirements are represented and recommendations are identified as recommendations.
2. Review all eight acceptance scenarios and six edge cases in `spec.md` against the new guidance. For each, identify the expected outcome, responsible boundary, safe diagnostics, and recovery or verification path as applicable.
3. Follow the error-handling references in `docs/standards/README.md` and `.agents/skills/onyx-standards/SKILL.md`; confirm each resolves to `docs/standards/error-handling.md`.
4. Compare the new guidance with `docs/standards/logging.md` and `docs/standards/testing.md`. Confirm diagnostic, correlation, sensitive-data, failure-path, and documentation-only validation language agrees.

## Check the patch

Run:

```powershell
git diff --check
git diff -- docs/standards/README.md docs/standards/logging.md docs/standards/testing.md .agents/skills/onyx-standards/SKILL.md docs/standards/error-handling.md
```

If `rg` is installed, check that the index and skill references name the destination:

```powershell
rg -n "error-handling\.md" docs/standards/README.md .agents/skills/onyx-standards/SKILL.md
```

Expected outcome: the reference search shows the new topic link in both entry points, `git diff --check` reports no whitespace errors, and the manual review can trace every FR and acceptance scenario to guidance. Record any unavailable check and why it could not run.
