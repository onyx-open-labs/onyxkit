# Validation Quickstart: Testing Guidelines Standard

## Prerequisites

- Work from the OnyxKit repository root on `feat/OK-12-testing-guidelines-standard`.
- Git is available. The OK-11 branch reference `feat/OK-11-error-handling-standard` is available for the merge-preview check.
- No runtime SDK or test service is needed for this Markdown-only change.

## Review the requirement mapping

Read `docs/standards/testing.md`, `docs/standards/README.md`, and `.agents/skills/onyx-standards/SKILL.md`.

Confirm that the topic addresses each item in `spec.md` FR-001–FR-009 and SC-002–SC-004, and that the two discovery links resolve to the same topic (FR-010 and SC-001). Confirm the critical-workflow requirement still explicitly calls for successful and failing paths. OK-12 must leave its existing bullet unchanged so the OK-11 error-handling cross-reference survives either merge order.

## Check links, examples, and whitespace

- Follow the two repository-relative links to `docs/standards/testing.md` from the index and skill.
- Check every Markdown cross-reference added by the standard and ensure examples do not imply a universal test runner or coverage threshold.
- Run `git diff --check`; expected result: no whitespace errors.
- Use an existing repository-approved Markdown/link check when available. Do not add a dependency solely for this documentation change.

## Preview both merge orders without changing branches

Use Git's read-only three-way merge preview (`git merge-tree`) for the OK-12 and `feat/OK-11-error-handling-standard` tips, then repeat with the two tips reversed. Use the merge base for the common ancestor. Expected result for both previews: no conflict. Inspect each merged tree's `docs/standards/testing.md` content and confirm it contains the OK-11 error-handling-standard link and all OK-12 guidance. These previews must not create commits, change the index, or modify either worktree.

## Scope of omitted checks

No application build, runtime test suite, performance test, or coverage measurement applies: the deliverables are Markdown guidance and navigation links. Report any unavailable link checker or merge reference as a validation limit rather than claiming it passed.
