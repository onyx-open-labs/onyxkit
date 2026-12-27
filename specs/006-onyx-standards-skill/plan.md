# Implementation Plan for Onyx Standards Skill

## Summary

Add a discoverable skill that guides contributors through selecting and applying local engineering standards. Supply the missing authority index and topic pages from the Onyx Base Constitution. Validate discovery, links and representative planning, implementation and review scenarios.

## Project Structure

```text
.agents/skills/onyx-standards/
└── SKILL.md                           # new: discovery metadata and contributor procedure
docs/standards/
├── README.md                          # new: standards authority and topic index
├── repository-architecture.md # new: topic guidance
├── coding.md # new: topic guidance
├── testing.md # new: topic guidance
├── error-handling.md # new: topic guidance
├── logging.md # new: topic guidance
├── configuration-security.md # new: topic guidance
├── documentation-ai.md # new: topic guidance
├── delivery-review.md # new: topic guidance
├── dependency-supply-chain.md # new: topic guidance
├── contracts-compatibility.md # new: topic guidance
├── data-migrations.md # new: topic guidance
└── release-operations.md # new: topic guidance
```

The skill owns the procedure and the standards directory owns guidance. The constitution remains the source for mandatory baseline rules.

## Constitution Check

| Principle | Assessment |
| --- | --- |
| I. Architecture and boundaries | PASS. Separate skill procedure from the policy reference. |
| II. Focused changes | PASS. Add the requested guides and skill without changing runtime behaviour or dependencies. |
| III. Behaviour-focused testing | PASS. Check the public Markdown interface and walk through acceptance scenarios. |
| IV. Safe failure | PASS. Document missing-resource and unresolved-conflict handling. |
| V. Observability | PASS. Specify evidence reporting for the contributor workflow. |
| VI. Secure configuration | PASS. Introduce no execution or trust boundary and preserve existing security rules. |
| VII. Documentation and AI assistance | PASS. Cite local authority and document scope, exceptions and verification limits. |

The planned skill and reference contract preserve the same gates after design.
