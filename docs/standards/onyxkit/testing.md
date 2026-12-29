# Behaviour-Focused Testing

Follow [the Onyx Base Constitution](../../constitution/constitution.md#iii-behaviour-focused-testing) and use the project's supported test tools.

## Requirements

- Behaviour changes require appropriate automated tests. When automation is impractical, record the reason and provide alternative evidence.
- Test observable behaviour and keep tests deterministic, independent and repeatable. Cover success and material failure paths through the normal entry points of critical workflows. Follow the [error-handling standard](./error-handling.md) for applicable checks, including exclusion of sensitive details and preservation of correlation in errors and logs.
- Assess test quality and relevant coverage. A coverage percentage alone is insufficient evidence.

## Scope

Apply this standard to behaviour changes, defect fixes, refactoring and verification of Onyx applications, APIs, CLIs, libraries, jobs, integrations and automation. Use the project's supported test framework, conventions and commands. Plan verification alongside the change and scale it to the risk and impact.

## Test observable behaviour

- Assert outcomes callers or operators can observe, such as a response, exit status, stored state, emitted event or required audit record. Include boundary, invalid-input, permission, compatibility, concurrency, retry and idempotency cases when the change affects them.
- When automation is impractical, record the reason and provide alternative evidence that identifies the scenario, environment, expected result and actual outcome.
- Prefer test-driven development where practical. Write a test that fails for the expected reason, make the smallest change that passes it, then refactor with the tests passing.
- For defects, reproduce the reported behaviour and add a regression test where practical. After the fix, run the reproduction and related regression checks using the entry points callers use. For refactoring, use existing or narrowly targeted tests to confirm that public behaviour is preserved.

## Choose the smallest test that gives reliable evidence

- Use unit tests for isolated rules, validation, calculations and transformations. Use integration tests when an isolated test cannot verify an interaction with a boundary such as a database, file, queue or service adapter.
- Use contract tests for compatibility of public APIs, CLI behaviour, events, schemas and supported file formats. Reserve end-to-end tests for critical workflows that need verification across a running system.
- Use performance or resource tests when the project has a measurable requirement. Record the workload, environment and target so others can interpret the result.
- Use manual verification where appropriate for exploratory, visual, operational or hardware checks. For documentation changes, verify the affected links, examples and instructions as applicable.

## Keep tests readable and repeatable

- Name the scenario, condition and expected behaviour using the project's conventions. Make setup, action and assertions easy to distinguish. Use small, intentional fixtures and assert only what matters to the scenario.
- Use deterministic fixtures and keep tests independent of execution order. Control time, randomness, shared state and external dependencies where relevant. Use test doubles at boundaries where they improve control, and exercise the real business logic. Use isolated environments and test data when checking real dependencies.
- Run fast checks locally and in pull requests. Run slower checks through the project's approved CI or release workflow as appropriate to the risk.
- Treat flaky tests as defects. If quarantine is needed, record the reason, owner and condition for restoring the check.

## Verify and report

Run the repository-approved checks required for the change. Record which checks passed, failed, were blocked or were omitted, and report any manual checks and their actual outcomes.

Use coverage reports to identify gaps in behaviours and risks, and apply any thresholds the project has adopted. In review, assess whether each new or changed test would catch a meaningful regression and can run repeatably in its intended environment.

## Spec Kit projects

Define observable acceptance criteria in the feature specification. Map the verification approach to those criteria in the plan and record the test environments or dependencies involved. Link test and evidence tasks to the criteria alongside the implementation work. Review the implementation and recorded results against the same criteria, paying particular attention to error paths and public contracts.
