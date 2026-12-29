# Coding

Use this standard when writing, refactoring or reviewing production code, tests, scripts, tooling and examples in any Onyx project. It applies to contributors and AI assistants. Follow the consuming repository's instructions, project constitution where present, and adopted standards. Use its supported language, tooling and architecture. See the [standards index](./README.md) for how to confirm adopted versions.

## Baseline requirements

These requirements summarize the [Onyx Base Constitution](../../constitution/constitution.md). Apply the version adopted by the consuming repository.

- Give functions, classes and modules cohesive responsibilities. Express intent through domain names and make required dependencies explicit. Give each abstraction a clear purpose and follow the documented dependency boundaries.
- Validate external inputs and enforce domain invariants. Handle failures deliberately, preserve consistent state and make partial failure visible.
- Keep changes within the agreed scope. Preserve public behaviour unless the change explicitly calls for a different result.
- Preserve observable behaviour when refactoring. Address compatibility, migration impact and recovery when changing a public contract or persistent data.
- Verify behaviour changes with appropriate automated tests or record why automation is impractical and provide alternative evidence. Report verification outcomes and limits accurately.

## Recommended practices

### Keep the design proportionate

- Choose the simplest design that meets current requirements. Separate business rules from infrastructure and presentation where those concerns exist. Let clarity and cohesion guide the size of a function or module.
- Extract a step when naming it makes the workflow easier to follow, test or change. Share a rule when its callers should change together. Keep similar-looking code separate when it expresses different rules.
- Make required dependencies visible through parameters, constructors or the stack's equivalent. Add an interface or layer when it serves a real boundary, enables useful testing or supports implementations the project needs.

### Make intent and effects visible

- Name operations for their observable behaviour. Give meaningful thresholds and states names, and supply environment-specific values through configuration.
- Make normal and failure paths easy to trace. Use guard clauses when they clarify preconditions or early exits.
- Keep queries free of state changes. Make writes, publication and external calls apparent at the call site or in the operation's contract.
- Use comments to explain business constraints or external limitations that the code cannot convey clearly. Update affected comments when behaviour changes.

In .NET projects, this C# example uses a named state check to express the cancellation rule.

```csharp
if (order.IsCancelled)
{
    return OrderResult.Cancelled(order.Id);
}
```

### Make contracts and failure behaviour explicit

- Validate external input at system boundaries and enforce domain invariants where state changes. Keep transport and persistence details out of public contracts unless the project has accepted that coupling. Map between representations when it protects a boundary or clarifies intent.
- Use types and conventions that communicate required values, absence and ownership. Return an empty collection for zero results and a distinct outcome when results are unavailable or the operation fails. Expose read-only collection interfaces where callers should have read access only.
- Handle errors where the code can recover, translate them for a boundary or add useful context. Preserve the cause and make partial failure visible. Use structured diagnostics and exclude secrets and sensitive data.
- Follow the stack's async and resource lifetime conventions. Await operations or transfer responsibility for their completion and failure explicitly. Propagate cancellation where supported and avoid blocking asynchronous execution paths. Check failure and cancellation paths when they affect observable behaviour.

In .NET projects, follow the repository's `Async` naming convention, pass a `CancellationToken` where appropriate and avoid `.Result` and `.Wait()` on asynchronous paths.

### Keep changes focused

- Inspect affected code, contracts and tests before editing. Reuse established patterns where they fit and keep unrelated renames, formatting and refactoring outside the change.
- Identify the observable behaviour a refactor must preserve. For an intended public contract or persisted-data change, identify affected consumers, assess compatibility and migration impact, and plan recovery. Update affected tests, documentation and migration guidance as applicable.
- Follow the selected stack's naming, formatting, type and async conventions. Use the repository's formatter and lint commands where configured.

### Verify and report the change

- Verify observable behaviour through the entry points callers use. Keep tests deterministic, independent and repeatable. For a defect, start with a failing reproduction when practical and run it with the relevant regression checks after the fix.
- Review the diff for cohesion, clear dependencies, visible side effects and handling of failure paths. Run the applicable repository-approved checks and report which passed, failed, were blocked or were omitted. Give the reason for blocked or omitted checks and record alternative evidence where available.

## Using this standard with Spec Kit

Use the active feature's artifacts to record and review the change.

- Record requirements, intended behaviour and acceptance criteria in `spec.md`.
- Record design boundaries and applicable standards decisions in `plan.md`.
- Record implementation and verification work in `tasks.md`.

Update the artifact that owns a changed requirement or design decision. Review the implementation and evidence against these artifacts and the adopted constitution.

## Related standards

- [Naming conventions](./naming-conventions.md)
- [Repository and architecture](./repository-architecture.md)
- [Testing](./testing.md)
- [Error handling](./error-handling.md)
- [Logging](./logging.md)
- [Security and configuration](./configuration-security.md)
- [Contracts and compatibility](./contracts-compatibility.md)

If the consuming repository lacks an applicable topic or approved verification command, record what is unavailable and how it limits verification.
