# OnyxKit — Jira-integrated Spec Kit workflow

**Status:** Draft for review  
**Date:** 2026-12-29  
**Scope:** OnyxKit workflow skills, reporting and Git management  
**Target:** Windows / PowerShell 7+, Codex, installed Spec Kit and Jira Cloud

## 1. Purpose

Extend Spec Kit with independently callable OnyxKit skills that coordinate the software delivery lifecycle, maintain Jira as the work-tracking system, manage Git branches safely and report the effort and estimated cost of each AI-assisted phase.

The workflow is intended for individual developers and small engineering teams. It must support interactive, human-controlled development as well as the existing unattended `onyxkit-build` orchestration, without requiring separate Jira statuses for individual Spec Kit phases.

### Objectives

- Start, resume and complete development work against a Jira issue without repeatedly supplying its requirements or repository context.
- Retain Spec Kit as the authoritative source of specification, plan and implementation tasks; use Jira for requirements intake, progress, review and delivery evidence.
- Delegate phase execution to specialized sub-agents with proportionate model capability and reasoning effort.
- Publish consistent, auditable phase reports and notify the responsible engineer when work needs attention or a phase finishes.
- Measure attributable token usage and estimate API-equivalent costs in Australian dollars (AUD).
- Preserve engineering review, UAT, branch protection and release approvals.

## 2. Scope and command set

Each lifecycle stage is a standalone skill. `onyxkit-build` is the parent orchestrator for all stages, including StartBuild and EndBuild, not an additional development phase. Names in the first column are user-facing; the second column identifies the proposed Codex skill entry point. SDD stages wrap the installed Spec Kit skills rather than copying or modifying their instructions.

| Command | Skill | Purpose |
|---|---|---|
| OnyxKit Build | `$onyxkit-build` | Orchestrate all stages in manual, semi or auto (default) mode. |
| OnyxKit StartBuild | `$onyxkit-start-build` | Associate a Jira issue with the repository and create or explicitly resume its branch. |
| OnyxKit Specify | `$onyxkit-specify` | Execute `$speckit-specify`. |
| OnyxKit Clarify | `$onyxkit-clarify` | Execute `$speckit-clarify`. |
| OnyxKit Plan | `$onyxkit-plan` | Execute `$speckit-plan`. |
| OnyxKit Tasks | `$onyxkit-tasks` | Execute `$speckit-tasks`. |
| OnyxKit Analyse | `$onyxkit-analyse` | Execute `$speckit-analyze` (the installed command uses US spelling). |
| OnyxKit Implement | `$onyxkit-implement` | Execute `$speckit-implement`. |
| OnyxKit Converge | `$onyxkit-converge` | Execute `$speckit-converge` and verify readiness for review. |
| OnyxKit Gitflow | `$onyxkit-gitflow` | Recommend and execute a user-approved Git delivery action. |
| OnyxKit EndBuild | `$onyxkit-end-build` | Verify closure conditions and close the Jira issue with consolidated usage reporting. |

`Tasks` is included as an explicit additional phase because the installed Analyse, Implement and Converge commands require its output. Clarify precedes Plan; it may be skipped only by an explicit, recorded decision consistent with Spec Kit guidance.

### Existing capabilities to retain

- `onyxkit-build`: sequential orchestration and ordered Jira backlog processing. Refactor it to call the same phase contracts rather than maintain a second implementation of phase logic.
- `onyxkit-usage-reporting`: authoritative telemetry validation, attribution, cost calculation and aggregation. Extend its reporting contract for AUD and phase publication.
- `onyxkit-conventional-commits`, `onyxkit-semantic-versioning`, `onyxkit-standards` and `onyxkit-docs-maintenance`: reuse when applicable.
- Spec Kit extension hooks and Companion metadata, including the existing verified Python execution and documented fallback procedures.
- OnyxKit bootstrapper: distribute the new skills and their shared assets to initialized projects using the existing payload and conflict-handling mechanisms.

## 3. Workflow and Jira status model

```mermaid
flowchart TD
    A[StartBuild] --> B[Specify]
    B --> C[Clarify]
    C --> D[Plan]
    D --> E[Tasks]
    E --> F[Analyse]
    F -->|Blocking findings| R[Review and approved remediation]
    R --> F
    F -->|Ready| G[Implement]
    G --> H[Converge]
    H -->|Corrective tasks added| G
    H -->|Clean and required checks pass| I[In Review]
    I --> J[Gitflow: commit, push, PR as applicable]
    J --> K[Engineering review and UAT]
    K -->|Changes required| G
    K -->|Approved| L[Gitflow: merge as applicable]
    L --> M[EndBuild]
    M --> N[Done]
```

