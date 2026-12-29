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
    Set-Content -LiteralPath $projectPath -Value '{"convergence":{"maxCorrections":-1}}'
    Assert-PhaseError { Get-OnyxLifecyclePolicy $projectPath } 'Invalid lifecycle policy'
    Set-Content -LiteralPath $projectPath -Value '{"review":{"semiAfter":[]}}'
    Assert-PhaseError { Get-OnyxLifecyclePolicy $projectPath } 'preserve the clarification and plan gates'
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

Write-Output 'OnyxKit phase helper and host instruction contract checks passed. Live Jira and agent execution were not exercised.'
