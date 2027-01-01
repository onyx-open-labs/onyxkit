# Usage Report Contract

This is an additive contract for existing OnyxKit phase and lifecycle reports, not a new API or billing interface. It constrains the internal structured projection and Jira-safe rendering.

## Phase-attempt report

Required fields: issue/lifecycle public correlation; phase; attempt ordinal; observed outcome (including failure); actual model (or `Unavailable`); service tier when verified; UTC start, finish and measurement cutoff (or an explicit unavailable reason for absent bounds); input, cached input, output, reasoning and total counters with null/unavailable distinguished from numeric zero; measurement coverage; cost coverage; estimated API-equivalent AUD amount or unavailable reason; and safe price/FX provenance when cost is estimated.

The report states that inclusive cached input and reasoning subsets are not added twice, identifies partial/unavailable measurement without representing it as zero, and excludes later publication/response activity. A retry report reuses the original unique attempt measurement and identifies a report retry without incrementing usage.

## Lifecycle report

Required fields: declared closure cutoff; expected unique phase attempts/scopes; measured/counted attempt coverage; separate token and cost coverage; measured token subtotal and estimated AUD subtotal when available; whether each is complete or only an attributable partial subtotal; and safe identification/count of missing-usage, unpriced and overlapping portions. It includes failed/retried attempts, EndBuild and only separately attributable orchestration usage once. A complete aggregate is forbidden when any required expected scope lacks the applicable measurement. Missing telemetry is disclosed and does not itself block engineering completion/closure.

## Calculation and formatting

- Count only unique eligible scopes at or before cutoff.
- Preserve verified provider semantics. For inclusive input/output semantics: `totalTokens = inputTokens + outputTokens`; cached input is priced as a subset, uncached input is `input - cached`, and reasoning is not added again when included in output.
- `nativeCost = (uncachedInput * inputRate + cachedInput * cachedRate + output * outputRate) / rateUnit`, applying only verified provider billing categories. `estimatedAud = nativeCost * audPerNativeCurrencyUnit`.
- FX must explicitly convert native currency to AUD. AUD rates use factor `1`.
- Preserve decimal precision to aggregate; format displayed cost to exactly four fractional digits where a numeric display is possible. Label **Estimated API-equivalent cost (AUD)**. Do not claim subscription charges, actual invoices, or billed amounts.

## Privacy and compatibility

Public output MUST NOT contain private telemetry scope/runtime/session/thread identifiers, transcript/prompt contents, raw telemetry payloads, credentials or local filesystem paths. Internal local evidence may retain stable private references for reproducibility and recovery. Keep existing Build report fields, sections and fallback behavior compatible; new fields are additive unless an authorized follow-up documents an intentional change. Never publish duplicate Jira comments for a report retry.

## Failure representation

Missing usage, pricing, FX, actual model/tier, or conflicting duplicate observations are not zero. Preserve token values and coverage when cost inputs are missing. Report safe reason categories and counted/missing scope coverage. Conflicting duplicates are reconciled before a completeness claim; they are not arbitrarily selected or summed.
