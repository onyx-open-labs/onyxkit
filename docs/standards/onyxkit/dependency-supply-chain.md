# Dependency and supply chain security

Use this guidance when changing dependencies, registries, build tools or advisory handling.

## Constitution requirements

Principles I and VI of the [Onyx Base Constitution](../../constitution/constitution.md) require dependencies to have a clear purpose and follow documented architecture. Production code cannot depend on test-only components. Keep credentials out of source and diagnostics, use approved environment configuration and apply least privilege. Security-sensitive changes require explicit security consideration during review.

## Recommended practice

- Check the repository's supported sources, version and lockfile conventions, and available evidence of maintainability, compatibility, licence and advisory status.
- Review direct and transitive changes in the manifest, lockfile or build definition. Use the repository's approved restore, build and advisory checks where applicable.
- Identify provenance or advisory evidence that could not be verified. Record any applicable approved exception with its scope and review date.
