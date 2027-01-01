# Data Model: Phase Usage and Cost Reporting

## Scope identity

### PhaseAttemptUsage (private lifecycle record)

One retained record per unique lifecycle phase attempt. It is keyed by the immutable phase-attempt ID (and carries the phase and attempt ordinal for human-readable reporting). A failed attempt remains a record; a retry creates a distinct attempt ID. Reporting retries reuse this measurement and do not create another engineering attempt.

| Field | Type | Rule |
|---|---|---|
| `scope` | opaque string | Stable private unique measurement scope; not projected to Jira. |
| `phaseAttemptId` | opaque string | Stable lifecycle attempt association; private. |
| `phase` | string | Lifecycle phase name. |
| `attempt` | positive integer | Attempt ordinal within its phase. |
| `status` | enum/string | Observed result including failure; not a proxy for whether usage exists. |
| `requestedModel` | string/null | Context only; never a pricing key when actual model is absent. |
| `actualModel` | string/null | Verified actual model identity; absent means no inferred pricing. |
| `serviceTier` | string/null | Verified tier/endpoint/billing mode required by applicable rate record. |
| `reasoningEffort` | string/null | Execution metadata where available; not added to token totals by itself. |
| `startedAt` / `finishedAt` | UTC timestamp/null | Bounds of observed attempt; finish cannot precede start. |
| `cutoff` | UTC timestamp | Immutable end of included measurement window; later publication/response excluded. |
| `source` | enum/string | Verified runtime, API response, session log or retained verified record. |
| `sourceReference` | private string/null | Private correlation to evidence; never public. |
| `semantics` | enum/string | Verified counter semantics such as inclusive; required before deriving totals. |
| `inputTokens` | nonnegative integer/null | Inclusive parent input count where semantics say so. |
| `cachedInputTokens` | nonnegative integer/null | Subset of input; must not exceed it. Null differs from measured zero. |
| `outputTokens` | nonnegative integer/null | Output count according to source semantics. |
| `reasoningTokens` | nonnegative integer/null | Subset of output where verified; not an extra addition in that case. |
| `totalTokens` | nonnegative integer/null | Derived/reported value with source discrepancy retained when applicable. For inclusive semantics, input + output. |
| `usageCoverage` | `Measured` / `Partial` / `Unavailable` / `Not run` | Independent from cost coverage; zero is measured. |
| `price` | object/null | Exact actual model/tier, token-category rates, currency, applicable qualifiers, source and effective/retrieval date. Missing/ambiguous means unavailable cost. |
| `exchange` | object/null | `from`, `to=AUD`, positive decimal factor, explicit direction, date and source; AUD uses identity. |
| `nativeCost` / `estimatedAud` | decimal/null | Unrounded values; calculated only with complete verified inputs. |
| `costCoverage` | `Estimated` / `Partial` / `Unavailable` | Independent from usage coverage. |
| `overlaps` | boolean | Indicates this scope must not be added because verified counters include another expected scope. Preserve the record and report its exclusion. |
| `exclusions` | list of safe reason codes | Explains unavailable/overlapping/out-of-cutoff evidence without leaking private data. |

### OrchestrationUsage (private lifecycle record)

Same measurement fields and semantics as `PhaseAttemptUsage`, but keyed by a unique orchestration interval/scope. A parent counter that includes child work is `overlaps=true` unless verified parent-only increments permit a non-overlapping measurement. Missing parent-only usage remains uncovered rather than being calculated by unsupported subtraction.

### PriceRecord

Verified effective record matching actual model, service tier and any applicable context/endpoint/billing qualifier. Contains input, cached-input and output rates per defined unit, native currency, source, effective date and retrieval date. Separate billing categories are represented only when official semantics require them. It is evidence for an estimate, not a billed charge.

### ExchangeRateRecord

Verified positive decimal factor converting one unit of native currency into AUD, with `from`, `to`, direction, date, source and any documented inversion/transformation. Same-currency AUD conversion is exactly `1`. No current-rate lookup is permitted during reconstruction if the original dated evidence is retained.

### LifecycleUsageSummary

Derived, non-authoritative output for an explicit closure cutoff: expected unique scopes, counted scopes, token subtotal and coverage, cost subtotal and coverage, missing/unpriced/overlap/out-of-cutoff scope counts or safe labels, and cutoff. Token and cost counts are independent. A total may be called complete only when all expected applicable scopes are covered; otherwise it is an attributable subtotal, never a complete total.

### PublicUsageReport

Allowlisted projection of attempt or lifecycle summary: issue/lifecycle public correlation, phase and attempt, result, actual model/tier where safe, UTC bounds and cutoff, measured counters, displayed four-decimal AUD estimate, separate usage/cost coverage, provenance and limitations. MUST omit private scope/runtime/thread IDs, transcript or prompt contents, credentials, raw rollout payloads and local paths.

## Invariants and transitions

- `scope` is unique within the expected lifecycle set. Same scope + same data is idempotent; same scope + conflicting data is an error requiring reconciliation.
- Non-null counters are nonnegative integers. Cached input <= input; reasoning <= output only for verified subset semantics.
- Missing/null is not zero. All-zero valid counters represent measured zero.
- `finishedAt >= startedAt` when both exist; usage source observation and cutoff are UTC and no selected observation exceeds cutoff.
- Cumulative snapshots are observations of one scope, not increments. Retain one verified in-cutoff total (normally final eligible snapshot) and do not sum snapshots.
- Cost eligibility requires measured counters, verified exact rate match and any required dated FX. Cost may be unavailable while tokens remain measured.
- Pricing/FX rates and calculated decimal amounts remain precise through aggregation; only presentation rounds to four fractional decimal places.
- Reports include failed/retried attempts once by unique ID. EndBuild's measurement cutoff excludes its own later report publication or response.
- Public report is derived from retained evidence; generating or retrying it does not mutate the measurement or duplicate usage.

## Record lifecycle

Attempt begins -> measurement recorded through declared cutoff -> verified measurement/rate evidence retained -> public attempt projection emitted. At closure, collect expected unique attempt and orchestration scopes across sessions -> validate/deduplicate -> calculate independent token/cost summaries -> emit redacted closeout projection. Missing, conflicting or unpriced evidence remains visible; no engineering state is blocked solely by telemetry absence.
