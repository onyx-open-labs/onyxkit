<!--
Sync Impact Report
Version change: unversioned scaffold → 0.5.0 (initial OnyxKit adoption)
Modified principles: none. Replaced five example slots with the seven principles below.
Added principles:
- I. Proportionate Architecture and Explicit Boundaries
- II. Clear Code and Focused Changes
- III. Behaviour-Focused Testing
- IV. Safe Failure and Data Integrity
- V. Structured, Correlated and Safe Observability
- VI. Secure Configuration and Inputs
- VII. Accurate Documentation and Responsible AI Assistance
Added sections: Applicable Engineering Standards, Development Workflow and Quality Gates.
Removed sections: none. Omitted the scaffold's Ratified field because adoption occurs on merge.
Follow-up: Provision docs/standards/onyxkit/README.md and .agents/skills/onyxkit-standards/SKILL.md.
Both paths are specified by the supplied base and are absent from this checkout.
-->

# Onyx Engineering Base Constitution

OnyxKit adopts this reusable governance base for Onyx projects of any language, framework or
application type. It applies to code, tests, configuration, documentation and supporting
automation. The constitution and supporting standards take effect when merged to `main`.
Changes on other branches remain proposals.

MUST and MUST NOT identify mandatory rules. SHOULD identifies a recommended default whose
departure requires a reason. Rules apply only to relevant capabilities.

## Core Principles

### I. Proportionate Architecture and Explicit Boundaries

Projects MUST use the simplest architecture that meets requirements. Layers, abstractions and
dependencies MUST have a clear purpose. Projects MUST separate core rules from infrastructure
and presentation where those concerns exist.

Dependencies MUST follow the documented architecture. Circular module dependencies and
production dependencies on test-only components are prohibited. Projects choose their layer
names, project files and build systems.

### II. Clear Code and Focused Changes

Code MUST communicate intent through domain names, cohesive responsibilities and explicit
dependencies. Changes MUST remain within agreed scope and preserve public behaviour unless its
modification is intended. Refactoring MUST preserve observable behaviour. Changes to public
contracts and persistent data MUST address compatibility, migration impact and recovery.

### III. Behaviour-Focused Testing

Behaviour changes MUST include appropriate automated tests or a recorded justification and
alternative evidence where automation is impractical. Tests MUST verify observable behaviour
and remain deterministic, independent and repeatable. Critical workflows MUST cover success
and failure. Teams SHOULD use test-driven development wherever practical. Coverage percentages
MUST NOT replace assessment of test quality.

### IV. Safe Failure and Data Integrity

Operations MUST handle failures deliberately and provide enough diagnostic information to
investigate them while protecting sensitive implementation details. Code MUST NOT silently
swallow exceptions. Operations MUST preserve consistent state and make partial failure visible.
External calls MUST have explicit timeouts. Retries MUST be bounded, limited to transient
failures and safe from unintended duplicate effects.

### V. Structured, Correlated and Safe Observability

Applications MUST produce meaningful structured diagnostics and preserve available correlation
across boundaries. Logs MUST exclude secrets and sensitive data. Production systems MUST
define appropriate collection, retention and logging levels. Audit logging MUST meet
applicable security, business and compliance requirements.

### VI. Secure Configuration and Inputs

Secrets MUST stay outside source control and diagnostic output. Environment-specific values
MUST come from configuration. Systems MUST validate external inputs, enforce domain invariants,
use secure defaults and apply least privilege. Reviews of security-sensitive changes MUST
explicitly consider their security impact.

### VII. Accurate Documentation and Responsible AI Assistance

Documentation MUST reflect actual behaviour and remain current when usage, architecture,
deployment or support changes. Contributors and AI assistants MUST inspect relevant context,
follow applicable instructions and standards, and report assumptions, risks and verification
limits. AI assistance MUST NOT expand authorised scope or weaken execution controls.

## Applicable Engineering Standards

The standards index belongs at `docs/standards/onyxkit/README.md` and records detailed conventions,
local guidance and baseline decisions. Teams MUST apply relevant adopted standards independently
of skill invocation. Teams MUST use the Onyx standards skill at
`.agents/skills/onyxkit-standards/SKILL.md` to select, apply and verify those standards.

Project documentation MUST identify applicable standard versions and project-specific
architecture, toolchain and operational constraints. Language-specific conventions apply only
to the selected stack. Projects may use the .NET examples for illustration. Teams MUST maintain
shared standards independently of project decisions and update them deliberately. Project
requirements determine any SDK versions, coverage thresholds, performance budgets or retention
periods.

## Development Workflow and Quality Gates

Specifications, plans and tasks MUST comply with the adopted constitution. Planning MUST
identify applicable architecture, testing, reliability, observability, security and
documentation obligations and record justified exceptions. Projects MUST identify applicable
nonfunctional requirements and define measurable acceptance criteria with verification
proportionate to risk and impact.

Changes MUST provide verification evidence appropriate to their impact. Required build, test
and quality checks MUST pass before delivery unless an authorised, documented exception applies.
Contributors MUST report blocked, omitted and unexecuted checks accurately. Reviews MUST
assess behaviour, compatibility, applicable standards and documentation changes.

## Governance

Projects MUST document applicable organisational and regulatory requirements in accessible
local documentation or reference publicly available content that describes them. This
constitution and local standards MUST comply with those requirements. Project instructions may
add specificity but MUST NOT silently weaken a requirement. Skills provide procedures. Policy
authority follows this governance process. The responsible technical lead MUST resolve conflicts.
A departure from organisational requirements also requires approval from the policy's
authorised owner.

Amendments MUST record the reason, affected rules, compatibility impact and transition work.
They MUST update the version, amendment date and affected guidance. Adoption occurs through
repository review and merge to `main`. The merge establishes the effective date. Use semantic
versioning. Increment the major version for incompatible principle changes or removals, the
minor version for new or materially expanded guidance, and the patch version for non-semantic
clarifications. Teams MUST review compliance during planning, pull request review and
readiness review.

Exceptions MUST identify the rule, reason, risk, compensating controls, owner, approver and
review date. Include a remediation condition where applicable. The technical lead MUST approve
project exceptions. The system owner may also approve logging exceptions. Exceptions MUST NOT
silently amend the shared base or waive organisational requirements without the relevant
authority.

Projects using this base MUST record ownership, applicable standard versions, architecture,
toolchain and project-specific decisions in repository documentation.

**Version**: 0.5.0 | **Last Amended**: 2026-12-26
