---
name: onyxkit-usage-reporting
description: Collect, analyse and report AI model token usage,
  execution duration and estimated API-equivalent costs for
  individual prompts, sub-agents, sessions and multi-phase
  engineering workflows.
---

# OnyxKit Usage Reporting

## Objective

Provide consistent, accurate and repeatable reporting of AI
resource consumption to support performance benchmarking,
model selection and cost optimisation.

## Inputs

- Reporting scope: Prompt, Agent, Session, Workflow or Issue Lifecycle.
- Workflow name (optional).
- Workflow run identifier (optional).
- Agent or session identifiers (where available).
- Execution start and finish timestamps (where available).
- Model pricing configuration (optional).
- Dated AUD exchange-rate configuration for non-AUD prices (optional).
- JIRA issue key or URL (optional).

Default to the current completed execution when no scope
is specified and the execution can be reliably identified.

## Execution Rules

1. Use deterministic tools and runtime telemetry to collect
   and calculate usage metrics.
2. Never fabricate or guess token consumption.
3. Distinguish measured values from estimated costs.
4. Preserve reported zero values.
5. Report unavailable metrics as Unavailable.
6. Do not count cached input or reasoning tokens twice.
7. Do not sum cumulative telemetry snapshots.
8. Include failed and retried executions where measurable.
9. Do not expose confidential session content.
10. Do not modify product source code when reporting usage. A calling
    lifecycle workflow may persist verified usage in its existing ignored
    lifecycle record as described below.

## Step 1: Collect Usage Metrics

Retrieve usage information from the following sources,
in order of preference:

1. Runtime-provided execution telemetry.
2. API response usage metadata.
3. Codex session logs.
4. Previously recorded, verified usage records.

When using Codex session logs, use the existing
Get-PhaseTokenUsage.ps1 utility where applicable.

Collect the following metrics:

- Workflow name.
- Phase name.
- Execution attempt.
- Execution status.
- Requested model.
- Actual model, where reported.
- Reasoning level.
- Start timestamp (UTC).
- Finish timestamp (UTC).
- Execution duration.
- Input tokens.
- Cached input tokens.
- Uncached input tokens.
- Output tokens.
- Reasoning tokens.
- Total tokens.
- Telemetry source.
- Measurement coverage.

Use session and agent identifiers to attribute usage to the
correct execution. Do not attribute unrelated session activity
to the requested reporting scope.

For an OnyxKit lifecycle, collect each actual phase attempt, including failures
and retries, under its stable attempt ID. Track orchestration separately using
an attributable interval ID. Record the UTC start, finish and measurement
cutoff, source and billing semantics, actual model and service tier, and any
exclusions. If the parent counters include child counters, use independently
verified orchestration increments where available. Otherwise flag the overlap
and retain the missing orchestration coverage.

Keep raw usage evidence and private runtime IDs in the worktree-local lifecycle
record. Reuse verified prior measurements when resuming and keep earlier
unmeasured attempts in the expected count. Collection for an external report
retry belongs to the existing report operation, without creating a duplicate
engineering attempt.

## Step 2: Validate Usage Metrics

Validate that:

- All token counts are non-negative integers.
- Cached input tokens do not exceed input tokens.
- Reasoning tokens do not exceed output tokens when the
  provider includes reasoning within output tokens.
- Finish timestamps are not earlier than start timestamps.
- Each execution attempt is accounted for only once.

For Codex telemetry that includes cached input within input
tokens and reasoning within output tokens, calculate:

    UncachedInputTokens = InputTokens - CachedInputTokens

    CalculatedTotalTokens = InputTokens + OutputTokens

Preserve the runtime-reported total tokens and flag any
discrepancies with the calculated total.

For other providers, verify their token accounting semantics
before performing calculations.

## Step 3: Resolve Model Pricing

Resolve pricing for the actual model used and applicable
service tier from:

1. A verified local model pricing configuration.
2. Official model pricing documentation.

Record:

- Model identifier.
- Service tier, where applicable.
- Currency.
- Price per million uncached input tokens.
- Price per million cached input tokens.
- Price per million output tokens.
- Pricing source.
- Pricing effective date or retrieval date.

Do not substitute pricing from another model.

If verified pricing is unavailable, continue reporting
token consumption and mark estimated cost as Unavailable.

For a non-AUD price, also resolve the dated AUD amount per unit of the
native currency using an approved local snapshot or a reputable published FX
source. Retain the source, date and conversion direction. Use a factor of one
for AUD prices. If verified conversion inputs are missing, report the AUD
estimate as Unavailable while preserving measurable token usage.

## Step 4: Calculate Estimated Cost

For models where reasoning tokens are included in output
tokens, calculate:

    InputCost =
        UncachedInputTokens * InputPrice / 1000000

    CachedInputCost =
        CachedInputTokens * CachedInputPrice / 1000000

    OutputCost =
        OutputTokens * OutputPrice / 1000000

    NativeCost =
        InputCost + CachedInputCost + OutputCost
    EstimatedAUD =
        NativeCost * AUDPerNativeCurrencyUnit

Apply separate reasoning-token charges only where the
provider explicitly defines separate billing.

Use deterministic arithmetic.

Preserve full calculation precision until aggregation.
Round displayed costs to four decimal places.

Label AUD values **Estimated API-equivalent cost (AUD)**.

Do not represent estimated API-equivalent costs as actual
ChatGPT subscription charges or allowances consumed.

## Step 5: Aggregate Workflow Usage

For multi-phase workflows:

1. Record each agent execution independently.
2. Include all measurable retries and failed attempts.
3. Aggregate execution attempts by phase.
4. Calculate the measured phase-agent subtotal.
5. Report orchestrator usage separately.
6. Calculate a complete workflow total only when coverage
   includes all phase agents and orchestrator activity.
