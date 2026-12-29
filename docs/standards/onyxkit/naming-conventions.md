# Naming conventions

Use this companion to the [coding standard](./coding.md) when naming production code, tests, scripts, packages, repository files and public interfaces. Apply the consuming project's constitution and adopted standards. See the [standards index](./README.md) to confirm adoption. Guidance pending merge to `main` remains a proposal.

## Baseline requirements

Principle II of the [Onyx Base Constitution](../../constitution/constitution.md#ii-clear-code-and-focused-changes) requires code to communicate intent through domain names. Changes MUST stay within the agreed scope and preserve public behaviour unless the change explicitly calls for a different result. Changes to public contracts MUST address compatibility, migration impact and recovery.

## Recommended naming practices

Check the repository's instructions, formatter and linter configuration, and surrounding code. Follow the supported language and ecosystem and the repository's established conventions within its adopted requirements. The defaults below apply where those conventions leave a choice.

- Use terms from the domain, public documentation and active feature requirements. Choose specific, searchable names such as `overdueInvoices` and `retryCount`. Use acronyms familiar to the intended readers and follow local acronym casing.
- Use nouns or noun phrases for concepts and values, verbs for operations, and predicates such as `isActive` or `canRetry` for booleans. Qualify broad roles with their purpose, as in `OrderSubmissionProcessor` for the component that processes order submissions.
- Make side effects visible in operation names. Use verbs such as `create`, `save`, `send` and `delete` when those actions occur. A query named `getOrder` promises a read.
- Follow local conventions for identifier casing, file and folder names, scripts and packages. Prefer lowercase for general folders such as `docs/` and `tests/` where the ecosystem permits it. When adding or renaming a path, check that references match its exact case, including on case-insensitive workstations.
- Name tests for the expected behaviour and the condition under which it holds. Follow the repository's test naming pattern and verify that a reader can tell what failed from the test name.

## C# and .NET guidance

Apply these conventions in .NET repositories using C#, subject to their established conventions and tooling.

- Choose project names that reflect the repository's architecture. Use PascalCase for namespaces, types, methods, properties, events, enum members and constants. Align namespaces and primary type filenames with the project structure where practical.
- Prefix interfaces with `I`, as in `IOrderRepository`. Use camelCase for parameters and locals. Follow the project's private-field convention, such as `_camelCase`. Use the `Async` suffix for task-returning asynchronous operations where the project convention calls for it.
- Use names such as `CreateOrderRequest` and `OrderSummary` to distinguish transport and result models. Choose specific enum members such as `OrderStatus.Draft` and descriptive generic parameters such as `TEntity` when they clarify a role.
- Where the repository uses companion test projects, a name such as `Billing.Tests` makes its relationship to the production project clear. In a repository that uses this naming pattern, `AllocateIds_ShouldStartAtOne_WhenLastStockIdIsEmpty` identifies the expected result and its condition.

## Review intentional public renames

Preserve published and established local names during unrelated changes. Identify consumers and references before renaming an API identifier, CLI command or option, configuration key, schema field, event, serialised field or documented path. Include automation, existing payloads and maintained versions where applicable.

Assess what breaks for existing consumers or data. Decide whether to provide an alias or deprecation period, migrate consumers or data, or make a coordinated breaking change. Record the decision and any recovery steps using the project's [contracts and compatibility guidance](./contracts-compatibility.md). Update affected references, tests and documentation, and verify the supported consumer paths.

In a Spec Kit feature, use the terms defined by the active specification and feature contracts. Contributors MUST record an intentional change to a public name and its compatibility implications in the specification or design artifact that owns the decision. Align the affected specification, feature contracts and their references so they describe the same public names and migration behaviour.
