# Feature Specification: Phase Usage and Cost Reporting

**Feature Branch**: `task/OK-29-extend-onyxkit-usage-reporting-with-phase-usage-and-aud-cost-estimation`

**Created**: 2026-12-31

**Status**: Draft

**Input**: User description: "Extend OnyxKit usage reporting to provide accurate per-attempt and cross-session lifecycle usage and estimated AUD API-equivalent costs, with explicit coverage and privacy guarantees."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Understand a phase attempt (Priority: P1)

As an engineer reviewing a phase report, I need its attributable usage and estimated cost through a clear cutoff so that I can understand what the attempt consumed, including retries and failures, without counting activity twice.

**Why this priority**: Accurate attempt-level evidence is the foundation for trustworthy lifecycle totals.

**Independent Test**: Feed recorded usage for successful, failed, and retried attempts into a report and reconcile each reported amount to unique attributable records.

**Acceptance Scenarios**:

1. **Given** a phase attempt with measured usage and verified pricing, **When** its report is produced, **Then** it states the actual model, usage scope, phase, attempt, time bounds, cutoff, and estimated API-equivalent cost.
2. **Given** a failed attempt followed by a retry, **When** both are included in the phase evidence, **Then** each unique attempt is counted once and the failure is not omitted.
3. **Given** activity after the declared cutoff, **When** the report is produced, **Then** that future publication or response activity is excluded.

### User Story 2 - Interpret incomplete measurements (Priority: P1)

As an engineer, I need measured zero, unavailable telemetry, and unpriced usage to be distinguishable so that missing evidence is not mistaken for no usage or no cost.

**Why this priority**: Honest coverage is required for safe comparisons and reconciliations.

**Independent Test**: Exercise fixtures for measured zero and missing usage, price, or currency conversion and inspect usage and cost coverage independently.

**Acceptance Scenarios**:

1. **Given** a measured zero counter, **When** it is summarized, **Then** it remains zero and is not presented as unavailable.
2. **Given** missing usage, model pricing, service-tier pricing, or required FX data, **When** a report is produced, **Then** it labels the affected value unavailable or partial and identifies counted and missing coverage without substituting rates.
3. **Given** usage is available but its price is not, **When** the report is produced, **Then** token coverage remains measurable while cost coverage is separately incomplete.

### User Story 3 - Reconcile the lifecycle (Priority: P2)

As an issue owner preparing closeout, I need totals across sessions and phases to reconcile to retained attempts so that retries, EndBuild, and separately attributable orchestration work are included exactly once.

**Why this priority**: Lifecycle totals provide the complete view needed for reporting and review.

**Independent Test**: Build a multi-session fixture containing unique successful and failed attempts, retries, parent overhead, and EndBuild, then reconcile totals and coverage to the fixture.

**Acceptance Scenarios**:

1. **Given** attempts distributed across sessions, **When** lifecycle totals are produced, **Then** each unique attempt through the closure cutoff is included exactly once.
2. **Given** parent orchestration usage is separately attributable, **When** child and parent records are aggregated, **Then** parent overhead is included without overlapping child usage.
3. **Given** one or more attempts lack telemetry, **When** closure totals are reported, **Then** measured subtotals and missing-attempt coverage are stated separately and engineering completion is not blocked solely by telemetry absence.

### User Story 4 - Preserve privacy and existing reporting (Priority: P2)

As an issue owner, I need reports to avoid exposing private telemetry details while existing build usage reporting continues to work, so that the feature is safe to use and compatible with current workflows.

**Why this priority**: Reporting must remain safe and usable throughout the lifecycle.

**Independent Test**: Inspect generated public reports for private identifiers and sensitive contents, and compare existing build-report behavior against its current contract.

**Acceptance Scenarios**:

1. **Given** private session identifiers, transcript content, or local paths exist in measurement inputs, **When** a public report is produced, **Then** none of them appear in that report.
2. **Given** an existing build usage report, **When** the new reporting capability is enabled, **Then** existing reporting behavior remains compatible.
3. **Given** runtime usage telemetry is unavailable but verified session-log usage exists, **When** an attempt is reported, **Then** the existing fallback supplies the measurement; otherwise usage remains explicitly unavailable.

### Edge Cases

