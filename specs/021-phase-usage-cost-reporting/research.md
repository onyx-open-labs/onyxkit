# Research: Phase Usage and Cost Reporting

## Existing architecture and compatibility

**Decision**: Extend `OnyxKitLifecycle.psm1` and `.agents/skills/onyxkit-usage-reporting/SKILL.md`; retain `.agents/skills/onyxkit-build/scripts/Get-PhaseTokenUsage.ps1` as the fallback. Keep one local lifecycle usage entry per unique phase-attempt scope and aggregate from those entries.

**Rationale**: The installed calculator already validates nonnegative integer counters and subset bounds, computes inclusive input/output once, prices uncached/cached/output separately, uses decimal arithmetic, requires exact actual model and tier matches, and preserves price/FX source dates. The aggregator deduplicates scope IDs, rejects conflicting duplicate measurements, excludes overlap-marked measurements and measurements beyond cutoff, and tracks token/cost coverage independently. Existing PowerShell fixtures cover these behaviors and the fallback's intended child/first-completed-turn attribution.

**Alternatives considered**: A new provider billing client or parallel reporting subsystem would duplicate current mechanisms and add dependencies without requirement. Summing raw snapshots would double count cumulative counters. Replaying telemetry retrieval on a report retry risks changed totals and duplicate effects; reuse retained verified measurements instead.

## Token semantics and attribution

**Decision**: Retain verified provider/source semantics with each measurement; for inclusive counters use `input + output` once, with cached input a subset of input and reasoning a subset of output when provider semantics establish that relationship. Resolve cumulative snapshots to the last valid in-cutoff observation for a scope. Use stable unique scope IDs, and never add an overlapping parent/child measurement to the attributable subtotal.

**Rationale**: These semantics are explicit in the usage-reporting skill, existing calculator, source workflow specification and deterministic tests. Provider-specific semantic changes require verified documentation/evidence and a distinct mapping rather than assuming all providers are inclusive.

**Alternatives considered**: Adding cached/reasoning subsets to aggregate totals violates provider accounting. Treating a parent total as parent-only when it includes child work duplicates counts. Treating absent telemetry as zero fabricates a measurement.

## Pricing and cost label

**Decision**: Price only from an approved dated local record or verified official source, matching actual model, service tier and all applicable pricing qualifiers. Retain category rates, source and effective/retrieval date with the attempt measurement. If unsupported/missing rate metadata exists, leave cost unavailable/partial while preserving token measurement. Label all values as estimated API-equivalent cost, never as charges or invoice amounts.

**Rationale**: The current lifecycle helper enforces actual model/tier identity and provenance. Official OpenAI pricing presents model/category-specific rates and additional rate conditions, so a single static or inferred rate is not generally safe ([official pricing](https://developers.openai.com/api/docs/pricing)). Rates are temporally and contextually variable; no live value is pinned here.

**Alternatives considered**: Requested model, neighboring model, default tier, present-day live pricing, subscription price or guessed rate are not evidence for the actual execution's API-equivalent cost. Building automatic rate scraping is outside the authorized feature scope.

## Foreign-exchange conversion

**Decision**: Require a dated, verified `native currency -> AUD` factor with source, date and direction; use exact identity factor for AUD. An approved local snapshot is preferred. If using the Reserve Bank of Australia table, which reports units of foreign currency per AUD, derive AUD per foreign unit by reciprocal and preserve the source direction/transformation. Use it only if the applicable policy accepts this indicative series; the RBA itself says these tables should not be relied on for regulatory or commercial purposes ([RBA exchange rates](https://www.rba.gov.au/statistics/frequency/exchange-rates.html)).

**Rationale**: Cost formula multiplies native cost by AUD per native unit; an inverted or undated rate produces incorrect/unreproducible values. The installed helper already validates the expected direction and identity conversion.

**Alternatives considered**: Current spot rate, an undated rate, a rate in the wrong direction, or silent fallback to another source must not be used. When FX is absent or disallowed by policy, report unpriced cost.

## Local evidence, public projection and cutoffs

**Decision**: Retain source scope IDs, raw usage evidence, lifecycle correlation and reproduction inputs only in ignored repository-local lifecycle state. Public projection includes safe phase/attempt/model/time/cutoff/counters/coverage and non-sensitive rate provenance but excludes private identifiers, transcripts, credentials, incidental sensitive data and local telemetry paths. Capture a cutoff before report generation; publication/reply work occurs after and is excluded. A report retry reuses prior measurements and references the same report operation.

**Rationale**: Constitution principles IV/V/VI and workflow NFR-003/007 require recoverable correlation, safe failure and privacy. Existing `Get-OnyxPublicPhaseEvidence` is explicitly a projection and has tests ensuring it omits private data.

**Alternatives considered**: Public session IDs or file paths are unnecessary for human reconciliation and increase privacy risk. Counting the report's own future activity creates a self-referential measurement and breaks retry idempotency.

## Testing and standards

**Decision**: Use deterministic PowerShell fixtures through existing test entry points, isolating time, pricing, FX and telemetry. Preserve compatibility tests and add edge cases for the complete feature matrix. Apply the present constitution plus `testing.md`, `repository-architecture.md`, `configuration-security.md`, `contracts-compatibility.md`, and `data-migrations.md` guidance.

**Rationale**: These tests observe calculator and lifecycle behavior without requiring external provider or Jira services. The standards index is present and identifies constitution version 0.5.0 as baseline authority; it requires confirming adoption against `main` or adoption records. Merge adoption is not established by this planning branch, so standards are applied as the available baseline guidance without claiming an effective merge date.

**Alternatives considered**: Network-backed tests against live rates/pricing would be nondeterministic and risk relying on current rather than recorded rates. No tests are run during this plan-only phase.

## Unresolved implementation questions

- Which exact policy-approved local schema/paths currently hold price and FX snapshots, and what is their version/retention/migration rule? Resolve by inspecting active lifecycle policy and representative records before implementation; do not introduce a competing source.
- What report retry/measurement storage shape is currently serialized for every phase, including failed attempts? Resolve against lifecycle readers/writers before schema evolution and keep old records readable.
- Which non-OpenAI providers, service tiers, billing categories or price qualifiers must be supported in this iteration? If no verified source mapping exists, mark those cases unpriced; do not block usage reporting.
- Which approved FX policy supersedes RBA for any business/commercial comparison? If none is specified, keep the estimate explicitly indicative or unavailable in accordance with project policy.

These questions do not prevent the design contract: the acceptance criteria can be satisfied with verified fixtures and unavailable states without inventing a provider rate or requiring a live feed.
