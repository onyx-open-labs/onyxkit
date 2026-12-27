# Documentation Validation: Comments Guidelines Standard

## Scope

Use these checks for the documentation-only change defined in [spec.md](./spec.md) and [plan.md](./plan.md). No application setup, database, or runtime environment is required.

## Validation steps

1. Confirm `docs/standards/comments-guidelines.md` exists and covers each of FR-002 through FR-008. In particular, verify XML documentation is scoped to .NET and sensitive values are prohibited in comments and examples.
2. Confirm `docs/standards/README.md` and `docs/standards/documentation-ai.md` each link to `comments-guidelines.md` using a repository-relative path that resolves from the containing file.
3. Check every new or changed local link in the three affected documents against the target repository path. External links are not local-link checks; report any external target that could not be independently opened.
4. Compare the completed standard with the OK-8 acceptance criteria and FR-001–FR-010. Confirm that edits preserve the Jira proposal's intent and introduce no unapproved policy or project-specific language assumption.
5. Run any repository-approved documentation/link check discovered in local instructions, scripts, or CI. Record its exact result. If no dedicated check exists or a required tool is unavailable, report that limitation and retain the direct link/content review as evidence.

## Expected outcome

The required standard exists, both required references resolve, all required content areas are present, and the implementation report distinguishes checks run from checks unavailable or inapplicable. Application builds and tests are not required for this static documentation change unless repository CI declares one a required documentation gate.

## Implementation validation

| OK-8 acceptance criterion | Requirements | Evidence |
| --- | --- | --- |
| Publish the standard and resolve its references | FR-001, FR-009, FR-010 | The standard exists at the required path. Both incoming links and its link back to Documentation and AI guidance resolve to the intended files. The content follows the local constitution and guidance. |
| Cover when and where to comment, API documentation, temporary work and stale comments | FR-002–FR-005 | Reviewed the guidance on comment purpose and placement, caller-facing contract details, TODO follow-up, workaround removal and comment maintenance against the Jira proposal. The C# example compiled and returned the expected values for `42` and `123456`. |
| Cover tests, scripts, configuration and sensitive information, with XML documentation scoped to .NET | FR-003, FR-006, FR-007 | Verified artifact-specific guidance, the prohibition on sensitive values in comments and examples, and the explicit .NET scope. |
| Place Spec Kit requirements and rationale in feature artifacts | FR-008 | Verified that the guidance directs requirements and public contracts to specifications or contracts, design rationale to plans or decision records, and nearby code comments to reference them where useful. |

The Atlassian connector opened Jira OK-8, OK-5 and OK-6 and confirmed the cited Confluence source page. OK-8's proposed text supplied the policy content. The local `main` ref lacks the standards index, so this review used the checkout's version 0.5.0 constitution and topic guidance and treats this standard as a proposal pending merge to `main`.

No dedicated repository-approved documentation check or CI documentation gate was found in the README, scripts, tests or workflow directory. Direct content and link validation passed. Application builds and tests were omitted because the change affects static guidance only.