7. Calculate each execution's cost using its applicable
   model pricing before aggregating costs.
8. Calculate total workflow elapsed time independently
   of cumulative agent execution time.

Do not treat missing usage or unavailable pricing as zero.

In the lifecycle path, import the sibling
[lifecycle module](../onyxkit-build/scripts/OnyxKitLifecycle.psm1).
For verified inclusive counter semantics, pass the attempt's `input`, `cached`,
`output`, `reasoning`, actual `model` and `tier` to `Get-OnyxUsageEstimate`
with `semantics = 'inclusive'`. Pass the verified matching price and dated
exchange record when available. If a provider uses other semantics, validate
and account for its billing categories before producing a measurement.

For an issue lifecycle, consult the active policy's `usage.telemetry`,
`usage.pricingPath` and `usage.fxPath`. Resolve relative paths against the
verified repository and read only approved sources. Select the unique dated
price for the actual model and service tier and the matching dated conversion
to AUD. Verify source and date before passing the records to the calculator.
When evidence is unusable or missing, retain measured usage and leave cost
unavailable. The configured telemetry source may restrict which verified
observations can be used.

### OnyxKit phase-attempt entry point

For each completed phase attempt (including a failed attempt), the lifecycle
caller freezes the measurement `cutoff` before report construction. Build an
observation from verified counters and source metadata, using the attempt's
requested model only as context and the observed actual model for pricing.
When telemetry is cumulative, pass its snapshots to
`Set-OnyxPhaseAttemptUsage`; the helper selects the last valid snapshot at or
before the cutoff. It preserves missing counters as null and measured zero as
zero. Call it with the existing lifecycle record, phase attempt, observation,
and only verified price and exchange records:

```powershell
$usage = Set-OnyxPhaseAttemptUsage $record $attempt $observation $price $exchange
Save-OnyxLifecycle $path $record
$publicUsage = Get-OnyxPublicUsageReport $record $usage
```

Persist the measurement before constructing/publishing the report. The
attempt ID is the stable private usage scope. A repeated identical capture is
idempotent; a conflicting capture for that attempt must be reconciled rather
than replaced. Use the same retained `$usage` and report receipt on a Jira
report retry; never collect report-publication activity into the frozen
measurement or create another phase attempt. The public projection exposes
only allowlisted counters, phase metadata, coverage and safe provenance; it
omits the private source reference and scope.

### EndBuild lifecycle entry point

At closure, freeze one UTC cutoff, collect the expected unique phase-attempt
IDs (including failures/retries and EndBuild) plus separately attributable
orchestration interval IDs across retained sessions, and pass all verified
measurements to `Measure-OnyxLifecycleUsage`. Mark parent measurements that
include child work as overlapping; do not subtract estimated child totals to
invent parent-only usage. The returned token and cost coverage are independent
and include safe missing, unpriced, overlap and post-cutoff counts. Only label
either subtotal complete when every expected scope for that measure is
covered. Missing telemetry is reported as unavailable/partial and does not
block progress or closure. Keep the cutoff and summary with the existing
EndBuild report receipt so a publication retry reuses the same reconciliation.

## Step 6: Assess Measurement Coverage

Classify reporting coverage using:

- Measured: All required token counters are available.
- Partial: Some counters or execution attempts are missing.
- Unavailable: No reliable measurements are available.
- Not run: The execution did not occur.

Classify cost coverage separately:

- Estimated: Usage and verified pricing are sufficient.
- Partial: Some measured executions cannot be priced.
- Unavailable: A reliable cost cannot be calculated.

Report partial subtotals clearly.

## Step 7: Generate Usage Report

Generate a structured report containing:

### Execution Summary

- Workflow or prompt name.
- Execution status.
- Execution start and finish.
- Total elapsed duration.
- Number of execution attempts.
- Number of measured execution attempts.
- Measurement coverage.
- Cost coverage.
- Total measured tokens.
- Estimated API-equivalent cost.
- Reporting limitations.

### Detailed Usage

| Phase | Model | Reasoning | Duration | Input | Cached | Output | Reasoning Tokens | Total | Est. Cost |
|-------|-------|-----------|----------|-------|--------|--------|------------------|-------|-----------|

Include separate rows for:

- Each workflow phase.
- Measured phase-agent subtotal.
- Orchestrator.
- Complete workflow total, when available.

### Usage Analysis

Where sufficient data exists, report:

- Highest token-consuming phase.
- Highest estimated cost phase.
- Percentage of input tokens served from cache.
- Percentage of output tokens used for reasoning.
- Opportunities for reducing token consumption.

Do not recommend changing models solely on token consumption
without considering execution quality and task complexity.

## Step 8: Publish Report

Support the following reporting destinations:

1. Current conversation.
2. Parent orchestrator.
3. Structured JSON output.
4. JIRA issue comment, when explicitly requested or configured
   by the calling workflow.

When invoked by a parent workflow, return the report to the
orchestrator for consolidated publication.

For a Build lifecycle, the calling stage publishes through the shared
[Jira reporting contract](../onyxkit-build/references/jira-reporting.md).
Return validated attempt measurements for the phase report and reconciled
phase and orchestration totals for EndBuild. Include token and pricing
coverage, pricing and FX provenance, and the UTC cutoff. Exclude transcripts,
incidental sensitive data, private runtime IDs and local telemetry paths.

Do not publish duplicate JIRA comments.

For direct JIRA reporting, use the comment title:

    OnyxKit | AI Usage Report

## Completion Criteria

- Available usage telemetry collected.
- Metrics validated.
- Execution attempts correctly attributed.
- Model pricing verified where available.
- Estimated costs calculated deterministically.
- Measurement and cost coverage identified.
- Reporting limitations documented.
- Report returned to the calling workflow or user.
