# README Standard Validation Guide

Use this guide when the standard and its references are implemented. Run checks from the repository root and record any check that cannot be completed.

## Prerequisites

- A checkout with `docs/standards/readme-guidelines.md`, `docs/standards/README.md`, and `docs/standards/documentation-ai.md` present.
- A working tree that contains the final documentation changes.

## Validate standard coverage

1. Review the new standard against FR-002–FR-009 and FR-011. Confirm that each area is explicit and capability-aware, including a concise README for small projects, safe configuration examples, configured agent instructions, and Spec Kit artifact boundaries.
2. Confirm that FR-001, FR-010, and FR-012 are met by the standard path, both references, and consistency with the constitution and documentation guidance.
3. Map each Jira acceptance criterion to at least one functional requirement and record the corresponding changed section.

**Expected result**: Every required content area and acceptance criterion has a clear location in the standard or one of its two reference pages. Conditional guidance is not presented as universally available project capability.

## Validate local links

1. Inspect every new or changed local link in the three documentation files.
2. Resolve each target from the linking file's directory and confirm that the target exists with the same case as the link.
3. Confirm both links to `readme-guidelines.md` resolve to `docs/standards/readme-guidelines.md`.

**Expected result**: All changed local links resolve to their intended repository documents. External URLs are not treated as local-path checks.

## Review verification limits

Check the standard's examples against repository files, manifests, supported scripts, CI, and configured agent instructions where an example makes a concrete claim. Run commands only when they are relevant and safe in the available environment. In the delivery summary, report which commands or examples were checked, and identify missing tooling or maintainer inputs.

No application build or test command is required for this documentation-only change.
