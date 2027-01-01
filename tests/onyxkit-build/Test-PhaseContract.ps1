#Requires -Version 7.3

$ErrorActionPreference = 'Stop'
$repositoryRoot = Join-Path $PSScriptRoot '../..'
$skillRoot = Join-Path $repositoryRoot '.agents/skills'
$buildRoot = Join-Path $skillRoot 'onyxkit-build'
Import-Module (Join-Path $buildRoot 'scripts/OnyxKitLifecycle.psm1') -Force

function Assert-PhaseRule {
    param([string]$Text, [string]$Pattern, [string]$Case)

    if ($Text -notmatch $Pattern) { throw "$Case. Expected instruction matching /$Pattern/." }
}

function Assert-PhaseError {
    param([scriptblock]$Operation, [string]$Pattern)

    try {
        & $Operation | Out-Null
    }
    catch {
        if ($_.Exception.Message -notmatch $Pattern) { throw }
        return
    }
    throw "Expected an error matching /$Pattern/."
}

function Read-PhaseReference {
    param([string]$Name)

    return Get-Content -Raw -LiteralPath (Join-Path $buildRoot "references/$Name.md")
}

function Get-PhaseSection {
    param([string]$Text, [string]$Name)

    $heading = [regex]::Escape($Name)
    $pattern = "(?ms)^## $heading\s*\r?\n(.*?)(?=^## |\z)"
    $section = [regex]::Match($Text, $pattern).Groups[1].Value
    if (!$section) { throw "Missing $Name stage instructions." }
    return $section -replace '\s+', ' '
}

$execution = (Read-PhaseReference 'phase-execution') -replace '\s+', ' '
$jira = (Read-PhaseReference 'jira-reporting') -replace '\s+', ' '
$policy = Get-OnyxLifecyclePolicy
$catalogue = @(
    @{ id = $policy.models.Economy; efforts = @('low') }
    @{ id = $policy.models.Capability; efforts = @('medium', 'high') }
)

# FR-002, FR-023. The host-specific preflight and the deterministic model route.
Assert-PhaseRule $execution 'specific tools, permissions.*prerequisite artefacts.*required recipient' 'Verify stage prerequisites before execution'
Assert-PhaseRule $execution 'Resolve-OnyxPhaseRoute.*runtime catalogue.*approval' 'Obtain an approved route before execution'
Assert-PhaseError { Resolve-OnyxPhaseRoute $policy 'Plan' @() } 'unavailable.*approval'
Assert-PhaseError {
    Resolve-OnyxPhaseRoute $policy 'Plan' @(@{ id = $policy.models.Capability; efforts = @('medium') })
} 'reasoning unavailable'
$route = Resolve-OnyxPhaseRoute $policy 'Plan' $catalogue
if ($route.model -cne $policy.models.Capability -or $route.effort -cne 'high') {
    throw 'Plan must keep the verified configured route.'
}
$approvedAlternative = @{ model = $policy.models.Economy; effort = 'low'; actor = 'reviewer'
    reference = 'route-approval-28'; at = [DateTimeOffset]::UtcNow.ToString('o') }
$fallbackCatalogue = @($catalogue | Where-Object { $_.id -ceq $policy.models.Economy })
$fallbackRoute = Resolve-OnyxPhaseRoute $policy 'Plan' $fallbackCatalogue -ApprovedAlternative $approvedAlternative
if ($fallbackRoute.model -cne $policy.models.Economy -or $fallbackRoute.requestedModel -cne $policy.models.Capability -or
    $fallbackRoute.approvedRoute.reference -cne 'route-approval-28') { throw 'Approved fallback lost requested route evidence.' }
