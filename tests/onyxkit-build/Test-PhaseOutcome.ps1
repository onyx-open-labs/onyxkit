#Requires -Version 7.3

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1') -Force
$context = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' `
    'forge.example.invalid/example/project' 'task/OK-28-outcome' ('a' * 40)
$attempt = New-OnyxPhaseAttempt $context 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
function Assert-Outcome([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }

$base = @{ contractVersion = 1; lifecycleId = $context.lifecycleId; attemptId = $attempt.id
    correlationMarker = $attempt.marker; phase = $attempt.phase; summary = 'safe summary'
    requestedRoute = @{ model = $attempt.requestedModel; effort = $attempt.requestedEffort }
    actualRoute = @{ model = $attempt.requestedModel; effort = $attempt.requestedEffort }
    artefacts = @(); usageReference = $null
    evidence = @(@{ check = 'compile'; result = 'PASSED'; fingerprints = @{ plan = 'b' * 40 } })
    hooks = @(@{ name = 'first'; order = 1; result = 'PASSED' }, @{ name = 'second'; order = 2; result = 'PASSED' }) }

foreach ($result in @('FAILED','BLOCKED','NEEDS_REVIEW')) {
    $candidate = $base.Clone(); $candidate.result = $result
    Assert-Outcome (Test-OnyxPhaseOutcome $candidate $context $attempt) "$result should remain a supported terminal classification."
}
$pass = $base.Clone(); $pass.result = 'PASSED'
Assert-Outcome (Test-OnyxPhaseOutcome $pass $context $attempt -RequiredHooks @('first','second') `
    -RequiredCriteria @('compile') -CurrentFingerprints @{ plan = 'b' * 40 }) 'Complete current pass was rejected.'
Assert-Outcome (!(Test-OnyxPhaseOutcome $pass $context $attempt -RequiredHooks @('second','first'))) `
    'Misordered mandatory hooks must be rejected.'
Assert-Outcome (!(Test-OnyxPhaseOutcome $pass $context $attempt -RequiredHooks @('first','missing'))) `
    'A missing mandatory hook must be rejected.'
$failedHook = $pass.Clone(); $failedHook.hooks = @(@{ name = 'first'; order = 1; result = 'FAILED' })
Assert-Outcome (!(Test-OnyxPhaseOutcome $failedHook $context $attempt -RequiredHooks @('first'))) `
    'A failed mandatory hook cannot be accepted as a pass.'
Assert-Outcome (!(Test-OnyxPhaseOutcome $pass $context $attempt -RequiredCriteria @('tests'))) `
    'Missing pass criterion evidence must be rejected.'
Assert-Outcome (!(Test-OnyxPhaseOutcome $pass $context $attempt -CurrentFingerprints @{ plan = 'c' * 40 })) `
    'Stale input fingerprints must be rejected.'
$mismatchedRoute = $pass.Clone(); $mismatchedRoute.actualRoute = @{ model = 'unexpected'; effort = 'medium' }
Assert-Outcome (!(Test-OnyxPhaseOutcome $mismatchedRoute $context $attempt)) 'An unapproved actual route must be rejected.'
$failedCriterion = $base.Clone(); $failedCriterion.result = 'PASSED'
$failedCriterion.evidence = @(@{ check = 'compile'; result = 'FAILED'; fingerprints = @{ plan = 'b' * 40 } })
Assert-Outcome (!(Test-OnyxPhaseOutcome $failedCriterion $context $attempt)) `
    'A failed criterion cannot be represented as a pass.'
$skip = $base.Clone(); $skip.result = 'SKIPPED'
Assert-Outcome (!(Test-OnyxPhaseOutcome $skip $context $attempt)) 'Skip must require policy permission.'
Assert-Outcome (Test-OnyxPhaseOutcome $skip $context $attempt -AllowSkipped) 'Authorized skip was rejected.'
$skip.attemptId = [guid]::NewGuid().ToString('N')
Assert-Outcome (!(Test-OnyxPhaseOutcome $skip $context $attempt -AllowSkipped)) 'Mismatched attempt identity passed.'

$finalContext = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29-outcome' ('c' * 40)
$finalAttempt = New-OnyxPhaseAttempt $finalContext 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
$finalOutcome = $base.Clone()
$finalOutcome.result = 'PASSED'
$finalOutcome.lifecycleId = $finalContext.lifecycleId
$finalOutcome.attemptId = $finalAttempt.id
$finalOutcome.correlationMarker = $finalAttempt.marker
$finalOutcome.phase = $finalAttempt.phase
$closed = Complete-OnyxPhaseAttempt $finalContext $finalAttempt $finalOutcome `
    'Run Converge after verification' -RequiredHooks @('first','second') `
    -RequiredCriteria @('compile') -CurrentFingerprints @{ plan = 'b' * 40 }
Assert-Outcome ($closed.closedAt -and $closed.result -ceq 'PASSED' -and
    $closed.nextAction -ceq 'Run Converge after verification') `
    'Parent finalization must persist the validated outcome and parent-owned next action.'
$alternateContext = New-OnyxLifecycle 'OK-30' 'https://jira.example.invalid/browse/OK-30' `
    'forge.example.invalid/example/project' 'task/OK-30-route' ('d' * 40)
$alternateAttempt = New-OnyxPhaseAttempt $alternateContext 'Plan' @{ model = 'requested'; effort = 'high' }
$alternateAttempt.actualModel = 'approved-fallback'; $alternateAttempt.actualEffort = 'high'
$alternateAttempt.approvedRoute = @{ model = 'approved-fallback'; effort = 'high'; reference = 'route-approval' }
$alternate = $base.Clone(); $alternate.lifecycleId = $alternateContext.lifecycleId
$alternate.result = 'PASSED'
$alternate.attemptId = $alternateAttempt.id; $alternate.correlationMarker = $alternateAttempt.marker
$alternate.phase = $alternateAttempt.phase; $alternate.requestedRoute = @{ model = 'requested'; effort = 'high' }
$alternate.actualRoute = @{ model = 'approved-fallback'; effort = 'high' }
Assert-Outcome (Test-OnyxPhaseOutcome $alternate $alternateContext $alternateAttempt -ApprovedAlternateRoute) `
    'Observed supported fallback should validate only when recorded on the attempt.'
$alternateAttempt.approvedRoute = $null
Assert-Outcome (!(Test-OnyxPhaseOutcome $alternate $alternateContext $alternateAttempt -ApprovedAlternateRoute)) `
    'An unrecorded alternate route must be rejected.'

Write-Output 'OnyxKit phase outcome contract checks passed.'
