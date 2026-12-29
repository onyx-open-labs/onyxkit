# Research

## Execution boundaries

**Decision**. Keep skills as the authenticated host entry points and use one PowerShell module for deterministic parsing, policy, state and cost. **Rationale**. Existing Build already calls Spec Kit and delegates in the host, and the bootstrapper ships scripts under skill roots. **Alternatives considered**. A second executable orchestrator would duplicate host skill dispatch and require another connector authentication path.

## Persistence and recovery

**Decision**. Store a versioned private record under the Git worktree administrative directory and use atomic replacement under an exclusive lock. Validate repository, issue and branch identity, and reconcile uncertain writes by observable evidence. Retain active entries and document explicit archive/removal for closed records. **Rationale**. Runtime data remains out of Git and an interrupted write leaves prior state intact. **Alternatives considered**. A committed project record would distribute private metadata and introduce unrelated changes.

## Model routing

**Decision**. Preserve existing economy and capability mappings as configurable project defaults and verify the configured model and effort against the invocation runtime. **Rationale**. Model names in old guidance do not prove availability. **Alternatives considered**. Silent model substitution would invalidate policy and reported attribution.

## Reports and rates

**Decision**. Require a connector path that can resolve an account and verify a native Jira mention after posting. Use only validated local or official dated pricing and FX evidence and mark gaps unavailable. **Rationale**. Native mentions and service-tier pricing must be confirmed at execution time. **Alternatives considered**. Plain-text mentions and guessed rates cannot satisfy the approved evidence contract.

The available Atlassian connector advertises an HTML comment input with native mention spans and can list recorded comments for verification. The project must check capability and account access at runtime. Use a verified Jira rich-text adapter if the project uses a different connector.

## Review and integration

**Decision**. Default semi gates to clarified specification and technical plan, with final engineering review in every mode. Require local test evidence and an authorized connector environment for live test cases. **Rationale**. The approved design calls for these gates and final control, and production Jira can only serve as an integration instance when authorized. **Alternatives considered**. Production side effects cannot serve as simulated regression fixtures.
