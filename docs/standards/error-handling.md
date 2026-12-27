# Error Handling

**Constitution basis**: [Principle IV](../constitution/constitution.md#iv-safe-failure-and-data-integrity).

## Requirements

- Handle failures deliberately and make partial failure visible. Never silently swallow exceptions. Preserve consistent state and retain enough diagnostic context for investigation while protecting sensitive implementation details.
- Set explicit timeouts for external calls. Limit retries to transient failures, bound the attempts and prevent unintended duplicate effects.

## Recommended practice

Classify expected failures at the boundary that can handle them. For workflows with multiple writes, document how a partial failure is detected and recovered. Verify failure, timeout and retry behaviour where those paths can affect correctness.
