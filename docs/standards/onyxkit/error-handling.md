# Error Handling

**Constitution basis**: [Principle IV](../../constitution/constitution.md#iv-safe-failure-and-data-integrity).

Apply this standard to Onyx applications, APIs, CLIs, background jobs, integrations, scripts and automation. Use each project's adopted error contracts, language conventions and logging infrastructure. Leave operations in a consistent or recoverable state and give callers and operators enough information to act.

## Requirements

### Classify and handle failures at the right boundary

- Distinguish expected outcomes such as invalid input, conflicts and business rejections from cancellation, dependency failures, invalid configuration and unexpected defects. Use the project's existing result types, error codes or specific exceptions. Return expected rejections through the normal caller contract and reserve defect reporting for unexpected defects.
- Handle a failure where the code can recover, add actionable context or translate it for the caller. Preserve the original cause and stack on translation or rethrow. Never silently swallow exceptions. Treat an expected condition as resolved only when the intended result still holds, as when a temporary file slated for deletion is already absent.
- Validate critical configuration before accepting work. Fail startup with a clear, safe diagnostic when required configuration cannot be used.

### Keep public errors safe and consistent

- Follow the published error format. For APIs, choose the status that matches the caller-visible outcome and include a stable error code and correlation reference where supported. For CLIs, preserve documented exit codes and keep diagnostics out of machine-readable results.
- Use safe error messages and give callers an actionable next step when one is known. Exclude raw exceptions, stack traces, dependency diagnostics, credentials and sensitive data from public errors. Follow the project's access-control policy for disclosing whether a protected resource exists.
- Log unexpected failures at the boundary responsible for reporting the outcome, using safe structured context and available correlation in line with the [logging standard](./logging.md). Report the same failure from multiple layers only when each record adds distinct operational evidence.

### Bound retries and protect state

- Set an explicit timeout for each external call. Propagate cancellation where supported, including during calls and retry delays, and stop further attempts when cancelled. Keep timeouts and retry delays within the overall operation budget.
- Retry only failures classified as transient. Set a maximum attempt count and use backoff, adding jitter where concurrent retries could synchronise. Make retry exhaustion visible and keep cancellation distinct from dependency failure or exhaustion.
- Guard against unintended duplicate effects before retrying. A timeout can leave the outcome unknown even when a side effect succeeded. Before repeating the operation, use the project's idempotency, deduplication, reconciliation or status-check mechanism, or establish that duplicates are explicitly acceptable under the project's contract.
- Make partial completion visible. Record which steps succeeded, what failed and what can safely resume or be retried. For jobs and message consumers, record durable status or use the project's failed-message or dead-letter path where supported. Bound attempts before routing repeatedly failing work for investigation. Stop or restart a worker that cannot safely continue.

### Verify through normal entry points

- Test success and material failure paths for critical workflows through the entry points callers use, following the [testing standard](./testing.md). Where applicable, verify input rejection, API and CLI error contracts, timeouts, cancellation, retry exhaustion, duplicate prevention, partial failure and job recovery.
- Check that public errors and logs exclude sensitive details and carry the expected correlation where supported. Record verification limits.

### Record feature-specific obligations in Spec Kit

- Capture caller-visible errors, timeout and recovery expectations, and partial-success semantics in the feature specification or contract when they are acceptance criteria.
- Use the implementation plan to describe failure boundaries and decisions about timeouts, retries, state protection and recovery. Put the verification work in the feature tasks.

## Recommended practice

Use the project's normal boundaries. API middleware and CLI entry points can translate failures for callers, while job runners and integration adapters can add context or recover where appropriate.

Choose a transaction, outbox, compensation or recovery procedure suited to the operation to keep state consistent or recoverable.

Use controlled failures where practical to exercise the timeout and recovery paths.
