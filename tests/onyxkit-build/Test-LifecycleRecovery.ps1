#Requires -Version 7.3

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1') -Force
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-recovery-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $testRoot
function Assert-Recovery([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }
function Assert-RecoveryRejected([scriptblock]$Action, [string]$Pattern) {
    try { & $Action | Out-Null } catch { if ($_.Exception.Message -match $Pattern) { return }; throw }
    throw "Expected recovery refusal matching $Pattern."
}

try {
    $path = Join-Path $testRoot 'OK-28.json'
    $record = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' `
        'forge.example.invalid/example/project' 'task/OK-28-recovery' ('a' * 40)
    $attempt = New-OnyxPhaseAttempt $record 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
    $attempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
    $attempt.result = 'PASSED'
    $null = New-OnyxJiraReportReceipt $attempt 'issue-id-28' 'verified report marker' 'html' 'publisher' `
        -ExpectedJiraStatus 'In Progress' -ExpectedOutcome 'PASSED'
    Save-OnyxLifecycle $path $record
    $pending = Read-OnyxLifecycle $path 'OK-28' $record.repository $record.branch
    Assert-Recovery ($pending.attempts[0].report.state -ceq 'pending') 'Saved report intent must stay pending.'

    Set-OnyxJiraReportWriteRequested $pending.attempts[0] | Out-Null
    Save-OnyxLifecycle $path $pending
    $interrupted = Read-OnyxLifecycle $path 'OK-28' $record.repository $record.branch
    Assert-RecoveryRejected {
        Resolve-OnyxJiraReportReceipt $interrupted.attempts[0] 'issue-id-28' 'publisher'
    } 'reconciliation'
    $comment = @{ marker = $interrupted.attempts[0].marker; id = 'comment-28'; publisherId = 'publisher'
        bodyMatches = $true; nativeMentionIds = @() }
    $wrongMarker = $comment.Clone(); $wrongMarker.marker = 'different-marker'
    Assert-RecoveryRejected {
        Resolve-OnyxJiraReportReceipt $interrupted.attempts[0] 'issue-id-28' 'publisher' `
            -ObservedComments @($wrongMarker)
    } 'reconciliation'
    Assert-RecoveryRejected {
        Resolve-OnyxJiraReportReceipt $interrupted.attempts[0] 'wrong-issue-id' 'publisher' `
            -ObservedComments @($comment)
    } 'identity or state'
    Assert-RecoveryRejected {
        Resolve-OnyxJiraReportReceipt $interrupted.attempts[0] 'issue-id-28' 'publisher' `
            -ObservedComments @($comment,$comment)
    } 'Multiple Jira comments'
    $null = Resolve-OnyxJiraReportReceipt $interrupted.attempts[0] 'issue-id-28' 'publisher' `
        -ObservedJiraStatus 'In Progress' -ObservedOutcome 'PASSED' -ObservedComments @($comment)
    Save-OnyxLifecycle $path $interrupted
    $confirmed = Read-OnyxLifecycle $path 'OK-28' $record.repository $record.branch
    Assert-Recovery ($confirmed.attempts[0].report.commentId -ceq 'comment-28' -and
        $confirmed.attempts[0].report.state -ceq 'confirmed') 'Verified readback did not persist the report receipt.'

    # A second PowerShell process holds the real file lock while 100 writers attempt admission.
    $childScript = Join-Path $testRoot 'hold-lock.ps1'
    $readyPath = Join-Path $testRoot 'lock-ready.txt'
    @'
$lease = [IO.File]::Open($env:ONYXKIT_FIXTURE_LOCK, 'OpenOrCreate', 'ReadWrite', 'None')
[IO.File]::WriteAllText($env:ONYXKIT_FIXTURE_READY, 'ready')
while (!(Test-Path -LiteralPath $env:ONYXKIT_FIXTURE_RELEASE)) { Start-Sleep -Milliseconds 50 }
$lease.Dispose()
'@ | Set-Content -LiteralPath $childScript
    $releasePath = Join-Path $testRoot 'lock-release.txt'
    $startInfo = [Diagnostics.ProcessStartInfo]::new((Get-Command pwsh).Source)
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    foreach ($argument in @('-NoProfile','-File',$childScript)) { $startInfo.ArgumentList.Add($argument) }
    $startInfo.Environment['ONYXKIT_FIXTURE_LOCK'] = Join-Path $testRoot 'state.lock'
    $startInfo.Environment['ONYXKIT_FIXTURE_READY'] = $readyPath
    $startInfo.Environment['ONYXKIT_FIXTURE_RELEASE'] = $releasePath
    $child = [Diagnostics.Process]::Start($startInfo)
    try {
        $deadline = [DateTimeOffset]::UtcNow.AddSeconds(10)
        while (!(Test-Path -LiteralPath $readyPath) -and [DateTimeOffset]::UtcNow -lt $deadline) { Start-Sleep -Milliseconds 50 }
        Assert-Recovery (Test-Path -LiteralPath $readyPath) 'The competing process did not acquire its fixture lock.'
        for ($fixture = 0; $fixture -lt 100; $fixture++) {
            Assert-RecoveryRejected { Save-OnyxLifecycle $path $confirmed } 'being used by another process|denied|locked|access.*file'
        }
    }
    finally {
        [IO.File]::WriteAllText($releasePath, 'release')
        if (!$child.HasExited -and !$child.WaitForExit(5000)) { $child.Kill($true) }
        $child.Dispose()
    }
    Assert-Recovery ((Read-OnyxLifecycle $path 'OK-28' $record.repository $record.branch).revision -eq $confirmed.revision) `
        'Lock rejection changed the lifecycle revision.'

    $externalRecord = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
        'forge.example.invalid/example/project' 'task/OK-29-external' ('c' * 40)
    $external = New-OnyxExternalReceipt $externalRecord 'jira-status' 'issue-id-29' 'transition to In Progress'
    Assert-Recovery ((Resolve-OnyxExternalReceipt $external @()).action -ceq 'create') `
        'A new operation may be created only from saved intent.'
    Set-OnyxExternalWriteRequested $external | Out-Null
    Assert-RecoveryRejected { Resolve-OnyxExternalReceipt $external @() } 'outcome is unresolved'
    Set-OnyxExternalVerifiedIncomplete $external 'verified-no-match' 'jira-readback:29' `
        ([DateTimeOffset]::UtcNow.AddSeconds(1).ToString('o')) | Out-Null
    Assert-Recovery ((Resolve-OnyxExternalReceipt $external @()).action -ceq 'retry') `
        'A verified incomplete operation may be retried once.'
    Set-OnyxExternalWriteRequested $external | Out-Null
    $readback = @{ operationId = $external.operationId; marker = $external.marker; target = $external.target
        desiredOperation = $external.desiredOperation; outcome = 'transitioned'; reference = 'status-change-29' }
    $confirmedExternal = Resolve-OnyxExternalReceipt $external @($readback)
    Assert-Recovery ($confirmedExternal.action -ceq 'reuse' -and $external.state -ceq 'confirmed' -and
        $external.reference -ceq 'status-change-29') 'Confirmed external effect must be retained for reuse.'
    foreach ($type in @('jira-status','jira-comment','git-branch','git-commit','pull-request','merge','closure')) {
        $operation = New-OnyxExternalReceipt $externalRecord $type "target-$type" "perform-$type" `
            -OperationId ([guid]::NewGuid().ToString('N'))
        Set-OnyxExternalWriteRequested $operation | Out-Null
        $observedOperation = @{ operationId = $operation.operationId; marker = $operation.marker
            target = $operation.target; desiredOperation = $operation.desiredOperation
            outcome = 'verified'; reference = "receipt-$type" }
        $resolution = Resolve-OnyxExternalReceipt $operation @($observedOperation)
        Assert-Recovery ($resolution.action -ceq 'reuse' -and $operation.state -ceq 'confirmed') `
            "Confirmed $type effects must be retained and reused."
    }

    $artifactEvidence = @{ id = 'artifact'; inputFingerprints = @{ spec = 'a' * 40 } }
    $reviewEvidence = @{ id = 'review'; inputFingerprints = @{ plan = 'b' * 40 }; dependsOn = @('artifact') }
    $evidenceIndex = @{ artifact = $artifactEvidence; review = $reviewEvidence }
    Assert-Recovery (Test-OnyxEvidenceCurrent $reviewEvidence @{ spec = 'a' * 40; plan = 'b' * 40 } $evidenceIndex) `
        'Current upstream evidence should preserve the review.'
    Assert-Recovery (!(Test-OnyxEvidenceCurrent $reviewEvidence @{ spec = 'c' * 40; plan = 'b' * 40 } $evidenceIndex)) `
        'Changed upstream inputs should invalidate dependent evidence.'
    $noDependencies = @{ inputFingerprints = @{ spec = 'a' * 40 } }
    Assert-Recovery (Test-OnyxEvidenceCurrent $noDependencies @{ spec = 'a' * 40 }) `
        'Missing optional dependency lists should be treated as empty.'
    $malformedDependencies = @{ inputFingerprints = @{ spec = 'a' * 40 }; dependsOn = @($null) }
    Assert-Recovery (!(Test-OnyxEvidenceCurrent $malformedDependencies @{ spec = 'a' * 40 } $evidenceIndex)) `
        'Malformed dependency IDs must fail closed.'
    $reviewDecision = @{ id = 'approval-29'; gate = 'plan'; decision = 'approved'; actor = 'reviewer'
        reference = 'approval-reference'; at = [DateTimeOffset]::UtcNow.ToString('o')
        inputFingerprints = @{ spec = 'a' * 40; branch = 'd' * 40; base = 'e' * 40 }; dependsOn = @('artifact') }
    $reviewIndex = @{ artifact = $artifactEvidence; approval = $reviewDecision }
    Assert-Recovery (Test-OnyxReviewEvidence $reviewDecision 'plan' '' `
        -CurrentFingerprints @{ spec = 'a' * 40; plan = 'b' * 40; branch = 'd' * 40; base = 'e' * 40 } `
        -EvidenceById $reviewIndex) `
        'Fingerprint-bound approval should be usable while all upstream evidence is current.'
    Assert-Recovery (!(Test-OnyxReviewEvidence $reviewDecision 'plan' '' `
        -CurrentFingerprints @{ spec = 'a' * 40; plan = 'b' * 40; branch = 'c' * 40; base = 'e' * 40 } `
        -EvidenceById $reviewIndex)) `
        'Fingerprint-bound approval must fail when an upstream artifact changes.'
    $reviewSource = @{ gate = 'plan'; decision = 'approved'
        inputFingerprints = @{ plan = 'b' * 40 }; privateTranscript = 'PRIVATE_SENTINEL' }
    $reviewProjection = Get-OnyxReviewEvidenceProjection $reviewSource
    $reviewProjection.inputFingerprints.plan = 'changed'
    Assert-Recovery ($reviewSource.inputFingerprints.plan -ceq ('b' * 40) -and
        (ConvertTo-Json $reviewProjection) -notmatch 'PRIVATE_SENTINEL') `
        'Consumer review snapshots must be detached and allowlisted.'
}
finally {
    Remove-Item -LiteralPath $testRoot -Recurse -Force
}

Write-Output 'OnyxKit lifecycle recovery and receipt persistence checks passed.'
