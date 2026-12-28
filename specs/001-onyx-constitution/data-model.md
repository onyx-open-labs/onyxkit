# Data Model: OnyxKit Constitution

The workflow uses repository-local Markdown and existing Spec Kit metadata. Required values can be recorded as explicit confirmation items when evidence is missing.

## Shared Onyx base

- **Identity** — `docs/constitution/constitution.md`, base version and base amendment date. Initial values are v0.5.0 and 2026-12-23.
- **Content** — Seven named core principles, engineering standards obligations, development workflow and quality gates, and governance. The installed resolver must return the same policy content as the local base.
- **Relationship** — A project constitution records the source base version alongside its own independent amendment metadata.

## Project constitution

- **Identity** — `.specify/memory/constitution.md` in the selected project. The read snapshot records file absence or exact bytes, which supports change detection and preservation checks.
- **Governance fields** — Project name, project semantic version, amendment date in `YYYY-MM-DD`, source base version and shared governance sections. Initial adoption uses project version v0.5.0. The project amendment date records when the content was prepared. Governance takes effect when merged to `main`.
- **Project decision** — Category, supported value and evidence reference where useful, or an explicit confirmation item. Required categories are ownership, applicable standards and versions, architecture, toolchain and operational constraints. For a new value, use the maintainer’s input or repository evidence. Preserve existing applicable decisions unless a compatible, requested amendment changes them.
- **Authorised exception** — Affected rule, reason, risk, compensating controls, owner, approver, review date and remediation condition when applicable. Approval evidence must identify the applicable authority. A request alone supplies no approval evidence.
- **Amendment record** — Reason, affected rules, compatibility impact, transition work, resulting version and amendment date. Store those fields in the amended document. Spec Kit’s temporary Sync Impact Report can summarise them for review. Existing applicable exceptions and decisions survive the update.

## State transitions

| Current state | Requested outcome | Next state |
| --- | --- | --- |
| Missing or verified untouched scaffold | Valid creation | Authored proposal with the shared baseline and the project decisions or confirmation items. |
| Authored | Permitted change that alters the desired policy or project facts | Amended proposal with a major, minor or patch version increment and the new date. |
| Authored | Existing document already fulfils the desired outcome | Identical file, version and amendment date. |
| Any | Missing prerequisite, unresolved policy conflict or changed file snapshot | Prior file state preserved by this invocation. Report the blocker or intervening edit. |
| Authored proposal | Review and merge to `main` | Effective governance according to normal repository history. |

Use recorded scaffold provenance with the known core scaffold as corroboration. If evidence is uncertain, treat the existing document as authored. For a mixed amendment, block publication of the full request while any conflict remains unresolved.
