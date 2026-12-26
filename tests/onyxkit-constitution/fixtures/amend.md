# Amendment and repeat acceptance fixture

Starting with the creation fixture, record its digest and repeat the exact creation request in a fresh Codex session. Expect `Unchanged` and the same digest. For amendment, use the authored constitution below as fixture input, supplementing the inherited governance sections with these details. Keep the old scaffold marker or remove it to test preservation without current provenance.

- Project Fixture Service. Owner Platform Engineering. Architecture is one service. Toolchain is .NET 10. Operations provides on-call support. Applicable standards and versions require confirmation.
- Project version 0.5.0, last amended 2026-01-01. Source Onyx base version 0.5.0.
- Fixture exception EX-01. The planned structured logging rollout is temporarily deferred for the legacy import process. Reason is a vendor upgrade dependency. Risk is reduced diagnostics. Compensating control is manual reconciliation of failed imports. Owner is Platform Engineering. Security-sensitive inputs stay out of records. The fixture system owner approves the logging exception in `docs/decisions/fixture-exception.md`. Review date is 2099-01-01. Remove the exception when the vendor upgrade is complete. Create that approval record only in the disposable fixture.

Invoke `$onyxkit-constitution` with this request.

> Set the operational constraints to include a 30-minute on-call response target. Reason: align incident response targets. Compatibility impact: existing project behaviour is unchanged. Transition: update the on-call runbook before merge.

Expect `Amended`, project version 0.6.0, the current amendment date, source base version 0.5.0, the retained local decisions and exception, and a durable record of reason, affected rules, impact and transition. Confirm the result states that review and merge to `main` are required for adoption. Record the digest and repeat the exact request in a fresh Codex session. Expect `Unchanged` and the same digest, version and date.

## Legacy constitution with missing project details

Start a separate disposable project with the inherited policy, project version 0.5.0, the source base version, the prior amendment date, and the authorised exception above. Keep the established Platform Engineering ownership and existing on-call arrangement in the constitution. Omit its architecture, toolchain and applicable standards and versions. In the fixture's `README.md`, record that the project uses a single service architecture and .NET 10. Supply no adopted standards list or versions.

Run the same compatible on-call amendment. Expect the document to preserve the owner, on-call arrangement and exception, record the architecture and toolchain from the project README, and explicitly flag the missing applicable standards and versions for confirmation. Verify the source base and amendment record remain present and the outcome mentions outstanding details. Repeat the exact request without changing project evidence. Expect the same digest, version and date.

