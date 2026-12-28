# Research: OnyxKit Constitution

## Supported runtime and invocation

**Decision** — Target Spec Kit `1.5.2.dev0` at commit `571736d35db0f0611f2faf90bc0703f2eb632670`, Codex skills mode and PowerShell 7 on Windows. Provide `onyx.constitution` as the documented prompt and describe that intent in the Onyx skill metadata. Document `$onyxkit-constitution` as explicit Codex skill selection.

**Rationale** — The checkout’s init options, integration files and generated skill agree on this version and integration. The installed Specify package records the exact upstream commit. Codex uses a dollar-prefixed skill name to select `.agents/skills/<name>/SKILL.md`. The installed `$speckit-constitution` skill reads the resolver output, retains applicable project content and owns the constitution drafting workflow. Load and follow it in the same session with the maintainer’s original governance inputs, repository context and Onyx preflight decisions. [Pinned Spec Kit source](https://github.com/github/spec-kit/commit/571736d35db0f0611f2faf90bc0703f2eb632670) · [Codex integration](https://github.github.com/spec-kit/integrations/codex.html)

**Alternatives considered** — A floating Spec Kit main branch makes clean-room tests difficult to reproduce. A stable-version port or other agent integration needs separate compatibility evidence. A nested Codex process adds authentication and context transfer to a workflow already supported in the active session.

## Setup and template resolution

**Decision** — Use a small PowerShell initialiser for a previously configured repository. Copy the canonical policy from `docs/constitution/constitution.md` into the corresponding target path and materialise identical content at `.specify/templates/overrides/constitution-template.md`. Install the Onyx skill alongside the installed Spec Kit skill. Require a read-only preflight across all managed paths, report differing existing files, and allow identical reruns. Check for an existing preset or extension contribution to this template and report its precedence before any setup writes. Use the installed resolver during invocation and verify that its returned template is the installed Onyx base, with the expected version and content.

**Rationale** — The installed resolver checks project overrides first and reads the override directly. This keeps the policy source versioned once and delegates actual template resolution to Spec Kit. Comparing the result with the local base catches silent fallback to the core scaffold and drift between the local base and override. Setup leaves the live project constitution untouched. [Spec Kit preset precedence and constitution lifecycle](https://github.github.com/spec-kit/presets/overview.html#constitution-lifecycle)

**Alternatives considered** — An Onyx preset would provide managed layering and becomes useful when the toolkit distributes more components. It adds preset registration and composition dependencies to this single template, and a project override can still hide it. The bundled constitution-sync preset can rewrite eligible files during stack changes, which is unnecessary for this adoption flow. Copying directly to the live constitution during init would skip the authoring and review workflow.

## Preservation, amendments and repeat runs

**Decision** — Recognise an untouched scaffold from the Spec Kit baseline marker and a content match to the known core scaffold. Treat uncertain content as authored. Plan a proposed change against the current project, the verified base and the requested desired state before publishing. If a relative instruction has no stable target, resolve it into an explicit target with the maintainer before writing. Preserve confirmed records, preserve the original bytes for no-ops, and apply version and date changes only to an actual governance update. Start a new project constitution at v0.5.0 on first adoption and keep its version independent of the base thereafter.

**Rationale** — In this checkout the marker digest matches the core template and differs from the authored project file. The installed upstream skill normally emits a temporary Sync Impact Report and writes the file. An Onyx guard at its publication step prevents changes caused only by regenerated reports, date changes or formatting. Keep amendment rationale in the review result and, on actual amendment, the report. Merge to `main` controls adoption.

**Alternatives considered** — Placeholder detection alone can misclassify authored content. Comparing complete rendered drafts after assigning new dates can turn repeat runs into updates. A separate persisted request ledger would retain user input and would need its own lifecycle. Explicit desired-state amendments keep the document as the durable record.

## Safe publication and evidence

**Decision** — Handle prerequisite and policy failures before mutable handoff. Use the installed workflow for eligible drafts, verify the draft before its final write, and recheck the original file and resolved base before publishing a complete replacement. Document approval evidence and stop the entire proposal when a mandatory-rule conflict is unresolved. Keep diagnostics in the active session and report the stage, relevant path or affected rule and recovery action. Keep secrets and private project details out of diagnostics.

**Rationale** — A policy decision over natural-language inputs needs review of the request and resulting document. Path validation, baseline comparisons and publication checks can be automated, while a real Codex run in a disposable repository verifies that the prompt is routed and the native workflow behaves as intended.

**Alternatives considered** — Repairing the document after an unguarded write allows temporary bad state and can lose intervening edits. A separate Markdown policy engine duplicates the installed workflow and could give false confidence about semantic equivalence.

## Evidence and limits

- A temporary fixture verified that the checkout’s PowerShell resolver returned the core scaffold without an override and returned the exact Onyx base content once the override was installed.
- The current Specify launcher cannot execute its Python runtime under this workspace sandbox. Fresh initialisation and Codex workflow behaviour remain release verification in the [quickstart](./quickstart.md).
- The project constitution points to a standards index and standards skill that are absent from this checkout. Apply the available constitution and repository guidance for planning and record those missing dependencies for implementation readiness.
