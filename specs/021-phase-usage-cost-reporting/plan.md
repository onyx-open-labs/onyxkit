# Implementation Plan: Phase Usage and Cost Reporting

**Branch**: `task/OK-29-extend-onyxkit-usage-reporting-with-phase-usage-and-aud-cost-estimation` | **Date**: 2026-12-31 | **Spec**: [spec.md](./spec.md)

## Summary

Extend the existing PowerShell lifecycle usage functions and `onyxkit-usage-reporting` procedure to preserve verified measurements for each phase attempt and reconcile them across sessions through explicit cutoffs. Use the existing inclusive-token calculator and scope-deduplicating aggregator, with focused contract changes only where source inspection finds gaps. Keep private telemetry correlation in ignored lifecycle state and expose a minimal redacted report projection. Retain the session-log fallback. Resolve actual model/tier pricing and dated FX at measurement time from approved evidence; do not commit live rates or infer prices.

## Technical Context

**Language/Version**: PowerShell 7.0+; JSON lifecycle state and Markdown reports/contracts.
**Primary Dependencies**: Existing `OnyxKitLifecycle.psm1`, `Get-PhaseTokenUsage.ps1`, OnyxKit skills and Spec Kit Companion hooks; no new runtime dependency planned.
**Storage**: Versioned, ignored repository-local OnyxKit lifecycle record; public Jira comment and local spec artefacts.
**Testing**: Existing PowerShell behavior suites under `tests/onyxkit-build`; deterministic fixture coverage in `Test-LifecycleUsage.ps1`, plus compatibility checks for report projection and existing fallback.
**Target Platform**: Windows host with PowerShell 7+, repository-local lifecycle workflow, Jira reporting integration.
**Project Type**: PowerShell automation/skills with versioned JSON state and documentation contracts.
**Performance Goals**: Small lifecycle records; linear aggregation over expected scopes and measurements. No new performance target is specified.
**Constraints**: Preserve existing Build reporting; precise decimal arithmetic through aggregation; four-decimal display only; exact actual model/service-tier match; private telemetry IDs and local paths never enter public reports; telemetry absence is non-blocking.
**Scale/Scope**: One feature extension to existing phase-attempt, lifecycle aggregation and reporting contracts; no provider client, billing integration, workflow change, or rate-feed automation is authorized by the spec.

## Constitution Check

*Gate before research: PASS.* Scope extends established functions and contracts without adding a new service or dependency (I). Preserve public report behavior except intentional additive fields and retain fallback (II). Deterministic fixtures must cover all specified behavior and regression compatibility (III). Missing, conflicting and overlapping evidence must fail safely and remain visible (IV). Stable local correlation, explicit source/cutoff and redacted projection are required (V). Validate external/configuration evidence and prevent private data leakage (VI). Update usage/reporting guidance and document checks and limitations (VII).

*Post-design gate: PASS, with verification obligations.* Proposed data and report contracts retain exact scope identity only in local state, reject mismatched/conflicting evidence, model usage and pricing coverage independently, and map to deterministic PowerShell fixtures. There are no proposed constitution exceptions. The standards index and relevant testing, repository-architecture, security/configuration, contracts/compatibility and data-migrations topics are present and applied. The index identifies the Onyx Base Constitution 0.5.0 as baseline authority and instructs verification against `main` or adoption records; merge adoption is not established by this planning branch.

## Project Structure

### Documentation (this feature)

```text
specs/021-phase-usage-cost-reporting/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── contracts/
    └── usage-report.md
```

### Source Code (repository root)

```text
.agents/skills/onyxkit-build/scripts/
├── OnyxKitLifecycle.psm1       # lifecycle usage estimation, aggregation, evidence projection
└── Get-PhaseTokenUsage.ps1     # existing verified session-log fallback (retain)
.agents/skills/onyxkit-usage-reporting/SKILL.md # collection and public report procedure
tests/onyxkit-build/
└── Test-LifecycleUsage.ps1     # deterministic usage, FX, coverage, cutoff, privacy and dedupe fixtures
```

