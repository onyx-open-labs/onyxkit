# Logging

Apply this standard to diagnostic and audit events in Onyx services, workers,
CLIs, scripts and automation. Reuse the repository’s logging infrastructure and
follow its adopted constitution, project standards, data classification and
platform requirements. Apply production collection and audit controls where
the project’s capabilities and obligations call for them.

## Constitution requirements

Principle V of the [Onyx Base Constitution](../../constitution/constitution.md) requires meaningful structured diagnostics and preservation of available correlation across boundaries. Exclude secrets and sensitive data from logs. Production systems define collection, retention and logging levels appropriate to the project. Audit logging follows applicable security, business and compliance requirements. Follow the [error-handling standard](./error-handling.md) for failure classification, boundary handling and reporting.

## Event structure and naming

- Emit structured records using the adopted exporter schema. Preserve equivalent
  native fields when mapping records to the exporter. Prefer JSON for managed
  console collection, with one record per line where the collector expects it.
- Include a UTC timestamp, severity, concise message, stable event name and
  emitting application or component for significant events. Include environment
  and version where available.
- Use stable names such as `job.import.failed` and put searchable context in
  structured fields. Preserve event names and field meanings used by dashboards
  and alerts, or update affected consumers as part of an intentional change.

## Severity and exceptions

| Level | Use |
| --- | --- |
| Trace or Debug | Detailed diagnostics. |
| Information | Meaningful events during expected operation. |
| Warning | Recoverable degradation. |
| Error | A failed operation that requires attention. |
| Critical | Severe loss of availability or integrity. |

Classify expected business outcomes by their operational impact. Use the
logger’s structured-field and exception APIs. Report an unexpected failure at
the boundary responsible for handling or reporting it, and avoid duplicate
reports at other layers. Include a safe error type or code and enough context
to diagnose the outcome. Include exception text and stack traces only when they
are safe and useful.

## Correlation and indexed labels

Carry available trace and span context across supported boundaries. Include
request, job, message or workflow identifiers where they help join records.
Keep trace and operation IDs in structured fields or metadata. Limit indexed
labels to bounded dimensions such as environment and severity. Keep unbounded
or high-cardinality values out of indexed labels.

## Data protection

Exclude credentials, secrets, sensitive personal or commercial information,
and unapproved raw payloads from all fields, messages, exception details and
logging scopes. Allowlist useful fields at sensitive boundaries and use approved
references or redaction where needed. Inspect representative emitted records
for leaks.

## Audit logging

Keep required audit events logically separate from diagnostics. Capture the
time, event or action, actor, target, outcome and permitted correlation context
where applicable. Follow the approved audit policy for access, integrity,
retention and delivery failures. Diagnostic sampling must never drop required
audit events. Apply the project’s explicit delivery failure policy when audit
logging is mandatory.

## Production diagnostics and CLI output

- Define production log levels, sinks, collection, access, redaction,
  retention and sampling as applicable. Default high-volume Trace and Debug
  output to off in production. Avoid expensive payload formatting and repetitive
  events. Define how the application handles diagnostic sink failures.
- Preserve documented CLI output and exit behaviour. Send diagnostics to the
  repository’s designated stream or sink so machine-readable output stays
  parseable with logging enabled.

## Spec Kit and verification

- Capture operator-visible diagnostics, audit obligations and output
  compatibility in `spec.md` or the relevant contract when they are part of
  acceptance. In `plan.md`, record the chosen fields, correlation boundaries
  and sinks where they affect the design. Add proportionate checks to `tasks.md`.
- Check representative records for success, recoverable degradation and
  failure. For an import job, for example, review `job.import.completed` at
  Information, `job.import.retrying` at Warning when a transient failure causes
  degradation, and `job.import.failed` at Error when the operation fails and
  needs attention. Verify stable event names and field meanings, available
  correlation across boundaries, and that redaction keeps sensitive values out
  of emitted records.
- Where applicable, verify that CLI output remains parseable and exit behaviour
  matches the contract. Check that production records reach the intended sink
  and that required audit events survive diagnostic sampling and follow the
  approved audit delivery failure policy. Report unexecuted checks and known
  verification limits.
