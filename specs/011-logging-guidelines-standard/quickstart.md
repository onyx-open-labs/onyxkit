# Quickstart: Validate the Logging Guidelines Standard

## Prerequisites

- Check out `feat/OK-10-logging-guidelines-standard`.
- Review the feature requirements in [spec.md](./spec.md).

## Validate the documentation change

1. Confirm the standard exists at `docs/standards/logging.md`.
2. Confirm `docs/standards/README.md` links to the logging standard and `.agents/skills/onyx-standards/SKILL.md` selects that same path.
3. Review the standard against FR-003 through FR-014: event structure and naming, severity, correlation, bounded dimensions, exceptions, data safety, audit boundaries, applicable production controls, CLI output and Spec Kit guidance.
4. Check representative success, recoverable degradation and failure examples for stable fields, useful correlation and absence of sensitive values. Confirm audit and collection checks are conditional where policy or capability applies.
5. Resolve each changed local Markdown reference to an existing repository path. Check that no wording introduces a vendor, universal retention duration, unapproved policy or output-contract change.

## Expected outcome

The shared standard is discoverable through both requested entry points, all required topics are explicit, and reviewers can identify proportionate verification without a technology-specific implementation prescription. Report a Markdown/link checker as unavailable if the repository provides none; direct reference and content review remain required evidence.