**Structure Decision**: This is a PowerShell automation feature. Extend the existing lifecycle module, usage skill and lifecycle usage tests; keep durable raw evidence in the existing ignored lifecycle record. Do not create a parallel subsystem or add a provider dependency.

## Implementation Approach

1. Preserve the approved spec and current lifecycle/report behavior; inspect current schemas, serializers and public projection before changing them.
2. Define one stable local usage record per immutable phase attempt/scope, with actual model/tier, semantics, source, validated counters, source/cutoff time bounds, coverage and rate/FX provenance. Reuse that record on report retry.
3. Reuse and, only if necessary, narrowly extend the existing calculator/aggregator. Inclusive input/output are additive totals; cached input and reasoning remain subsets. Resolve cumulative snapshots to the final in-cutoff observation rather than summing snapshots. Reject conflicting duplicates and mark overlapping parent observations excluded while retaining missing parent-only coverage.
4. Calculate each scope cost with exact model/tier/date rates and a dated `source currency -> AUD` factor; AUD is identity. Keep decimal precision through aggregation and format four places only at presentation. If any input is missing, preserve token coverage and independently mark cost partial/unavailable.
5. Build a public report projection that identifies phase/attempt, actual model, UTC bounds/cutoff, counts, independent coverage and price/FX provenance without private IDs, transcript data, credentials or local paths. Exclude activity after cutoff, including report publication/response.
6. Keep `Get-PhaseTokenUsage.ps1` fallback attribution constraints and existing Build output compatible. Add deterministic tests for every FR-013/014 case and existing regressions; test commands are validation guidance only at this planning stage.

## Known Design Decisions and Boundaries

- Price source: a verified local dated record or official pricing documentation, exact model and service tier only. Rates are not embedded in this plan or treated as billing truth. Provider pricing can contain tier, endpoint, context, tool and temporal qualifiers; unsupported qualifiers mean unpriced, not an inferred standard rate. OpenAI’s official pricing documentation explicitly presents model/category-specific rates and additional conditions ([API pricing](https://developers.openai.com/api/docs/pricing)).
- FX source: prefer approved local dated snapshot; otherwise a verified reputable source with explicit direction and date. RBA publishes foreign-currency units per AUD and cautions its statistical tables are not for regulatory/commercial use ([RBA exchange rates](https://www.rba.gov.au/statistics/frequency/exchange-rates.html)); if used for this estimate, convert its stated `foreign units per AUD` value to `AUD per foreign unit` by reciprocal, preserve that transformation and its date, and label the result an estimate. Do not use it where policy requires a commercial rate. AUD-to-AUD factor is exactly one.
- Snapshot/token semantics must be taken from verified source/provider metadata. Never infer nested counters are additional usage.
- Session-log fallback scope remains the intended child rollout and its first completed turn as implemented by `Get-PhaseTokenUsage.ps1`; absent/ambiguous attribution is unavailable, not zero.
- No remote pricing/FX refresh service, financial ledger, actual invoice reconciliation, schema migration policy change, Jira workflow change, or subscription charge calculation is in scope.

## Verification Mapping

| Requirement | Planned evidence |
|---|---|
| FR-001, 002, 004, 008; SC-004, 005 | Attempt record and redacted report contract; cutoff, measured-zero/unavailable and privacy fixtures |
| FR-003, 005–007; SC-001, 003 | Calculator fixtures for subsets, actual model/tier, precision, FX direction, missing rates and estimate labeling |
| FR-009, 010, 014; SC-002 | Multi-session scope fixture with retries, failed attempts, EndBuild, overlapping/separate orchestration, duplicate and post-cutoff records |
| FR-011, SC-007 | Missing-telemetry result and workflow behavior evidence demonstrating no progress/closure blocker |
| FR-012, 015, SC-006 | Existing Build compatibility fixtures and `Get-PhaseTokenUsage.ps1` fallback tests |
| FR-013 | Deterministic fixture matrix enumerated in [quickstart.md](./quickstart.md) |

## Complexity Tracking

No constitution violations or new dependencies proposed.