$fallbackRecord = New-OnyxLifecycle 'OK-32' 'https://jira.example.invalid/browse/OK-32' `
    'forge.example.invalid/example/project' 'task/OK-32-fallback' ('f' * 40)
$fallbackAttempt = New-OnyxPhaseAttempt $fallbackRecord 'Plan' $fallbackRoute
if ($fallbackAttempt.requestedModel -cne $policy.models.Capability -or
    $fallbackAttempt.requestedEffort -cne 'high' -or $fallbackAttempt.approvedRoute.reference -cne 'route-approval-28') {
    throw 'The attempt must bind the authorized fallback to the configured requested route.'
}
Assert-PhaseError {
    Resolve-OnyxPhaseRoute $policy 'Plan' $fallbackCatalogue -ApprovedAlternative @{ model = 'unsupported'; effort = 'low'
        actor = 'reviewer'; reference = 'bad-route'; at = [DateTimeOffset]::UtcNow.ToString('o') }
} 'alternative route is unavailable'

# FR-003, FR-005. Close engineering work first, then confirm its existing report.
$record = New-OnyxLifecycle -IssueKey 'OK-42' -IssueUrl 'https://sample.atlassian.net/browse/OK-42' `
    -Repository 'https://example.org/onyx/workflow' -Branch 'feat/OK-42-phase-test' -BaseSha ('a' * 40)
$attempt = New-OnyxPhaseAttempt $record 'Plan' $route
Assert-PhaseError { New-OnyxPhaseAttempt $record 'Tasks' } 'Reconcile the unfinished'
$attempt.closedAt = '2026-12-29T08:00:00Z'
$attempt.result = 'PASSED'
Assert-PhaseError { New-OnyxPhaseAttempt $record 'Plan' $route } 'or its report'
if ($record.attempts.Count -ne 1 -or $record.attempts[0].id -ne $attempt.id) {
    throw 'Report reconciliation must retain the completed engineering attempt.'
}
$attempt.commentId = '123'
$attempt.report = @{ state = 'confirmed'; commentId = '123' }
$nextAttempt = New-OnyxPhaseAttempt $record 'Plan' $route
if ($nextAttempt.id -eq $attempt.id -or $nextAttempt.marker -eq $attempt.marker -or $nextAttempt.number -ne 2) {
    throw 'A new phase execution must have a fresh attempt and marker.'
}
Assert-PhaseRule $execution 'one mutating phase per worktree.*attempt is a fence' 'Serialize worktree mutations'
Assert-PhaseRule $execution 'Spawn one fresh agent.*wait for the agent to finish' 'Delegate a fresh attempt and wait'
Assert-PhaseRule $execution 'report is still pending, retry only the report' 'Resume publication independently'

