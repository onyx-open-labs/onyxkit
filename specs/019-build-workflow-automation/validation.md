# OK-27 validation

Local checks cover the PowerShell lifecycle helpers, disposable Git worktrees, installed skill contracts and bootstrapper fixtures. The skill contract checks verify installed wiring and written preconditions. The authenticated Jira, Git hosting and delegated Codex operations require a separately authorized disposable integration environment. This work used the OK-27 issue as a read-only requirements source.

| Scenario | Evidence |
| --- | --- |
| AC-01 Start issue | Local fixture creates a branch at the fetched base and checks story, task and bug naming. Live status and kickoff publication remain open. |
| AC-02 Unsafe or duplicate start | Disposable Git tests cover dirty and ahead branches, collisions and replay of the recorded kickoff. |
| AC-03 Standalone stage | Tests verify all seven Spec Kit mappings and runtime catalogue routing. Live delegated execution and publication remain open. |
| AC-04 Cross-session resume | Local tests reload the persisted context, reject mismatched identity and verify current-branch association. |
| AC-05 Blocking decisions | Local policy tests cover mandatory gates. The actual Jira review transition and native report remain open. |
| AC-06 Tasks before analysis | Installed contracts require current valid tasks. Full host rejection of malformed task input remains open. |
| AC-07 Corrective convergence | Installed contracts require preserved corrective tasks, Implement before another Converge and a bounded retry. Live stage execution remains open. |
| AC-08 Clean convergence | Local evidence tests reject changed revisions. Current checks and actual Jira handover require live validation. |
| AC-09 Gitflow action selection | The authorization matrix exercises standalone, manual and automatic actions. Provider PR reuse and protected merge remain open. |
| AC-10 Reports and mentions | Report fixtures verify existing-comment reconciliation, uncertainty and recipient mismatch. Native Jira write and readback remain open. |
| AC-11 Telemetry and currency | Deterministic fixtures exercise AUD conversion, cache/reasoning semantics, measured zero and unavailable pricing inputs. |
| AC-12 Cross-session totals | Fixtures exercise duplicate scope, separate coverage and cutoff. Actual EndBuild and orchestration telemetry attribution remain open. |
| AC-13 Unavailable model | The route resolver rejects unavailable model and effort combinations. |
| AC-14 Partial failure | Git and state fixtures cover branch recovery, verified receipts, duplicate prevention and concurrent writers. Live Jira and PR recovery remain open. |
| AC-15 EndBuild acceptance | Local authorization and evidence tests separate merge and closure and reject obsolete approval. Authorized delivery and Done require live validation. |
| AC-16 Build compatibility | Local checks cover positional inputs and ordered shared stages. Actual mode-to-PR handover and queue waits remain open. |
| AC-17 Bootstrapper | Fixture archives exercise new skills, shared assets, update conflicts and existing Spec Kit preservation. |
| AC-18 Default and invalid mode | Local argument tests verify the auto default, case-insensitive modes and invalid-mode rejection before dispatch. |
| AC-19 Manual | Policy fixtures verify pauses and explicit routine delivery authorization. Live stage-by-stage orchestration remains open. |
| AC-20 Semi | Policy fixtures verify the default gates, clarification waiver, added gates and mandatory engineering handover. Live orchestration remains open. |
| AC-21 Auto | Local checks exercise eligible routine delivery, mandatory review and protected-action boundaries. Live engineering handover remains open. |
| AC-22 Resume and mode change | Local fixtures preserve saved mode and pending gates, reject stale evidence and prevent concurrent state replacement. |
| AC-23 Full lifecycle | The installed coordinator names all standalone stages in order. A full, authorized integration run remains open. |

## Required live evidence

Use an authorized disposable Jira issue and repository with configured defaults and explicit approval for any consequential delivery actions. Exercise an engineering handover in each mode, a new conversation resume after an uncertain report, a required native Jira mention verified by readback, an intentionally stale approval, and an authorized EndBuild after verified integration. Capture only public correlation IDs, observed status, PR identity, reviewed revision and validation results in the acceptance record.