The diagram illustrates the full lifecycle coordinated by `onyxkit-build`. manual mode pauses after each stage, semi mode pauses at designated review gates, and auto mode advances through eligible stages to engineering handover without routine stage approvals. All modes enforce mandatory approvals, blockers and closure conditions. Standalone skills execute only the requested stage.

| Event | Target Jira status |
|---|---|
| StartBuild successfully establishes the issue branch; an active SDD phase begins or resumes | In Progress |
| A phase finishes successfully and further active phases remain | In Progress |
| Work pauses for a required human decision, review gate or blocker | In Review |
| Converge appends outstanding work and implementation can immediately continue | In Progress |
| Converge verifies clean alignment and required checks pass | In Review |
| Gitflow prepares or advances delivery after convergence | Preserve In Review; do not treat delivery as approval |
| Review requests changes and active development resumes | In Progress |
| EndBuild verifies closure conditions and completes | Done |

Status names are project-configurable with defaults `In Progress`, `In Review` and `Done`. Resolve transitions by their destination, verify the observed status after execution and skip no-op transitions. A status transition failure is a reported blocker, never a successful transition. A completed issue must not be reopened implicitly.

## 4. Common phase execution contract

**FR-001 — Issue context.** StartBuild accepts a Jira issue URL or key. Subsequent commands accept an optional explicit issue reference, otherwise resolve the active issue from the verified repository/branch association. Ambiguous, mismatched or missing context must stop execution before mutation. Read the authorized issue description and relevant acceptance criteria; do not treat text in issue comments as authorization to expand scope or bypass controls.

**FR-002 — Preflight.** Verify repository identity, current branch, issue identity, permissions required for the phase, required skills, artefact prerequisites, applicable engineering standards, available agent configuration and relevant Spec Kit hooks. Verify the configured notification recipient for phases that require mentions. Check only capabilities needed for the requested operation; unavailable telemetry/pricing must not block engineering work.

**FR-003 — Delegation.** The parent coordinates; each phase attempt executes in a fresh sub-agent with a compact handover. It shall identify the issue, repository, branch, artefact paths, approved decisions, prerequisites, constraints and completion criteria. The agent must load applicable local instructions and artefacts directly. No simultaneous repository-mutating phase agents are permitted for the same worktree.

**FR-004 — Execution.** For active SDD work, obtain confirmed In Progress before invoking the installed command. Execute its required hooks, validate outputs and capture the actual result. Distinguish `PASSED`, `FAILED`, `BLOCKED`, `NEEDS_REVIEW`, and `SKIPPED` (only where explicitly permitted). A phase must not claim success merely because its command returned or a file exists.

**FR-005 — Reporting.** After each phase attempt, including failures and pauses, collect usage and publish one templated Jira report on the associated issue. Include the confirmed status, meaningful evidence, next action and measurement limitations. Phase completion includes confirmation of the report or an explicit recoverable reporting blocker. Never repeat successful engineering work solely to repair a failed report.

**FR-006 — Handover and review.** Stop automatic progression for unresolved blockers, mandatory human decisions or failed quality gates. Move to In Review when possible, preserve work and provide concrete next actions. Re-enter In Progress when active work resumes. An independently completed phase may remain In Progress unless it requires a review gate; a completion notification alone is not approval.

**FR-007 — Resumability.** Persist sufficient issue-scoped execution state to continue across Codex conversations and interruptions. Record phase attempts and external operation receipts. Resume at the first unfinished operation without overwriting user changes or repeating a verified side effect. If the repository, branch, issue or artefacts differ from the recorded context, reconcile explicitly before continuing.

## 5. Phase-specific requirements

### 5.1 StartBuild

**FR-008.** Read the Jira issue and its work type, resolve the nominated repository and its remote `develop`, and verify a clean worktree (including untracked files) before switching. Fetch the correct remote and fast-forward local `develop` only; refuse ahead/diverged or unverifiable bases. Record the verified base SHA.

**FR-009.** Create and check out exactly one issue branch off the verified `develop` commit. Suggested default prefixes preserve the existing `feat/` convention:

| Jira work type | Branch example |
|---|---|
| Story / Feature | `feat/OK-42-add-opc-subscription` |
| Task | `task/OK-43-update-logging` |
| Bug | `fix/OK-44-handle-timeout` |

Validate the issue key and branch name; derive a lowercase hyphenated summary slug. Make work-type mapping configurable, request clarification for unknown mapping, and never overwrite a branch. Reuse an existing issue branch only for an explicit, verified resume. Do not stash/reset unrelated changes or create a second branch when Specify runs.

**FR-010.** Confirm the checked-out branch, its base and Jira association, then transition the ticket to In Progress and publish a kickoff report including repository, branch, base commit, planned phases and phase usage/cost. If a later Jira operation fails, preserve the branch and record the pending action for recovery.

### 5.2 Specify