- Provider counters may expose cached input or reasoning as subsets of broader input/output totals; neither subset is added a second time.
- Provider snapshots may be cumulative; the same cumulative amount is not repeatedly summed.
- Parent telemetry may include child work; aggregation must avoid overlap while preserving separately attributable parent-only overhead.
- A retry may repeat report generation after measurements were already recorded; repeated reporting must not duplicate usage.
- A model or service tier may have no verified price, or a non-AUD price may lack a valid dated conversion rate.
- A usage source may be absent, partially populated, or available only for some attempts.
- Currency is already AUD; conversion must use an identity rate rather than a substituted external rate.
- Small amounts may round to zero at display precision; aggregation retains precision before four-decimal display rounding.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST report measured usage for each phase attempt, including failed attempts and retries, with its phase, attempt number, actual model, usage scope, start and end times, and declared measurement cutoff.
- **FR-002**: The system MUST use attributable runtime or verified session-log telemetry and MUST retain enough private correlation locally to reconcile a result to its source without exposing private identifiers, transcript content, or local paths in Jira reports.
- **FR-003**: The system MUST preserve provider token semantics: cached input and reasoning counters that are subsets MUST NOT be added to their parent totals; cumulative snapshots MUST NOT be summed as increments; and parent/child overlapping usage MUST be counted once.
- **FR-004**: The system MUST distinguish measured zero from unavailable usage and MUST report usage-measurement coverage separately from cost coverage.
- **FR-005**: The system MUST calculate estimated API-equivalent cost only from verified rates for the actual model and service tier. It MUST preserve precision through aggregation and display amounts to four decimal places.
- **FR-006**: The system MUST convert non-AUD costs using a verified, dated AUD exchange rate in the correct direction and MUST use an identity conversion for AUD-denominated rates. It MUST NOT substitute an unverified price or rate.
- **FR-007**: The system MUST label calculated amounts as estimated API-equivalent costs, not subscription charges or billed amounts.
- **FR-008**: The system MUST report phase-attempt totals through an explicit cutoff, excluding later publication or response activity, and MUST record reporting retries without duplicating prior measurements.
- **FR-009**: The system MUST aggregate unique lifecycle attempts across sessions, including failed/retried phases, EndBuild, and separately attributable parent orchestration overhead, while avoiding cumulative or overlapping double counts.
- **FR-010**: Lifecycle reports MUST provide separate token and cost coverage. Complete totals MUST be distinguished from attributable partial subtotals and MUST identify counted attempts, missing attempts, and unpriced portions when coverage is incomplete.
- **FR-011**: Missing telemetry MUST remain visible as unavailable and MUST NOT by itself block engineering progress or lifecycle closure.
- **FR-012**: The system MUST preserve compatibility with existing Build usage reporting.
- **FR-013**: Deterministic acceptance fixtures MUST cover cached and reasoning subsets, deduplication, scoped parent overhead, FX direction, missing prices, missing FX, missing usage, measured zero, and rounding.
- **FR-014**: Cross-session reconciliation MUST demonstrate inclusion exactly once of unique failed and retried attempts, EndBuild, and separately attributable orchestration through the declared closure cutoff.
- **FR-015**: The system MUST extend the existing `onyxkit-usage-reporting` capability and retain `Get-PhaseTokenUsage.ps1` as its fallback when runtime usage telemetry is unavailable.

### Key Entities

- **Phase attempt**: One execution of a lifecycle phase, identified by phase and attempt number and bounded by observed start, finish, and measurement cutoff.
- **Usage measurement**: Provider or verified session-log evidence with token categories, source scope, timestamps, and availability state.
- **Price record**: A verified rate associated with an actual model, service tier, currency, and effective date.
- **Exchange-rate record**: A verified dated conversion rate and direction used to express cost in AUD.
- **Lifecycle report**: A cross-session summary of unique phase attempts and separately attributable orchestration overhead with independent usage and cost coverage.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All deterministic usage fixtures reconcile exactly to their expected non-overlapping token totals, including fixtures with cached and reasoning subsets and cumulative snapshots.
- **SC-002**: Every lifecycle fixture reports each unique phase attempt, including failed and retried attempts and EndBuild, no more than once through its cutoff.
- **SC-003**: All fixtures with verified pricing and FX produce the expected AUD amount when rounded to four decimal places; fixtures with missing inputs are labeled partial or unavailable without substituted rates.
- **SC-004**: Every report states measurement scope and cutoff and distinguishes complete totals from partial subtotals with separate token and cost coverage.
- **SC-005**: No public Jira report fixture contains private telemetry identifiers, transcript content, credentials, or local filesystem paths.
- **SC-006**: Existing Build usage-reporting compatibility checks continue to pass after the extension, including the verified fallback when runtime telemetry is unavailable.
- **SC-007**: Telemetry absence alone causes zero engineering-progress or closure blockers in the specified workflow scenarios.

## Assumptions

- Existing OnyxKit usage reporting remains the user-facing foundation; the feature extends its phase and lifecycle evidence rather than introducing a separate reporting workflow.
- Actual model and service-tier identity are available from verified attempt metadata when execution occurs; if absent, pricing is not inferred from the requested model.
- Only verified provider or session-log measurements are eligible for reported values; unavailable observations remain explicitly unavailable.
- The phase or closure cutoff is recorded before its report is generated, so activity caused by publishing that report is outside its own measured scope.
- Existing lifecycle records may span conversations; stable private correlation is retained locally and public reporting uses only redacted projections.
- The approved traceability source is `docs/design/onyxkit-phase-workflow-specification.md`, specifically FR-027–030, NFR-003/007/008, and AC-11/12; prerequisite OK-28 is Done.

## Dependencies

- Existing `onyxkit-usage-reporting` capability and `Get-PhaseTokenUsage.ps1` fallback behavior.
- Verified actual model/service-tier price data and dated FX data for applicable non-AUD conversions.
- Existing phase-attempt and EndBuild lifecycle contracts for persisted attempt identity, time bounds, and report cutoffs.
- Existing Build reporting compatibility contract.
