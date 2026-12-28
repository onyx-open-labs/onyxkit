# Standard Consumption Contract

The consumer-facing interface for OK-11 is the published Markdown guidance at `docs/standards/error-handling.md`. It applies across Onyx project types and must be used with each project's existing public contracts, language conventions, logging infrastructure, and supported runtime capabilities.

Consumers must be able to determine from the standard:

- how expected outcomes, cancellation, invalid configuration, dependency failures, and unexpected defects differ;
- where a failure is handled, how its original cause and useful context are retained, and what safe result callers receive;
- how timeouts, bounded retries, duplicate-effect protection, partial completion, and recovery are handled;
- what safe structured diagnostics and correlation are expected at the reporting boundary; and
- how critical success and failure paths are verified through normal entry points.

This is a documentation contract. It defines no API, CLI, event, file schema, error code, or implementation-specific recovery mechanism. Projects select those details through their existing contracts and supported capabilities.
