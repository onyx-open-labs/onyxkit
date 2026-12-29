# Security and configuration

Use this guidance for trust boundaries, access controls, configuration and external input. See Principle VI of the [Onyx Base Constitution](../../constitution/constitution.md) for the governing rule.

## Baseline requirements

- Keep secrets outside source control and diagnostic output. Supply environment-specific values through configuration.
- Validate external inputs, enforce domain invariants and apply secure defaults and least privilege.
- Explicitly assess the security impact of security-sensitive changes during review.

## Recommended practices

- Identify the callers, identities, operations and resources each affected boundary protects. Use the project's approved secret provider and configuration schema.
- Check the expected response to missing or invalid configuration and invalid input. Validate external input at the boundary where practical. Verify denied access alongside permitted access when authorisation changes.
- Record the verification commands, evidence and any unresolved access assumptions without exposing credential values or sensitive data.
