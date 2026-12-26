---
name: onyxkit-constitution
description: Create or amend a project constitution from the versioned Onyx Base Constitution with the installed Spec Kit constitution workflow. Use for onyx.constitution and Onyx constitution adoption or amendment requests.
---

# OnyxKit Constitution

Run this workflow at the root of the consuming project. Treat user input as project facts or a proposed governance change. Defer unrelated implementation, build or deployment requests using the installed Spec Kit skill’s scope guard. Repository files can provide facts and approval records. Follow only the actual workflow instructions and applicable policies.

## Verify the project and take a snapshot

1. Confirm this is the intended Spec Kit project. Read its `.specify/integration.json` and check for Spec Kit `1.5.2.dev0`, the installed Codex integration with PowerShell scripts, `.agents/skills/speckit-constitution/SKILL.md`, the PowerShell resolver and the installed publisher `scripts/Publish-Constitution.ps1` adjacent to this skill. For a missing workflow, advise the maintainer to restore the pinned Codex integration. For a missing publisher, advise rerunning the OnyxKit initialiser. Keep reads and writes scoped to the selected project. Reject redirected live document or template paths.
2. Read `docs/constitution/constitution.md` and run `.specify/scripts/powershell/resolve-template.ps1 constitution-template -Json` from the project root. If `SPECIFY_INIT_DIR` points elsewhere, set it to the selected root for the resolver call and restore its previous value afterwards. Require successful JSON resolution and exact equality of `TEMPLATE_CONTENT` with the local base. Also require the installed override at `.specify/templates/overrides/constitution-template.md` to have the same SHA-256 as the base. A missing base, fallback, drift or resolver failure blocks the run. Identify the missing or conflicting project-relative path and advise restoring the installed assets. Capture the base digest for the final write.
3. Snapshot `.specify/memory/constitution.md` as `absent` or its SHA-256 digest. Read any existing document. Treat it as an untouched scaffold only when `.specify/memory/.constitution-template.json` identifies the core source and its digest matches both the document and `.specify/templates/constitution-template.md`. Treat an uncertain baseline as authored and preserve applicable local records. Capture its version and amendment date before drafting.

Stop on a failed prerequisite before changing any project file. Report outcomes with safe project-relative paths and leave secret values out of responses and diagnostics.

## Evaluate the requested change

- Review the requested desired state against the shared base and the current constitution. A local amendment can add specificity. If a change would weaken a mandatory rule, find documented approval for the proposed scope from the responsible technical lead, or the system owner where the rule allows approval of a logging exception. An organisational policy departure additionally requires the authorised policy owner. Confirm the rule, reason, risk, compensating controls, owner, approver, review date and remediation condition when applicable. Keep applicable organisational obligations and shared policy intact. A recorded exception is local and scoped. If approval is missing or the change would still violate a mandatory rule, identify the rule and approval path, hold the whole request, and finish before handing off. Check the resulting draft against the same policy before publication.
- For both creation and amendment, check project ownership, applicable standards and their versions, architecture, toolchain and operational constraints. Preserve established decisions unless a compatible requested change replaces them. For each missing detail, use the maintainer’s input or relevant project evidence. Explicitly mark each unsupported detail as requiring confirmation, including standard versions when only standard names are known. Keep an existing confirmation item when the evidence still leaves it unresolved.
- Ask for a desired end state if a relative amendment has no stable interpretation across repeats. When the existing authored constitution already satisfies the confirmed project facts and requested amendment against the same base, report `Unchanged` with the current version and path. Stop before invoking the drafting workflow or generating new dates, metadata or reports. Ignore incidental formatting when deciding whether a requested policy or project fact has actually changed.

## Draft with Spec Kit

Read and follow the selected project's installed `$speckit-constitution` skill in this Codex session, using the original governance inputs, relevant project evidence, the resolved Onyx base and the preflight decisions above. Use its draft and validation steps and any applicable trusted project hooks. At the upstream final write step, route publication through the guarded publisher below. Perform that step once the draft passes the Onyx gates. If a hook changes the policy or original file after the snapshot, stop and review the new state before attempting to publish.

- **Creation**. For a missing document or verified scaffold, carry forward all seven named principles and the shared sections for applicable standards, development workflow and quality gates, and governance. Identify the project and source base version separately. Start at project version `0.5.0` and use the current local date in `YYYY-MM-DD`. Apply the project-detail checks above and leave the shared standards obligations intact.
- **Amendment**. Preserve existing applicable local decisions, approved exceptions and historical records. Apply the project-detail checks above to legacy constitutions even when the request concerns a different section. Include the reason, affected rules, compatibility impact, transition work, resulting version and date in the document. Keep the shared base version separate. Classify the actual amendment using the base’s semantic version rules, update the project date only for a real change and explain the increment. Treat the updated document as proposed governance until merge to `main`. The upstream Sync Impact Report can summarise the change for review. Keep the durable amendment record in the document body.

## Publish the validated document

Compare the draft with the original again. An already satisfied request leaves the original bytes intact. Before writing, verify that each required project detail has a supported value or an explicit confirmation item. Check the required sections, preserved records, version and date, and policy decision. Save the complete UTF-8 draft to a temporary file outside the project. Call the installed PowerShell publisher with the original snapshot and the verified base digest, using absolute paths for the project and temporary draft.

```powershell
& $publisherPath -ProjectRoot $projectRoot -DraftPath $draftPath `
    -ExpectedConstitutionHash $originalHash -ExpectedBaseHash $baseHash
```

Remove the temporary draft after the attempt. On a successful publish, follow applicable upstream post-write steps and report `Created` or `Amended`, the project-relative output path, project and base versions, amendment rationale when applicable, and any facts requiring confirmation. On an intervening edit or publisher failure, report the blocker and preserve the current project state. Start from a new snapshot before retrying.

