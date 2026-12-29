# Contracts and compatibility

Use this guidance for public APIs, CLI behaviour, events, exported files and other interfaces that callers rely on. See Principle II of the [Onyx Base Constitution](../../constitution/constitution.md) for the governing rule.

## Baseline requirements

- Preserve public behaviour except where the agreed scope calls for a change. Preserve observable behaviour during refactoring.
- Address compatibility, migration impact and recovery when changing a public contract.

## Recommended practices

- Identify affected consumers and versions, including automation. Document changes to inputs, defaults, outputs and errors. For CLI changes, consider exit codes and machine-readable output.
- Use the project's versioning and deprecation rules to plan intentional breaks. For a staged rollout, check which old and new versions must interoperate and how to recover if deployment stops partway.
- Verify affected behaviour through the actual public interface. Include representative existing callers, payloads or files where compatibility is expected, and record any combinations that could not be checked.
