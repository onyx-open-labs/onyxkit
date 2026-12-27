# Coding

Use this guidance for implementation, refactoring and code review. See Principle II of the [Onyx Base Constitution](../constitution/constitution.md) for the governing rule.

## Baseline requirements

- Express intent through domain names, cohesive responsibilities and explicit dependencies.
- Keep changes within the agreed scope. Preserve public behaviour unless the change explicitly calls for a different result.
- Preserve observable behaviour when refactoring. Address compatibility, migration impact and recovery when changing a public contract or persistent data.

## Recommended practices

- Follow the selected stack's naming, formatting, type and async conventions. Use the repository's formatter and lint commands where configured.
- Prefer the smallest cohesive change. Extract shared logic when it has a clear role and keeps existing callers correct.
- Follow the ecosystem's cancellation and resource lifetime conventions when changing asynchronous code. Check failure and cancellation paths if they affect observable behaviour.
- Review the diff against the intended outcome. Use behaviour-focused regression checks for paths the change could affect.