# FR-004, FR-006. Refuse unavailable active state and preserve decision gates in auto.
Assert-PhaseError {
    Select-OnyxJiraTransition -Observed '' -Target $policy.status.active -ClosedStatus $policy.status.closed
} 'could not be confirmed'
Assert-PhaseError {
    Select-OnyxJiraTransition -Observed 'To Do' -Target $policy.status.active -ClosedStatus $policy.status.closed `
        -Transitions @(@{ id = 'seen'; destination = 'In Review' })
} 'No unique transition'
$transition = Select-OnyxJiraTransition -Observed 'To Do' -Target $policy.status.active `
    -ClosedStatus $policy.status.closed -Transitions @(
        @{ id = 'active'; destination = 'In Progress'; name = 'Start' }
        @{ id = 'review'; destination = 'In Review'; name = 'In Progress' }
    )
if ($transition -cne 'active') { throw 'Only the exact destination determines a Jira transition.' }
Assert-PhaseRule $execution 'verified In Progress before invoking the tool' 'Confirm active status before invoking a skill'
Assert-PhaseRule $execution 'PASSED.*FAILED.*BLOCKED.*NEEDS_REVIEW.*SKIPPED.*tool exit or file presence alone' 'Verify the observed phase result'
Assert-PhaseRule $jira 'unconfirmed write blocks work that requires the target' 'Pause on uncertain Jira status'
if ((Get-OnyxReviewGate $policy 'auto' 'Clarify' -Mandatory) -cne 'required:Clarify') {
    throw 'A mandatory Clarify decision must interrupt auto progression.'
}

# FR-011 to FR-018. Validate each installed wrapper, route and stage contract.
$stageCommands = [ordered]@{
    Specify = 'specify'
    Clarify = 'clarify'
    Plan = 'plan'
    Tasks = 'tasks'
    Analyse = 'analyze'
    Implement = 'implement'
    Converge = 'converge'
}
foreach ($stage in $stageCommands.Keys) {
    $slug = $stage.ToLowerInvariant()
    $wrapper = Get-Content -Raw -LiteralPath (Join-Path $skillRoot "onyxkit-$slug/SKILL.md")
    $command = 'speckit-' + $stageCommands[$stage]
    Assert-PhaseRule $wrapper "(?m)^name: onyxkit-$slug\r?$" "$stage is independently registered"
    Assert-PhaseRule $wrapper 'references/phase-execution\.md' "$stage uses shared execution"
    Assert-PhaseRule $wrapper "references/stages\.md#$slug" "$stage references the correct operation"
    Assert-PhaseRule $wrapper ([regex]::Escape('$' + $command)) "$stage dispatches its registered Spec Kit skill"
    if (!(Test-Path -LiteralPath (Join-Path $skillRoot "$command/SKILL.md") -PathType Leaf)) {
        throw "The installed $command skill is unavailable."
    }
    Resolve-OnyxPhaseRoute $policy $stage $catalogue | Out-Null
}

$stages = Read-PhaseReference 'stages'
$specify = Get-PhaseSection $stages 'Specify'
Assert-PhaseRule $specify 'branch' 'Specify preserves the issue branch'
Assert-PhaseRule $specify 'spec path.*verify.*acceptance criteria' 'Specify verifies the generated specification'
$clarify = Get-PhaseSection $stages 'Clarify'
Assert-PhaseRule $clarify 'question|decision' 'Clarify records engineering decisions'
Assert-PhaseRule $clarify 'waiv' 'Clarify can only skip with an approved waiver'
Assert-PhaseRule $clarify 'block|pause|review' 'Unresolved clarification stops progression'
$plan = Get-PhaseSection $stages 'Plan'
Assert-PhaseRule $plan 'clarif|specification|spec\.md' 'Plan requires verified specification input'
Assert-PhaseRule $plan 'design|research|data-model|contracts' 'Plan verifies required design evidence'
$tasks = Get-PhaseSection $stages 'Tasks'
Assert-PhaseRule $tasks 'tasks\.md' 'Tasks verifies its expected artifact'
Assert-PhaseRule $tasks 'dependenc|order' 'Tasks verifies dependency order'
Assert-PhaseRule $tasks 'trace|requirements|coverage' 'Tasks verifies requirement traceability'
$analyse = Get-PhaseSection $stages 'Analyse'
Assert-PhaseRule $analyse 'read-only' 'Analyse preserves its read-only contract'
Assert-PhaseRule $analyse 'tasks\.md|task artefact|task list' 'Analyse requires current task artifacts'
Assert-PhaseRule $analyse 'block|critical|severity' 'Blocking analysis findings prevent progression'
$implement = Get-PhaseSection $stages 'Implement'
Assert-PhaseRule $implement 'approv|current' 'Implement requires authorized current inputs'
Assert-PhaseRule $implement 'failed|failing|failure' 'Implement reports validation failures'
Assert-PhaseRule $implement 'unexecuted|skipped|unrun|not run' 'Implement distinguishes checks that did not run'
$converge = Get-PhaseSection $stages 'Converge'
Assert-PhaseRule $converge 'appen' 'Converge preserves corrective tasks'
Assert-PhaseRule $converge 'Implement' 'Corrective work routes through Implement before another convergence'
Assert-PhaseRule $converge 'maxCorrections|limit|bound' 'Corrective cycles have a configured limit'
Assert-PhaseRule $converge 'current|fingerprint|revision' 'Convergence verifies the current inputs'
Assert-PhaseRule $converge 'check|validation' 'Convergence verifies required checks'
Assert-PhaseRule $converge 'In Review' 'Only clean convergence confirms In Review'
if ((Get-OnyxCorrectiveAction 'new-tasks' @{ tasks = 'old-tasks'; result = 'PASSED' } -CycleAuthorized) -cne 'Analyse' -or
    (Get-OnyxCorrectiveAction 'new-tasks' @{ tasks = 'new-tasks'; result = 'BLOCKED' } -CycleAuthorized) -cne 'Review' -or
    (Get-OnyxCorrectiveAction 'new-tasks' -CycleAuthorized -Automatic -CompletedCycles 2 -MaximumAutomaticCycles 2) -cne 'Review' -or
    (Get-OnyxCorrectiveAction 'new-tasks' @{ tasks = 'new-tasks'; result = 'PASSED' } -CycleAuthorized) -cne 'Implement') {
    throw 'Current passing analysis is required before corrective implementation.'
}
$review = @{ gate = 'convergence'; decision = 'approved'; actor = 'reviewer'
    reference = 'review-42'; at = '2026-12-29T08:01:00Z'; revision = 'current-inputs' }
if (!(Test-OnyxReviewEvidence $review 'convergence' 'current-inputs') -or
    (Test-OnyxReviewEvidence $review 'convergence' 'changed-inputs')) {
    throw 'Revision-bound evidence must verify current inputs and reject changed inputs.'
}

# FR-024. Project configuration can tighten the correction and review policy.
$projectPath = [IO.Path]::GetTempFileName()
try {
    Set-Content -LiteralPath $projectPath -Value '{"convergence":{"maxCorrections":0},"review":{"additionalAfter":["Tasks"]}}'
    $projectPolicy = Get-OnyxLifecyclePolicy $projectPath
    if ($projectPolicy.convergence.maxCorrections -ne 0 -or
        (Get-OnyxReviewGate $projectPolicy 'auto' 'Tasks') -cne 'required:Tasks' -or
        (Get-OnyxReviewGate $projectPolicy 'auto' 'Gitflow') -cne 'engineering-review') {
        throw 'Project overrides must preserve mandatory engineering review.'
    }
    Set-Content -LiteralPath $projectPath -Value '{"status":{"active":"Doing","review":"Review","closed":"Done"},"jira":{"mentionKickoff":true},"git":{"prefixes":{"Task":"work/"}}}'
    $customPolicy = Get-OnyxLifecyclePolicy $projectPath
    if ($customPolicy.status.active -cne 'Doing' -or !$customPolicy.jira.mentionKickoff -or
        $customPolicy.git.prefixes.Task -cne 'work/') { throw 'Valid status, notification and branch overrides were not retained.' }
    Set-Content -LiteralPath $projectPath -Value '{"convergence":{"maxCorrections":-1}}'
    Assert-PhaseError { Get-OnyxLifecyclePolicy $projectPath } 'Invalid lifecycle policy'
    Set-Content -LiteralPath $projectPath -Value '{"review":{"semiAfter":[]}}'
    Assert-PhaseError { Get-OnyxLifecyclePolicy $projectPath } 'preserve the clarification and plan gates'
    foreach ($invalidPolicy in @(
        '{"jira":{"site":"https://user:secret@jira.example.invalid/path"}}',
        '{"jira":{"mentionKickoff":"true"}}',
        '{"git":{"prefixes":{"Task":"../"}}}',
        '{"external":{"maxReadAttempts":0}}',
        '{"phases":{"Plan":{"profile":"Unconfigured","effort":"high"}}}'
    )) {
        Set-Content -LiteralPath $projectPath -Value $invalidPolicy
        Assert-PhaseError { Get-OnyxLifecyclePolicy $projectPath } 'Invalid lifecycle policy'
    }
}
finally {
    Remove-Item -LiteralPath $projectPath
}

# FR-025, FR-026. Drive comment reconciliation with normalized Jira fixtures.
Assert-PhaseRule $jira 'verified assignee.*require native mentions' 'Phase reports verify the mentioned Jira account'
Assert-PhaseRule $jira 'data-type="mention".*data-user-id=.*mention.*attrs\.id' 'Publish a native Jira mention using the selected format'
Assert-PhaseRule $jira 'stored comment ID and native representation by reading from Jira' 'Verify the stored mention on readback'
$marker = 'OnyxKit/build/attempt'
$observed = @{ marker = $marker; id = '42'; publisherId = 'publisher'; bodyMatches = $true
    nativeMentionIds = @('engineer') }
$newReport = Resolve-OnyxJiraReport -Marker $marker -PublisherId 'publisher'
if ($newReport.action -cne 'create') { throw 'The first authorized publication must create a report.' }
$recovered = Resolve-OnyxJiraReport -Marker $marker -PublisherId 'publisher' -MentionAccountId 'engineer' `
    -ObservedComments @($observed) -Uncertain
if ($recovered.action -cne 'reuse' -or $recovered.commentId -cne '42') {
    throw 'A verified matching report after a timeout must be reused.'
}
Assert-PhaseError { Resolve-OnyxJiraReport -Marker $marker -PublisherId 'publisher' -Uncertain } 'reconciliation'
Assert-PhaseError {
    Resolve-OnyxJiraReport -Marker $marker -PublisherId 'publisher' -MentionAccountId 'other' `
        -ObservedComments @($observed)
} 'could not be verified'

