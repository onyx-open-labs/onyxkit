# Logging

Use this guidance for diagnostics, correlation and audit events.

## Constitution requirements

Principle V of the [Onyx Base Constitution](../constitution/constitution.md) requires meaningful structured diagnostics and preservation of available correlation across boundaries. Exclude secrets and sensitive data from logs. Production systems define collection, retention and logging levels appropriate to the project. Audit logging follows applicable security, business and compliance requirements. Follow the [error-handling standard](./error-handling.md) for failure classification, boundary handling and reporting.

## Recommended practice

- Use the project's established event names and structured fields. Carry existing correlation identifiers through the affected requests, jobs or messages.
- Verify representative success and failure events and inspect their fields for sensitive input. Check the applicable destination, access and retention requirements when introducing an audit event.
- Record missing retention, redaction or audit criteria for the owning project to resolve.
