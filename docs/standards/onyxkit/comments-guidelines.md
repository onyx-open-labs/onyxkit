# Comments Guidelines

Use this standard when writing or reviewing comments in Onyx production code, tests, scripts, configuration and examples. Contributors and AI assistants should follow the project's language, tooling and adopted repository standards. See [Documentation and AI guidance](./documentation-ai.md).

## Explain the reason close to the code

Use names, types and control flow that make behaviour clear. Add a comment when a maintainer needs context that the code cannot express clearly, such as a domain invariant, external contract, ordering dependency, performance trade-off, or safety or compliance requirement.

Place concise comments next to the code they explain. Use a longer block when an algorithm, sequence or constraint needs more context. Link to a maintained specification, decision record, issue or vendor document when it explains the reason.

```csharp
// The downstream controller requires stock IDs padded to six characters.
var formattedStockId = stockId.PadLeft(6, '0');
```

Use clear, professional language and verify claims about behaviour and constraints. Preserve useful comments when changing the surrounding code. Update stale comments and remove obsolete comments, temporary debugging notes and commented-out code that is no longer needed.

## Document API contracts in the ecosystem's format

Follow the project's documentation requirements for public and internal APIs. Use documentation comments to capture input constraints, return values, errors and side effects callers need to know when these details are unclear from the signature. For example, `GetUserById` can document whether it excludes disabled users and what it returns when there is no match. In .NET, use XML documentation comments for applicable public or shared APIs.

## Make temporary work traceable

For a workaround, explain the observed constraint, link to the relevant issue or decision where available, and state what to verify before removing it. A TODO should identify the follow-up, explain why it is deferred and reference a work item or another traceable follow-up where practical. Use the project work tracker for work that needs ownership or scheduling.

## Tests, scripts, configuration and examples

Follow the repository's test structure. Use test comments to explain unusual setup, why an edge case matters or which regression the test protects against. In scripts and configuration, explain environment assumptions, unusual values and deployment or operational constraints. Apply the same guidance to examples where readers need to understand an assumption or constraint.

Keep credentials, tokens, connection strings, personal information and other sensitive values out of all comments and examples.

## Spec Kit and review

In Spec Kit projects, record feature requirements and public contracts in the relevant specification or contract. Record design rationale in the plan or a decision record. A nearby code comment can link to these sources and explain how a constraint affects the implementation.

Review changed comments alongside the code and tests. Verify that each comment agrees with the actual behaviour and any referenced contract.