# Receipt intent is durable before create; a dropped response is resolved by marker without replay.
$reportContext = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29-report' ('a' * 40)
$reportAttempt = New-OnyxPhaseAttempt $reportContext 'Converge' @{ model = 'gpt-6-luna'; effort = 'medium' }
$reportReceipt = New-OnyxJiraReportReceipt $reportAttempt 'jira-issue-28' 'redacted report' 'html' 'publisher' `
    -MentionAccountId 'engineer' -ExpectedJiraStatus 'In Progress' -ExpectedOutcome 'PASSED'
if ($reportReceipt.state -cne 'pending' -or $reportReceipt.writeRequestedAt) { throw 'Report preparation must be pending before a write.' }
Set-OnyxJiraReportWriteRequested $reportAttempt | Out-Null
$createCalls = 0
$fakeCreate = { $script:createCalls++; throw 'Fake Jira accepted the comment and dropped its response.' }
try { & $fakeCreate } catch { if ($_.Exception.Message -notmatch 'dropped its response') { throw } }
Assert-PhaseError {
    Resolve-OnyxJiraReportReceipt $reportAttempt 'jira-issue-28' 'publisher' -MentionAccountId 'other'
} 'differs from the saved report intent'
Assert-PhaseError {
    Resolve-OnyxJiraReportReceipt $reportAttempt 'jira-issue-28' 'publisher'
} 'reconciliation'
$observedReceipt = @{ marker = $reportAttempt.marker; id = 'comment-28'; publisherId = 'publisher'
    bodyMatches = $true; nativeMentionIds = @('engineer') }
$reusedReceipt = Resolve-OnyxJiraReportReceipt $reportAttempt 'jira-issue-28' 'publisher' `
    -ObservedJiraStatus 'In Progress' -ObservedOutcome 'PASSED' -ObservedComments @($observedReceipt)
