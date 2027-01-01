# Quickstart: Usage Reporting Validation

This guide defines deterministic validation scenarios for implementation. It does not run external pricing/FX lookup or publish to Jira. Use synthetic fixture rates and timestamps, never live values.

## Prerequisites

- Windows repository checkout and PowerShell 7.0 or later.
- Current feature branch with the existing OnyxKit lifecycle module and test fixture.
- Isolated temporary session-log fixture directory; do not point fixtures at a real user session store.
- Synthetic exact-model/tier price and FX records with explicit dates and direction.

## Run focused behavior suites

From repository root:

```powershell
pwsh -NoProfile -File tests/onyxkit-build/Test-LifecycleUsage.ps1
pwsh -NoProfile -File tests/onyxkit-build/Test-PhaseContract.ps1
```

Expected: both commands exit 0; usage checks pass for arithmetic, coverage, de-duplication, cutoff and privacy; phase-contract checks show the existing report behavior remains compatible. During implementation, add all feature cases below to the approved deterministic fixtures and execute them. These commands are proposed checks, not run during the Plan phase.

## Fixture matrix and expected observations

| Scenario | Fixture | Expected result |
|---|---|---|
| Inclusive totals/subsets | input 80, cached 20, output 20, reasoning 4 | total 100, not 124; uncached input 60 |
| Cumulative snapshots | one scope with cumulative 50 then 100, both before cutoff | select final cumulative 100; do not sum to 150 |
| Post-cutoff activity | one later snapshot/publication event after cutoff | excluded from usage and lifecycle totals |
| Measured zero | all counters are numeric zero and telemetry exists | total 0, usage measured, cost 0 only with verified price/FX |
| Missing usage | absent input/output or no attributable source | usage unavailable/partial, not numeric zero; no fabricated cost |
| Missing/mismatched price | no exact actual model/tier record, or unsupported price qualifier | tokens retained; cost unavailable/partial |
| FX direction | synthetic rate explicitly `native -> AUD` | multiply by that factor; wrong/inverted declared direction is rejected |
| Missing FX | priced non-AUD usage without dated FX evidence | tokens retained; AUD estimate unavailable |
| AUD identity | AUD price and no FX record | use factor exactly 1 |
| Precision/rounding | amount below four-decimal display threshold plus multiple scopes | aggregate precise decimals first, then display to four places |
| Duplicate report/measurement | same scope, same measurement repeated | count scope once; retry does not create another engineering attempt |
| Conflicting duplicate | same scope contains different counters or cost | reject/reconcile; do not choose or sum arbitrarily |
| Failed retry | unique failed attempt and subsequent unique retry scope | include both once, preserve failed-attempt evidence |
| Parent overlap | parent includes child scope | exclude overlapping parent subtotal and retain missing parent-only coverage |
| Parent overhead | separate verified non-overlapping parent scope | count overhead once in lifecycle subtotal |
| EndBuild | unique measured EndBuild scope through declared closure cutoff | include once; exclude its later report publication/response |
| Cross-session | expected scope records span two or more sessions | reconcile all unique scopes to expected fixture coverage |
| Private data | private IDs, transcript marker and temp path in source fixture | no marker/path/private identifier in public report projection |
| Existing fallback | runtime telemetry unavailable, matching intended child rollout available | fallback reads intended first completed turn; unrelated/ambiguous child remains unavailable |
| Compatibility | baseline Build usage report fields and destination | existing behavior preserved; new coverage/cost fields are additive |

## Acceptance mapping

The suite must reconcile exact non-overlapping fixture token totals (SC-001), each unique phase and EndBuild attempt through cutoff (SC-002), synthetic verified AUD estimates and incomplete labels (SC-003), stated scopes/cutoffs and independent coverage (SC-004), privacy projection (SC-005), existing report/fallback compatibility (SC-006), and non-blocking telemetry absence (SC-007). Run the actual implementation tests and report each passed, failed, blocked or omitted case in the implementation evidence; a passing plan does not constitute implementation validation.
