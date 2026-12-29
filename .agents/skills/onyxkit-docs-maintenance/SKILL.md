---
name: onyxkit-docs-maintenance
description: Assess documentation impact and update repository guidance when CLI behaviour, setup, architecture, or support procedures change in Solution Bootstrapper CLI. Use when planning, implementing, or reviewing such changes, or when maintaining project documentation.
---

# Onyx Documentation Maintenance

Use the project's documentation standard (`docs/standards/onyxkit/documentation-ai.md`)
and delivery standard (`docs/standards/onyxkit/delivery-review.md`) where available.
If either is missing, record that gap and consult the Onyx Base Constitution's
[documentation principle](../../../docs/constitution/constitution.md#vii-accurate-documentation-and-responsible-ai-assistance)
and [delivery quality gates](../../../docs/constitution/constitution.md#development-workflow-and-quality-gates).

## Planning

Compare the proposed change with the README, relevant project decisions, and
feature contracts. Search existing guidance for affected commands, options,
paths, and examples. List the pages to update and how to verify them alongside
the proposed change.

## Implementation

Update the source of truth and link to it from related pages where needed.
Create a page or folder when there is material worth maintaining there. Check
changed local links against the repository, and run changed commands and
examples when the environment supports them. Compare any examples you cannot
run with the implementation and record which checks you could not run.

| Location | Content |
| --- | --- |
| `README.md` | Setup, CLI usage, common commands, and links to detailed guidance |
| `docs/architecture/` | Current system structure, dependencies, and integration boundaries |
| `docs/design/` | Detailed technical design maintainers need after delivery |
| `docs/decisions/` | Significant decisions, rationale, and superseding decisions |
| `docs/operations/` | Support, troubleshooting, deployment, and recovery procedures |
| `docs/api/` | Reference for supported interfaces when a dedicated reference is useful |
| `docs/standards/` | Engineering standards, updated through repository governance |
| `specs/<feature>/` | Feature requirements, contracts, plans, and verification evidence |

## Review

Report each instance of stale or missing guidance with the affected file and
the observable behaviour it should describe. Record the documentation impact
and any verification limits in the delivery summary.

## Examples

- For a new CLI switch, update README usage and the relevant feature contract.
  Update the project decision if the switch changes an architectural choice.
  Check the switch and its examples against CLI help and behaviour.
- If the scaffold layout or the guide it generates changes, check the consuming project's guide
  text in `src/Start-SolutionBootstrapper.ps1` against
  `specs/003-scaffold-folders/contracts/scaffold.md` and the README. Generate
  a scaffold when possible and check that its layout and guide agree. If the
  example paths have moved, find the current script and feature contract.