if ($reusedReceipt.action -cne 'reuse' -or $reportAttempt.report.state -cne 'confirmed' -or
    $reportAttempt.commentId -cne 'comment-28' -or $reportAttempt.report.observedJiraStatus -cne 'In Progress' -or
    $reportAttempt.report.observedOutcome -cne 'PASSED' -or $createCalls -ne 1) {
    throw 'A timed-out create must be confirmed by readback and never replayed.'
}
$null = Resolve-OnyxJiraReportReceipt $reportAttempt 'jira-issue-28' 'publisher' -ObservedJiraStatus 'In Progress' `
    -ObservedOutcome 'PASSED' -ObservedComments @($observedReceipt)
if ($createCalls -ne 1) { throw 'Repeated confirmed readback must not create a duplicate comment.' }
$reportAttempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
$reportAttempt.result = 'PASSED'
$legacyAttempt = New-OnyxPhaseAttempt $reportContext 'Gitflow' @{ model = 'gpt-6-luna'; effort = 'medium' }
$legacyAttempt.Remove('report')
$legacyAttempt.commentId = 'legacy-29'
$legacyReceipt = New-OnyxJiraReportReceipt $legacyAttempt 'jira-issue-29' 'older redacted report' 'adf' 'publisher'
if (!$legacyReceipt.writeOutcomeUnknown -or $legacyReceipt.state -cne 'pending') {
    throw 'A legacy commentId must remain pending until authoritative readback.'
}
$legacyObserved = @{ marker = $legacyAttempt.marker; id = 'legacy-29'; publisherId = 'publisher'
    bodyMatches = $true; nativeMentionIds = @() }
$null = Resolve-OnyxJiraReportReceipt $legacyAttempt 'jira-issue-29' 'publisher' -ObservedComments @($legacyObserved)
if ($legacyAttempt.report.state -cne 'confirmed') { throw 'A verified legacy receipt must remain compatible.' }
$legacyAttempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
$legacyAttempt.result = 'PASSED'
$retryAttempt = New-OnyxPhaseAttempt $reportContext 'Plan' @{ model = 'gpt-6-luna'; effort = 'medium' }
$null = New-OnyxJiraReportReceipt $retryAttempt 'jira-issue-30' 'redacted retry report' 'html' 'publisher'
Set-OnyxJiraReportWriteRequested $retryAttempt | Out-Null
Assert-PhaseError {
    Set-OnyxJiraReportVerifiedIncomplete $retryAttempt 'verified-no-match' 'stale-readback' `
        ([DateTimeOffset]$retryAttempt.report.writeRequestedAt).AddSeconds(-1).ToString('o')
} 'predates the saved Jira write intent'
Set-OnyxJiraReportVerifiedIncomplete $retryAttempt 'verified-no-match' 'jira-readback:30' `
    ([DateTimeOffset]::UtcNow.ToString('o')) | Out-Null
$safeRetry = Resolve-OnyxJiraReportReceipt $retryAttempt 'jira-issue-30' 'publisher'
if ($safeRetry.action -cne 'create' -or !$retryAttempt.report.verifiedIncompleteReference) {
    throw 'A create retry requires explicit authoritative evidence that the prior request had no effect.'
}
$historicalContext = New-OnyxLifecycle 'OK-31' 'https://jira.example.invalid/browse/OK-31' `
    'forge.example.invalid/example/project' 'task/OK-31-history' ('e' * 40)
