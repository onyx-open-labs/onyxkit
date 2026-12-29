---
name: onyxkit-standards
description: Apply local Onyx engineering standards when planning, implementing or reviewing changes in an Onyx repository of any project type, including tooling and documentation.
---

# Onyx Standards

Select the relevant local standards, apply them within the requested scope and report verification evidence.

## Establish context

1. Read applicable repository instructions and the project constitution where present. Inspect affected files, project settings, tests and CI to identify the stack, architecture, supported tools and approved commands. Apply stack examples, including .NET examples, only to projects using that stack.
2. Read the [standards index](../../../docs/standards/onyxkit/README.md) for authority and adoption. Confirm the adopted versions using the repository's `main` baseline or documented adoption records. Apply relevant adopted requirements, identify recommendations as defaults, and treat changes pending merge to `main` as proposals.
3. Load only the topics relevant to the change. These paths assume the skill is installed at `.agents/skills/onyxkit-standards/` in a repository with `docs/standards/onyxkit/`. Report any missing index or topic by path and report when a constitution or adopted baseline is unavailable. Continue using the applicable local guidance you can verify.

| Changes | Standard |
| --- | --- |
| Structure, references, CI or Spec Kit assets | [Repository and architecture](../../../docs/standards/onyxkit/repository-architecture.md) |
| Code, naming, async behaviour or refactoring | [Coding](../../../docs/standards/onyxkit/coding.md) |
| Behaviour, defects or verification plans | [Testing](../../../docs/standards/onyxkit/testing.md) |
| API or CLI errors, external failures, timeouts, retries or job recovery | [Error handling](../../../docs/standards/onyxkit/error-handling.md) |
| Diagnostics, correlation or audit | [Logging](../../../docs/standards/onyxkit/logging.md) |
| Trust boundaries, authentication, authorisation, configuration or inputs | [Security and configuration](../../../docs/standards/onyxkit/configuration-security.md) |
| README, comments or agent instructions | [Documentation and AI guidance](../../../docs/standards/onyxkit/documentation-ai.md) |
| Validation or pull requests | [Delivery and review](../../../docs/standards/onyxkit/delivery-review.md) |
| Dependencies, registries, build tools or advisories | [Dependency and supply chain security](../../../docs/standards/onyxkit/dependency-supply-chain.md) |
| Public APIs, CLI behaviour, events or file formats | [Contracts and compatibility](../../../docs/standards/onyxkit/contracts-compatibility.md) |
| Persistent state, retention, schemas or migrations | [Data lifecycle and migrations](../../../docs/standards/onyxkit/data-migrations.md) |
| Packaging, rollout, recovery, operations or nonfunctional criteria | [Release and operational readiness](../../../docs/standards/onyxkit/release-operations.md) |

## Plan

Identify affected boundaries, expected behaviour, applicable requirements and checks proportionate to impact. Consider contracts, persistent state, dependencies, trust boundaries and release behaviour. Check applicable performance, reliability, accessibility and resource requirements against project targets. Record relevant exclusions, surface policy conflicts and route exceptions to the authority named by project governance. Stay within the requested scope and follow the project's approval process for exceptions.

## Implement and review

- For implementation, use supported local patterns and make focused changes. For behavioural defects, prefer a failing reproduction test, the fix and relevant regression checks. Explain when upfront testing or automation is impractical and record alternative evidence.
- Apply the [error-handling standard](../../../docs/standards/onyxkit/error-handling.md) when implementing or reviewing external failures, timeouts, retries and jobs. Check cancellation, duplicate effects and recovery where applicable.
- For review, inspect the actual diff and affected context. Give each finding a file reference, applicable rule, consequence and proportionate remedy. Label recommendations and proposed changes so the reader can identify any adopted rule behind a finding. Check compatibility, migration, dependency risk, access control and recovery where affected. Keep review-only requests read-only.

## Verify and report

Discover approved commands from local instructions, scripts and CI. Run the applicable checks, including approved restore, build and test commands when relevant. For documentation-only changes, check the affected docs, links and examples. Report absent project targets or unavailable commands as verification limits.

Report the outcome, the checks run and their actual results, blocked or omitted checks with reasons, compatibility implications and unresolved assumptions or exceptions. Keep migrations, upgrades, deployments and external writes within the scope the user authorised.
