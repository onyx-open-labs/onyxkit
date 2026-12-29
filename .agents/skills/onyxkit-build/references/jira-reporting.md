# Jira status and report contract

## Confirm a status

Read the issue from the authorized Jira site. Use the project mapping for active, review and closed status. If already at the exact destination, use the observed status. Otherwise list available transitions and use `Select-OnyxJiraTransition` with the current status, desired destination and closed mapping. Normalize transitions to the destination, not their action labels. Only EndBuild can authorize the closed target. Confirm persisted intent, then perform the unique available transition and re-read the issue. An unavailable transition, failed read, mismatch or unconfirmed write blocks work that requires the target. Report the last observed status and reconcile before retrying.

Use authorized connector or repository adapter timeouts. Limit read retries to the configured bound and transient failures. Reconcile writes by authoritative observation before authorizing any retry. If a connector cannot confirm when its previous request finished, keep the operation pending.

## Publish the terminal attempt

1. Resolve and verify the configured recipient account ID or an explicitly approved, verified assignee on the issue site. Specify, Clarify, Plan, Tasks, Analyse, Implement, Converge and Gitflow require native mentions, including when the attempt is blocked or failed. StartBuild and EndBuild use optional mention settings.
2. Store the exact redacted public report, stable attempt marker and intent before publication. Page issue comments on the verified issue. Normalize each observed comment to `marker`, `id`, `publisherId`, boolean `bodyMatches` against the saved report and `nativeMentionIds` from the returned rich-text structure. Call `Resolve-OnyxJiraReport` with the expected account, mention, recorded comment ID and uncertainty flag. Reuse only a verified matching comment. Pause on edited, deleted or duplicate reports and any unresolved write. Never create a second comment from a timeout alone.
3. If no prior request exists, create one comment via an authenticated rich-text path. For the Atlassian connector, use its documented HTML format and `<span data-type="mention" data-user-id="ACCOUNT_ID">@Name</span>` after resolving the account. For Jira REST v3 use an Atlassian Document Format mention with `attrs.id` set to the verified account ID. Escape dynamic text and attributes for the selected format. Verify the stored comment ID and native representation by reading from Jira. A plaintext name, unverified recipient or a response that only echoed the request is insufficient.
4. Save the comment ID, marker, verified mention account, approved status and exact observed outcome in the receipt. Resume by verification before advancing. Notification handling confirms the native representation. Delivery to a recipient depends on Jira settings.
5. If a required recipient, write or readback cannot be verified, retain the pending report and display the recoverable blocker. Preserve the actual Jira status, including already-confirmed Done. Keep credentials, transcripts, session IDs, private paths and unrelated content out of Jira.

## Shared phase report

Use the following public fields with no private runtime identifiers.

- Heading `OnyxKit | <Phase> | <Result>`
- Jira issue and observed status, repository and branch, public run and attempt marker
- Actual execution model, reasoning, duration, completed actions and artefact or delivery references
- Decisions, passing, failing and unexecuted checks, blockers, measurement limitations and next action
- Input tokens, cached input, output tokens, total tokens and `Estimated API-equivalent cost (AUD)`
- Token and pricing coverage, price and FX evidence and dates, cutoff and exclusions
- Verified native mention and actionable request when required

EndBuild includes verified delivered revision, PR and merge destination, approval and UAT evidence, current validation or documented authorized exceptions and remaining follow-up. Summarize attempt count, token subtotal, estimated AUD subtotal and result by phase and separately attributable orchestration. Include EndBuild through the declared cutoff. Mark incomplete coverage as attributable subtotal and exclude future publication activity from the cutoff.