$historicalAttempt = New-OnyxPhaseAttempt $historicalContext 'Plan' @{ model = 'gpt-6-luna'; effort = 'medium' }
$historicalAttempt.commentId = 'historical-comment'
$historicalAttempt.report = @{ state = 'confirmed'; issueId = 'issue-id-31'; marker = $historicalAttempt.marker
    body = 'older verified body'; contentFormat = 'html'; publisherId = 'publisher'; mentionAccountId = $null
    writeRequestedAt = '2026-12-30T01:00:00Z'; commentId = 'historical-comment'
    confirmedAt = '2026-12-30T01:01:00Z'; observedJiraStatus = $null; observedOutcome = $null }
$historicPrepared = New-OnyxJiraReportReceipt $historicalAttempt 'issue-id-31' 'older verified body' 'html' 'publisher'
if ($historicPrepared.state -cne 'confirmed' -or !$historicPrepared.preparedAt -or
    $historicPrepared.commentId -cne 'historical-comment') {
    throw 'A historical confirmed receipt without preparedAt must remain readable and intact.'
}

# OK-28 v1 snapshots are bounded and outcomes are correlated to one open attempt.
$context = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' `
    'forge.example.invalid/example/project' 'task/OK-28-context' ('a' * 40)
$context.usage = @(@{ privateTelemetryId = 'PRIVATE_TELEMETRY_SENTINEL'; credential = 'SECRET_SENTINEL' })
$context.artefacts = @{ spec = 'specs/020-shared-phase-execution/spec.md'; specSha = ('a' * 40)
    plan = '../private/transcript.txt'; planSha = ('b' * 40) }
$context.reviews = @(@{ id = 'review-28'; gate = 'plan'; decision = 'approved'; actor = 'reviewer'
    reference = 'approved plan'; at = [DateTimeOffset]::UtcNow.ToString('o'); attemptId = 'prior-attempt'
    inputFingerprints = @{ spec = 'a' * 40 } })
