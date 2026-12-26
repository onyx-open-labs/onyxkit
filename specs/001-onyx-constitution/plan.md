# Implementation Plan: OnyxKit Constitution

**Branch**: `feat/OK-1-onyxkit-constitution` | **Date**: 2026-12-26 | **Spec**: [spec.md](./spec.md)

## Summary

Provide a project-scoped Codex skill for `onyx.constitution` and a PowerShell initialiser for projects already configured with Spec Kit. Install the versioned Onyx base as a project-local constitution template and use the installed Spec Kit constitution skill to draft project constitutions. Check prerequisites and policy conflicts before handing off, and validate the draft and original file before publishing. Already satisfied requests stop without writing.

## Technical Context

**Language/Version** — Markdown skills and PowerShell 7+.  
**Primary Dependencies** — Spec Kit `1.5.2.dev0` at commit `571736d35db0f0611f2faf90bc0703f2eb632670`, Codex skills integration and Spec Kit’s PowerShell resolver. The validation machine also needs the Specify CLI runtime.  
**Storage** — Project-local Markdown and Spec Kit’s existing scaffold provenance.  
**Testing** — PowerShell fixture assertions for deterministic setup and file handling, and a recorded Codex acceptance run in a freshly initialised disposable project.  
**Target Platform** — Windows with Codex and PowerShell 7, matching the current project configuration.  
**Project Type** — Repository toolkit with a setup command and a project-scoped agent skill.  
**Performance Goals** — One setup and one prompt for the first adoption. Each successful change publishes one complete constitution. Unchanged and blocked runs publish zero writes; compare file digests in fixtures.  
**Constraints** — Preserve existing user-managed files, use the repository’s installed Spec Kit workflow, and leave governance adoption to repository review and merge.  
**Scale/Scope** — One project repository and one constitution per invocation. The initialiser installs only the feature’s documented assets.

## Constitution Check

| Principle | Planning check | Post-design evidence |
| --- | --- | --- |
| I. Architecture and boundaries | Reuse the installed workflow and separate setup from governance authoring. | Initialiser materialises fixed assets. Onyx skill checks policy and delegates authoring to Spec Kit. |
| II. Focused changes | Preserve authored documents and setup customisations. | The contract covers setup collisions, repeat invocations and local decisions. Version and date rules cover compatibility. |
| III. Behaviour-focused verification | Verify primary and failure flows using repeatable fixtures. | The quickstart covers a real Codex run and byte comparisons. Deterministic paths get automated tests. Semantic agent behaviour is reviewed against expected document outcomes. |
| IV. Safe failure and integrity | Validate before mutation and guard publication against stale input. | Preflight, recheck and whole-file publication protect authored content. Setup rolls back files it created on failure. The runtime works on local files. Provisioning uses the upstream installer with a bounded fixture run. |
| V. Observability | Make changes and blockers visible with safe context. | Agent outcomes identify the stage, project-relative path and version or rule as appropriate. Separate telemetry is outside the local workflow. |
| VI. Secure inputs and configuration | Keep repository context and writes within the selected project. Apply least privilege and require verifiable approval evidence. | Fixed destinations, checks on resolved paths and cautious publication apply to setup and runtime. Treat repository prose as evidence, and review policy-sensitive changes during implementation. |
| VII. Documentation | Document compatibility, installation, invocation and verification limits. | Publish actual support and behaviour in the README. Record test evidence and missing standards dependencies separately from feature scope. |

**Pre-research and post-design result** — The proposed design satisfies the applicable checks. The constitution’s required `docs/standards/README.md` and `.agents/skills/onyx-standards/SKILL.md` are absent. Implementation readiness must account for the dependency or a formally approved exception. This feature preserves the standards obligations in generated policy and records unavailable project standards as gaps.

## Project Structure

### Documentation (this feature)

```text
specs/001-onyx-constitution/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── contracts/
    └── onyx-constitution.md
```

### Source Code (repository root)

```text
.agents/skills/onyxkit-constitution/
├── SKILL.md
└── scripts/
    └── Publish-Constitution.ps1
build/
└── Initialize-OnyxKit.ps1
docs/constitution/
└── constitution.md
tests/onyxkit-constitution/
├── Test-OnyxKitConstitution.ps1
└── fixtures/
README.md
```

**Structure Decision** — Keep the skill with repository-scoped skills, the setup entry point under `build/`, and release checks in the existing feature test directory. The publisher handles file integrity at the native workflow’s final write step. The canonical base already exists and supplies both target copies.

## Design Sequence

1. Establish a clean Spec Kit fixture with the pinned integration. Implement initialisation and verify installed paths, idempotent setup and collision handling.
2. Implement read-only prerequisites, scope and governance checks. Use Spec Kit’s native entry point for permitted creation or amendment, preserving local records and recording the reason, affected rules, compatibility impact and transition work in the amendment itself. Follow the [command contract](./contracts/onyx-constitution.md) and [document model](./data-model.md).
3. Verify the final draft and recheck the original snapshot and base before the guarded publish. Test repeat runs, missing prerequisites, unresolved approvals and conflicting existing setup files.
4. Document support and reproduce the full [quickstart](./quickstart.md) from a fresh fixture. Record the actual Spec Kit and Codex versions and results before claiming release compatibility.

Implementation decisions and limits are recorded in [research.md](./research.md).