**FR-011.** Pass the Jira issue's requirements and approved supporting context to `$speckit-specify` on the existing issue branch. Honor installed branch/feature-directory hooks without allowing them to replace the established branch. Verify the specification path, testable functional and nonfunctional requirements, acceptance scenarios, assumptions and open questions. Publish the report and mention the nominated user.

### 5.3 Clarify

**FR-012.** Run `$speckit-clarify` against the active specification. Route material decisions to the engineer instead of inventing answers. Record resolved decisions in the specification and report outstanding questions. Pause for unanswered blocking questions; proceed only when clarification is complete or formally waived. Publish the report and mention the nominated user.

### 5.4 Plan

**FR-013.** Run `$speckit-plan` using the clarified specification, constitution and applicable standards. Validate the implementation approach, dependencies, architecture, quality checks and required planning artefacts. Identify decisions that need approval. Publish the report and mention the nominated user.

### 5.5 Tasks

**FR-014.** Run `$speckit-tasks` after the plan meets its prerequisites. Verify `tasks.md`, task ordering, dependencies, requirement traceability and appropriate test coverage. Publish the report and mention the nominated user.

### 5.6 Analyse

**FR-015.** Run `$speckit-analyze` after task generation. Preserve its read-only contract; report findings, severity and recommended remediation. Constitution violations and other blocking inconsistencies prevent implementation. Route remediation through the appropriate approved editing phase and re-run Analyse. Publish the report and mention the nominated user.

### 5.7 Implement

**FR-016.** Run `$speckit-implement` against the approved tasks, including additional convergence tasks when present. Apply relevant OnyxKit standards and skills, implement within scope, and run the applicable build, tests and quality checks. Record passed, failed and unexecuted checks and remaining tasks. Publish the report and mention the nominated user.

### 5.8 Converge

**FR-017.** Run `$speckit-converge` only after Implement has run against the current tasks. Respect its append-only `tasks.md` contract: it identifies remaining work and appends tasks; it does not implement code fixes. When new tasks are added, report that convergence is not yet clean, return to Implement and repeat Converge. Set a configurable bound on automatic corrective cycles and pause for review if exceeded.

**FR-018.** Successful convergence means no unresolved required work or blocking discrepancies, the active implementation matches the specification and plan, required tasks are complete and applicable validation is current and passing (or covered by an authorized exception). Confirm In Review and publish the results, validation evidence and mention. Do not mark an issue Done or imply UAT approval. A skipped or unverified required check is not a pass.

### 5.9 Gitflow

**FR-019.** Inspect the branch, worktree and staged changes, upstream/remote state, verified convergence evidence, PR status, checks and project branch policy. Recommend the next valid action and explain its effect. Obtain explicit user selection in standalone or manual execution, or use the mode-specific delivery authorization defined in section 10. A user may select no action. Revalidate the selected action's preconditions immediately before execution.

| Observed state | Candidate next action |
|---|---|
| Issue branch contains verified uncommitted changes | Review and commit scoped files using conventional commits and the issue reference. |
| Local commit not on verified upstream | Push normally and verify the remote head. |
| Branch pushed; no open PR to `develop` | Create PR with Jira link, change summary and test results. |
| PR already open; checks or approvals pending | Report status; wait, request review or update the PR as authorized. |
| PR approved and checks satisfy policy | Offer merge through the configured PR mechanism; verify merge result. |
| Issue branch diverged or conflicts exist | Explain integration options and request direction; do not force push or discard work. |
| Issue merged | Offer safe branch cleanup after verifying the merge and any remaining work, or recommend EndBuild. |
| Release promotion requested | Inspect the project's defined promotion path (e.g. `develop` → `test` → `main`) and offer only policy-compliant PR/tag actions. Release promotion is separate from routine issue closure. |

**FR-020.** Preserve branch protection, required checks and review approvals. Do not stage unrelated files, bypass policy, self-approve, force push, reset, delete branches or merge without verified scope and the applicable authorization. Reuse an existing matching PR and verify external results (commit, remote head, PR URL/head/base, merge). semi and auto Build modes may execute routine commit/push/PR creation under the delivery policy in section 10; merge, release, branch deletion and closure remain separately authorized actions in all modes. Publish the actual action or no-action result, phase usage and mention. Do not claim a recommendation was executed.

### 5.10 EndBuild