$attempt = New-OnyxPhaseAttempt $context 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
$attempt.privateTranscript = 'TRANSCRIPT_SENTINEL'
$handover = New-OnyxPhaseHandover $context $attempt @(@{ id = 'compile'; description = 'Run focused checks' }) `
    @(@{ id = 'clean-tree'; required = $true }) @('edit-feature-files')
if ($handover.contractVersion -ne 1 -or $handover.attemptId -cne $attempt.id -or $handover.artefacts.Count -ne 1 -or
    $handover.approvedDecisions.Count -ne 1 -or
    $handover.artefacts[0].path -cne 'specs/020-shared-phase-execution/spec.md' -or
    $handover.requestedRoute.model -cne 'gpt-6-luna' -or
    (ConvertTo-Json $handover -Depth 20) -match 'PRIVATE_TELEMETRY_SENTINEL|SECRET_SENTINEL|TRANSCRIPT_SENTINEL') {
    throw 'The handover must preserve attempt correlation and exclude private state.'
}
$outcome = @{ contractVersion = 1; lifecycleId = $context.lifecycleId; attemptId = $attempt.id
    correlationMarker = $attempt.marker; phase = 'Implement'; result = 'PASSED'; summary = 'Checks passed'
    requestedRoute = @{ model = 'gpt-6-luna'; effort = 'medium' }; actualRoute = @{ model = 'gpt-6-luna'; effort = 'medium' }
    evidence = @(@{ check = 'compile'; result = 'PASSED'; reference = 'local:test'; fingerprints = @{ plan = 'a' * 40 } })
    artefacts = @(); hooks = @(@{ name = 'required-hook'; order = 1; result = 'PASSED' }) }
if (!(Test-OnyxPhaseOutcome $outcome $context $attempt -RequiredHooks @('required-hook') -RequiredCriteria @('compile'))) {
    throw 'A correlated complete pass with the required hook must validate.'
}
$outcome.evidence = @()
if (Test-OnyxPhaseOutcome $outcome $context $attempt) { throw 'A successful exit without criterion evidence must be rejected.' }
$outcome.evidence = @(@{ check = 'compile'; observed = 'passed'; fingerprints = @{ plan = 'a' * 40 } })
$outcome.attemptId = [guid]::NewGuid().ToString('N')
if (Test-OnyxPhaseOutcome $outcome $context $attempt) { throw 'A stale attempt outcome must be rejected.' }
$outcome.attemptId = $attempt.id
$outcome.result = 'SKIPPED'
if (Test-OnyxPhaseOutcome $outcome $context $attempt) { throw 'SKIPPED requires explicit policy permission.' }
$attempt.summary = 'Safe result'
$attempt.result = 'PASSED'
$attempt.nextAction = 'Review result SECRET_SENTINEL'
$attempt.evidence = @(@{ check = 'compile'; result = 'passed'; reference = 'SECRET_SENTINEL'; secret = 'SECRET_SENTINEL' })
$attempt.artefacts = @(@{ role = 'source'; path = 'src/main.ps1'; fingerprint = ('b' * 40) })
$publicEvidence = Get-OnyxPublicPhaseEvidence $context $attempt
if ((ConvertTo-Json $publicEvidence -Depth 20) -match 'PRIVATE_TELEMETRY_SENTINEL|SECRET_SENTINEL|TRANSCRIPT_SENTINEL') {
    throw 'Public phase evidence must exclude unlisted private fields.'
}

# Public attempt and lifecycle usage projections preserve Build-safe fields only.
$privateUsage = @{
    scope = 'PRIVATE_SCOPE_SENTINEL'; phaseAttemptId = 'PRIVATE_ATTEMPT_SENTINEL'; phase = 'Implement'
    attempt = 1; status = 'PASSED'; actualModel = 'gpt-6-luna'; serviceTier = 'standard'
    startedAt = '2026-12-31T00:00:00Z'; finishedAt = '2026-12-31T00:00:01Z'
    cutoff = '2026-12-31T00:00:01Z'; source = 'session-log'
    sourceReference = 'C:\private\rollout.jsonl'; rawPayload = 'RAW_PAYLOAD_SENTINEL'
    inputTokens = 80; cachedInputTokens = 20; outputTokens = 20; reasoningTokens = 4
    totalTokens = 100; usageCoverage = 'Measured'; costCoverage = 'Unavailable'
    estimatedAud = $null; priceSource = $null; priceDate = $null; fxSource = $null; fxDate = $null
    exclusions = @('private path C:\private\secret', 'missing-price')
}
$publicUsage = Get-OnyxPublicUsageReport @{ issueKey = 'OK-28'; lifecycleId = 'abcdef0123456789abcdef0123456789' } $privateUsage
$usageJson = ConvertTo-Json $publicUsage -Depth 20
if ($usageJson -match 'PRIVATE_SCOPE_SENTINEL|PRIVATE_ATTEMPT_SENTINEL|C:\\private|RAW_PAYLOAD_SENTINEL') {
    throw 'Public usage report exposed private scope, path, or raw telemetry.'
}
if ($publicUsage.phase -cne 'Implement' -or $publicUsage.attempt -ne 1 -or $publicUsage.usageScope -cne 'Phase attempt' -or
    $publicUsage.totalTokens -ne 100 -or $publicUsage.estimatedCostLabel -cne 'Estimated API-equivalent cost (AUD)' -or
    $publicUsage.exclusions.Count -ne 1 -or $publicUsage.exclusions[0] -cne 'missing-price') {
    throw 'Public usage projection lost safe attempt fields or failed to filter exclusions.'
}

Write-Output 'OnyxKit phase helper and host instruction contract checks passed. Live Jira and agent execution were not exercised.'