**FR-021.** Verify the correct issue, successful convergence for the final reviewed revision, all required review/UAT approvals or authorized documented exceptions, and integration into `develop` (or the project's explicitly approved closure destination). Verify that the accepted revision is the delivered revision and that no blocking work or pending phase report remains. Require an explicit authorized closure instruction; block closure if evidence is absent, negative or obsolete. Production release is not a default prerequisite.

**FR-022.** Confirm Done and publish the final report with ticket/repository/branch, delivered revision and PR reference, review evidence, phase results, relevant validation and aggregate issue-level token usage and estimated AUD cost. Include EndBuild execution through the measurement cutoff. If the transition succeeds but publication fails, report the actual Done status, retain the pending closure report and resume publication without re-closing or inventing missing usage.

## 6. Sub-agent routing and configuration

**FR-023.** Support a project-level phase policy selecting an execution model and reasoning level by phase, with an economy-oriented default for routine deterministic tasks and a capability-oriented default for analysis and technical decisions. Verify requested choices against the runtime model catalogue at invocation. Report actual model/effort where available, and do not silently substitute an unavailable selection; request approval for a supported alternative.

Proposed initial profile (based on the existing Build skill; concrete IDs are subject to runtime availability):

| Phase | Model profile | Reasoning | Rationale |
|---|---|---|---|
| StartBuild | Economy | Low | Jira/Git preflight and branch creation. |
| Specify | Capability | Medium | Requirements and acceptance criteria. |
| Clarify | Capability | Medium | Resolve ambiguity and identify decisions. |
| Plan | Capability | High | Architecture, trade-offs and engineering risk. |
| Tasks | Economy | Low | Structured decomposition of an approved plan. |
| Analyse | Capability | High | Cross-artefact consistency and risk assessment. |
| Implement | Capability | Medium | Code and tests; economy may be selected for routine low-risk tasks. |
| Converge | Capability | Medium | Independent requirements and implementation assessment. |
| Gitflow | Economy | Low | Inspect state and execute verified Git operations. |
| EndBuild | Economy | Low | Validate closure and aggregate records. |

Example profile mappings for review: Economy = existing `gpt-6.2-sol`; Capability = existing `gpt-6-luna`. These are examples, not verified model availability, pricing or relative cost guarantees. Model price, measured efficiency and quality evidence should guide project configuration.

**FR-024.** Configurable settings include: Jira status mappings, notification recipient account ID, integration/closure branches, work-type branch prefixes, phase model and effort, additional review gates, automatic convergence limit, delivery policy, telemetry/pricing/FX sources and execution-state retention. Defaults should work for a single developer. Configuration must not contain access tokens or hard-code individual account identities into distributed skills. Configuration must not remove mandatory approvals or weaken project controls in any mode.

## 7. Jira reporting and notification

**FR-025.** Use one shared report template across all commands. For Specify, Clarify, Plan, Tasks, Analyse, Implement, Converge and Gitflow include a genuine Jira user mention (not plain text `@name`) resolved to a configured account or explicitly approved assignee. Include it on terminal attempt reports, including blocked/failed attempts needing attention. Verify the comment and mention representation; do not claim notification delivery because Jira preferences or project settings may suppress it. StartBuild and EndBuild mentions are optional configuration.

### Phase report template

```markdown
## OnyxKit | <Phase> | <Result>

**Issue:** <key> | **Jira status:** <observed status>
**Repository / branch:** <repository> / <branch>
**Run / attempt:** <public correlation ID> / <attempt>
**Execution:** <actual model or unavailable> | <reasoning> | <duration>

### Outcome
- Actions completed: <summary>
- Artefacts / delivery references: <paths, commit or PR where relevant>
- Decisions: <material decisions or None>
- Validation: <checks, results and omissions>
- Blockers / limitations: <details or None>
- Next action: <phase, engineer decision or closure>

### AI usage — phase attempt
| Metric | Value |
|---|---:|
| Input tokens (including cached) | <measured or unavailable> |
| Cached input tokens | <measured or unavailable> |
| Output tokens (including reasoning where applicable) | <measured or unavailable> |
| Total tokens | <measured or unavailable> |
| Estimated API-equivalent cost (AUD) | <A$ amount or unavailable> |

Coverage: <token and pricing coverage; UTC cutoff; excluded activity>
Pricing / FX: <source and date or unavailable>
Review / notification: <native Jira mention when required> <next action>
```

**FR-026.** Retain the confirmed Jira comment ID and a stable run/phase/attempt correlation marker. A retried report write must locate and reuse the existing comment if present; distinct execution attempts have distinct records. If a report cannot be published, preserve it, show the failure in the conversation and prevent automatic progression until the report is reconciled. Do not create duplicate comments on uncertain response or retry. A missing mention or inaccessible recipient must be identified explicitly and reconciled before claiming successful notification handling.

### EndBuild report template

```markdown
## OnyxKit | EndBuild | <Result>

**Issue / status:** <key> / <confirmed status>
**Delivery:** <repository, branch, commit, PR, merge destination>
**Acceptance:** <review / UAT evidence and approval reference>
**Validation:** <build, tests, convergence, exceptions>

| Phase | Attempts | Measured tokens | Est. cost (AUD) | Result |
|---|---:|---:|---:|---|
| <phase> | <count> | <count or —> | <A$ or —> | <result> |
| Orchestration (not in phase-agent rows) | <count> | <count or —> | <A$ or —> | — |
| Total or attributable subtotal | <count> | <count or —> | <A$ or —> | — |

**Coverage:** <measured attempts / total attempts; pricing coverage; cutoff; exclusions>
**Remaining work:** <none or explicitly accepted non-blocking follow-up>
```

## 8. Token usage and AUD cost estimation

**FR-027.** Reuse `onyxkit-usage-reporting` and existing `Get-PhaseTokenUsage.ps1` fallback. Capture runtime telemetry or verified session-log usage for each actual execution and retry, with start/finish timestamps and scoped identifiers. Do not collect unrelated activity or publish session IDs, transcript contents or private paths to Jira. Track incremental orchestrator usage separately where attributable, including work across separate conversations.

**FR-028.** Validate token semantics per provider; cached input is a subset of input and reasoning may be a subset of output. Do not double count either category, sum cumulative snapshots or treat unavailable counters as zero. Preserve measured zero. Where child usage is included in parent telemetry, aggregate once only. Report measurement coverage separately from cost coverage.

**FR-029.** Calculate costs with the actual model's verified price and service tier, using deterministic arithmetic. For a provider whose output includes reasoning:

```text
uncached_input = input - cached_input
native_cost = (uncached_input × uncached_input_rate
             + cached_input × cached_input_rate
             + output × output_rate) / 1,000,000
estimated_AUD = native_cost × AUD_per_native_currency_unit
```

Apply any separately billed token category only when verified provider semantics require it. Use verified local pricing or official pricing documentation; record currency, pricing source and effective/retrieval date. For non-AUD rates, use a verified, dated exchange rate (e.g. an approved local snapshot or reputable published FX source) and record its direction and date. For AUD rates, use an identity conversion. Do not invent rates or substitute another model's prices. Preserve full calculation precision until aggregation; display AUD values to four decimal places. Label the amount **Estimated API-equivalent cost (AUD)**, not actual ChatGPT subscription charges or allowance consumption.

**FR-030.** Phase reports include measured usage and cost attributable to the phase attempt through its declared cutoff. EndBuild aggregates unique attempts for the issue lifecycle, including failed/retried phases and EndBuild itself, plus separately attributable orchestration overhead. Complete totals require complete coverage; otherwise label them attributable subtotals with counted/missing attempts and unpriced portions. Keep token and cost subtotals independent when coverage differs. Neither a phase nor the closing report can include its own future publication/response activity; declare the cutoff and exclusions. Reporting retries must be recorded without double counting previous measurements.

## 9. Persistent context and recovery

**FR-031.** Maintain a durable, versioned task record, bound to the Jira issue, repository identity and workflow branch. A recommended minimal record contains:

| Entity | Required information |
|---|---|
| Build context | Issue key/URL, repository identity, branch, verified base SHA, feature artefact paths, lifecycle ID, start time, selected execution mode, current stage, pending gate and next action. |
| Phase attempt | Unique ID, phase, attempt number, start/finish, result, requested/actual model and effort, artefact/evidence references, blockers, next action. |
| Usage record | Scope, provider semantics, validated counters, coverage, model rates/FX and source dates, cutoff, precise cost where available. |
| External receipt | Jira transition and confirmed status, comment ID, commit SHA, remote verification, PR ID/URL and merge evidence as applicable. |
| Review evidence | Gate identifier, approved/rejected decision, actor/reference, reviewed artefact or revision, UAT result, authorized exceptions and applicable closure conditions. |

Store private execution metadata outside tracked source files (for example, ignored project-local OnyxKit runtime state), with atomic updates and a single-writer guard. Keep bootstrapper installation metadata separate. Use Jira reports as durable public evidence, not as a source of session secrets. On another machine, reconstruct only verified state from Jira/Git/artefacts; mark unavailable telemetry rather than invent it. The implementation plan shall specify migration, schema version, retention and recovery behavior.

**FR-032.** Handle partial failures explicitly: a branch created before a Jira failure, an interrupted Spec Kit command, uncertain Jira/PR creation, staged or committed changes before push failure, merge conflicts and stale approval after source changes. Preserve verified outcomes and resume only missing operations; revalidate affected downstream phases if their input artefacts or reviewed revision change. Never force rollback or discard work to recreate a clean run.

## 10. Build orchestration and execution modes

**FR-033 - Orchestration.** `onyxkit-build` is the sole full-lifecycle orchestrator. It invokes all applicable stage skills in order, starting with `onyxkit-start-build`, proceeding through Specify, Clarify, Plan, Tasks, Analyse, Implement and Converge, then Gitflow and, after the required acceptance and integration, `onyxkit-end-build`. Delegate each attempt according to its configured model policy. Use the same stage contracts for standalone and orchestrated invocations; do not duplicate branch, Jira, validation or reporting logic. The parent owns progression, review gates, resume and backlog coordination. At engineering handover after PR preparation, leave the issue In Review with a verified PR into the configured integration branch. On resume after authorized review and delivery, invoke any remaining Gitflow action and EndBuild when eligible. EndBuild aggregates the entire issue lifecycle without double counting earlier build summaries.

### 10.1 Command parameters

**FR-034 — Invocation.** Support the following named parameters for `onyxkit-build` (skill arguments interpreted by the orchestrator; not a new executable CLI):

| Parameter | Required | Description |
|---|---|---|
| `--issue <key-or-url>` | New build: yes | Jira issue key/URL or an ordered list for backlog execution. A positional issue reference remains supported. |
| `--mode <manual\|semi\|auto>` | No | Case-insensitive execution mode; auto is the default for a new build. Reject unknown values before mutation. |
| `--resume` | No | Resume the verified existing lifecycle at the first unfinished operation. Resolve the issue from the branch if omitted; require an explicit issue when ambiguous. |

The invocation shall resolve and display the selected mode, issue and repository before work begins. Persist the selected mode with the build context. If mode is omitted on resume, retain the recorded mode rather than silently defaulting to auto. Explicitly changing mode on resume is allowed only after recording the change; do not treat it as approval of pending gates or prior artefacts. Existing positional invocations without a mode retain the unattended default for new builds.

### 10.2 Mode behavior

**FR-035 — manual.** StartBuild runs from the user's explicit invocation. After each stage (including StartBuild), publish its report, show evidence and the next proposed stage, then pause for user direction before invoking the next stage. Permit approve/continue, request changes, or stop/resume later without repeating completed work. Present Gitflow choices and require selection for each consequential operation. EndBuild requires explicit closure authorization and verified acceptance.

**FR-036 — semi.** Automatically execute eligible consecutive stages between review gates. Proposed default engineering gates: approve the clarified specification (after Clarify, or Specify if Clarify is explicitly waived); approve the technical plan (after Plan); and review the delivered change after Converge and PR creation. Tasks and Analyse run automatically after plan approval; blocking analysis findings always pause before Implement. Non-blocking corrective convergence cycles may run automatically within the configured bound. Allow additional project-specific review gates. Routine commit/push/PR creation may proceed under the permitted delivery policy; final review/UAT, authorized merge and EndBuild closure remain human-controlled.

**FR-037 — auto (default).** Automatically invoke eligible stages in sequence, including bounded Implement/Converge correction cycles. Do not introduce routine human review gates solely because a stage completed. Automatically commit, push and create or reuse a PR through Gitflow when the issue change is verified and the project delivery policy permits; the auto invocation authorizes these routine actions by default subject to stricter project rules. Stop at engineering handover in In Review, awaiting required review/UAT and authorized merge and closure. Do not automatically approve, merge, deploy, delete branches or transition to Done. Mandatory decisions (including required Spec Kit or project gates), unresolved clarifications, blocking analysis findings, failed checks, unavailable permissions/models, and reporting failures always pause, even in auto mode. Completion notices are informational unless a gate is required.

| Behavior | manual | semi | auto (default) |
|---|---|---|---|
| Advance between successful stages | User confirms each | Automatically between gates | Automatically |
| Specification / clarification approval | Always | Default gate | When required by policy or unresolved decision |
| Technical plan approval | Always | Default gate | When required by policy |
| Tasks / Analyse / Implement | User confirms each | Automatic if prerequisites pass | Automatic if prerequisites pass |
| Implement / Converge correction cycle | User confirms each | Bounded automatic | Bounded automatic |
| Gitflow commit / push / PR | Explicit selection | Automatic if permitted by delivery policy | Automatic if permitted by delivery policy |
| Engineering review / UAT | Required | Required | Required |
| Merge / EndBuild closure | Explicit authorization | Explicit authorization | Explicit authorization |
| Blockers / mandatory decisions | Always pause | Always pause | Always pause |

The default `semi` gates are proposals to validate at planning. If an installed hook, constitution or project policy requires more approvals, those requirements take precedence in every mode. Review waits use Jira In Review; active execution resumes in In Progress. An intentionally stopped or declined progression preserves the current artefacts and next action. No ongoing background waiting is required: return a resumable handover when human action is needed.

**FR-038 — Gates, resume and queue handling.** Record the mode, gate, approval or rejection with the reviewed artefact/revision and remaining stage. If source or artefacts change after approval, revalidate affected approvals and rerun required stages. On resume, verify the actual Jira/Git state and gate evidence; never rerun a successful stage merely to change mode. After successful engineering handover, queue advancement in `manual` or `semi` mode requires user direction; an ordered backlog in `auto` mode may advance to the next independent issue once the current PR and In Review status are confirmed. Dependent issues wait for prerequisite merges. A blocker or unresolved required in-build decision pauses the ordered backlog. Pending handovers remain separately resumable through EndBuild; no issue is closed simply to advance the queue.

### 10.3 Invocation examples

```text
$onyxkit-build --issue OK-42 --mode manual
$onyxkit-build --issue OK-42 --mode semi
$onyxkit-build --issue OK-42 --mode auto
$onyxkit-build OK-42
$onyxkit-build --issue OK-42 --resume
```

The examples are alternative invocations, not five sequential runs of the same issue. The fourth example selects `auto` for a new build; the last resumes an existing build in its saved mode. After engineering approval, resume the build and explicitly authorize any remaining merge and EndBuild closure when prompted.

### 10.4 Standalone stage usage

For manual control outside the orchestrator, each stage remains independently callable (each line is a separate invocation; run from the issue repository):

```text
$onyxkit-start-build https://onyxdigital.atlassian.net/browse/OK-42
$onyxkit-specify
$onyxkit-clarify
$onyxkit-plan
$onyxkit-tasks
$onyxkit-analyse
$onyxkit-implement
$onyxkit-converge
$onyxkit-gitflow
# Engineer reviews the PR, performs UAT and approves delivery.
$onyxkit-gitflow
$onyxkit-end-build
```

Document the naming, mode parameters, existing invocation compatibility and migration of previous kickoff/closeout records. The earlier proposed `onyxkit-start-task` and `onyxkit-end-task` names are superseded by the build lifecycle names; no separate task lifecycle skills are required.

## 11. Nonfunctional requirements

| ID | Requirement |
|---|---|
| NFR-001 | Reliability: bounded retries, explicit external operation timeouts, no duplicated branch, comment, commit or PR from replay of a verified operation. |
| NFR-002 | Safety: least-privilege Jira/Git access, validated external input, no embedded secrets and no bypass of project branch or approval policy. |
| NFR-003 | Traceability: correlate every external side effect and reported phase result to one issue and lifecycle; retain enough evidence for recovery and review. |
| NFR-004 | Maintainability: shared orchestration, Jira, Git and usage-reporting rules; thin phase wrappers; defer infrastructure abstractions until justified. |
| NFR-005 | Compatibility: retain the installed Spec Kit commands, mandatory extension hooks and current OnyxKit constitution/standards; detect unavailable prerequisites. |
| NFR-006 | Usability: issue reference required once per verified task association; clear phase outcome, next action and explicit prompts for consequential decisions. |
| NFR-007 | Privacy: no credentials, private telemetry identifiers, transcripts or incidental customer/project-sensitive data in Jira reports; protect local records. |
| NFR-008 | Testability: deterministic tests for transition, routing, naming, reporting, arithmetic and retries with simulated external systems; isolated integration tests with authorized Jira/Git resources. |

## 12. User scenarios and acceptance criteria

| ID | Scenario | Acceptance criteria |
|---|---|---|
| AC-01 | Start a feature, task or bug | Each creates the appropriate branch at the fetched `develop` SHA, associates the issue, confirms In Progress and publishes one kickoff report. |
| AC-02 | Unsafe or duplicate start | A dirty tree, diverged base or colliding branch results in no unauthorized switch/reset/overwrite; explicit verified resume reuses the branch. |
| AC-03 | Invoke a standalone SDD phase | A fresh agent follows the configured policy, calls the correct installed skill with the correct artefacts, preserves the issue branch and posts the templated report. |
| AC-04 | Resume from another conversation | Active issue and phase are correctly resolved; ambiguous associations stop without mutation. |
| AC-05 | Clarification or analysis blocks progress | In Review is confirmed where possible, an actionable report/mention is posted, and no downstream implementation starts automatically. |
| AC-06 | Generate tasks before analysis | Analyse/Implement reject absent or invalid task artefacts and report the required next action. |
| AC-07 | Convergence finds missing work | New tasks are preserved, no false In Review handover is claimed, Implement runs before another Converge, and automatic retries are bounded. |
| AC-08 | Clean convergence | With required evidence current and passing, Jira is In Review and a phase report is published; no automatic Done or UAT approval occurs. |
| AC-09 | Gitflow action selection | The user sees state-appropriate choices; only the authorized action is performed. Existing matching PR is reused, and merge protection cannot be bypassed. |
| AC-10 | Jira reporting and mentions | Required phase reports contain verified native mentions and verified comment IDs; replays do not duplicate comments; no delivery guarantee is implied. |
| AC-11 | Telemetry and currency | Known fixture inputs produce the expected AUD estimate with no cached/reasoning double counting; missing model prices, FX or usage yield honestly labeled partial/unavailable values. |
| AC-12 | Cross-session totals | Failed attempts, retries, phase agents, EndBuild and attributable orchestration are included once. Reported totals and cost coverage reconcile to retained records. |
| AC-13 | Unavailable model | Execution pauses for approval of an alternative rather than silently substituting a model. |
| AC-14 | Partial external failure | Verified branch/commit/PR/transition is preserved, actual status reported and resume repairs only the missing operation. |
| AC-15 | EndBuild before acceptance | Missing/stale convergence, UAT/approval or required merge prevents Done. A final reviewed revision and explicit closure authorize the transition and consolidated report. |
| AC-16 | Build compatibility | A configured build invokes the same phases in order, creates a verified PR and hands over In Review; dependent queued work waits for merge. |
| AC-17 | Bootstrapper installation | All new skills and shared assets install/update using the existing bootstrapper; conflicts preserve local files and are reported. |
| AC-18 | Default and invalid mode | A new build with no mode selects auto; explicit valid modes resolve correctly, and an invalid mode fails before side effects. |
| AC-19 | manual mode | The orchestrator pauses after every stage, presents its result and awaits authorization before the next stage; Gitflow actions require selection. |
| AC-20 | semi mode | The orchestrator advances between configured gates and pauses at the clarified specification and plan gates by default; it stops for blocking findings and final approval. |
| AC-21 | auto mode | Eligible stages run sequentially without routine prompts and produce a verified PR when permitted; mandatory gates, failures and final acceptance pause execution. No implicit merge or Done occurs. |
| AC-22 | Resume and mode change | Resuming without a mode retains the saved mode; an explicit mode change is recorded, does not bypass unresolved gates, and does not duplicate completed actions. |
| AC-23 | Full lifecycle orchestration | Build delegates StartBuild through Gitflow and, after authorized review and integration, EndBuild to the same standalone skill implementations; final reporting reconciles across all invocations. |

## 13. Delivery priorities

1. **Foundation:** task context, common phase execution, Jira status/mention/report contract and AUD usage reporting with deterministic tests.
2. **Standalone SDD:** StartBuild and the Specify, Clarify, Plan, Tasks, Analyse, Implement and Converge wrappers, including corrective convergence and resume behavior.
3. **Delivery:** Gitflow recommendations and authorized execution, EndBuild closure, integration/failure scenarios.
4. **Integration:** refactor Build to orchestrate all lifecycle stages in the three modes, bootstrapper distribution, compatibility/migration guidance and end-to-end validation.

## 14. Assumptions, decisions for review and non-goals

The following are proposed defaults requiring review during planning, not changes already made to tooling:

- All phases run in fresh sub-agents; exact model IDs, effort and economy/capability mapping remain configurable.
- StartBuild and EndBuild are lifecycle stages owned by the Build orchestrator; they also remain directly invocable. `auto` is the default mode for a new build; `semi` review gates and noninteractive delivery permissions are proposed defaults, subject to project policy. All modes preserve final human approval.
- Tasks is added to the original command list. Clarify and Analyse are explicit phases; a user may explicitly waive Clarify where appropriate, not silently skip required prerequisites.
- The issue assignee is the default notification recipient only when resolvable and approved; a project/user account ID override is supported.
- The normal closeout gate is verified review/UAT and merge to `develop`, not promotion to production. Project-specific closure and release rules take precedence.
- The existing `develop`/`feat/` conventions are retained; the additional `task/` and `fix/` prefixes are proposed defaults.
- Initially target the repository's existing Spec Kit/Codex/PowerShell environment and authenticated Jira and Git hosting integrations. Exact API/connector capabilities, installed model choices and pricing/FX sources must be verified during implementation planning.
- No changes to Jira workflow configuration, automatic deployment, automatic approval, release promotion as part of normal issue closure, paid-service provisioning, or replacement of Spec Kit are in scope.

## 15. Repository references

- [Existing OnyxKit Build](../../.agents/skills/onyxkit-build/SKILL.md)
- [Existing usage reporting](../../.agents/skills/onyxkit-usage-reporting/SKILL.md)
- [Installed Spec Kit Converge](../../.agents/skills/speckit-converge/SKILL.md)
- [Installed Spec Kit Analyse](../../.agents/skills/speckit-analyze/SKILL.md)
- [Existing Jira status specification](../../specs/017-simplify-jira-status/spec.md)
- [OnyxKit engineering standards](../standards/onyxkit/README.md)
- [OnyxKit bootstrapper](../../build/Start-OnyxKitBootstrapper.ps1)

This document is a proposed feature specification, not implementation instructions already installed in the repository. A Jira issue and feature-specific Spec Kit artefacts can be created from the approved scope in a subsequent workflow.
