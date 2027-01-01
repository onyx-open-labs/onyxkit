#Requires -Version 7.0

$ErrorActionPreference = 'Stop'
$scripts = Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts'
Import-Module (Join-Path $scripts 'OnyxKitLifecycle.psm1') -Force -DisableNameChecking

function Assert-That($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

# A fallback measurement must come from the intended fresh child, through its first completed turn.
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-usage-test-' + [guid]::NewGuid().ToString('N'))
$rollouts = Join-Path $scratch '2026/12/29'
$null = New-Item -ItemType Directory -Path $rollouts -Force
try {
    @(
        '{"type":"session_meta","timestamp":"2026-12-29T00:00:01Z","payload":{"id":"child","source":{"subagent":{"thread_spawn":{"parent_thread_id":"parent","agent_path":"/root/phase"}}}}}'
        '{"type":"event_msg","timestamp":"2026-12-29T00:00:02Z","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":40,"cached_input_tokens":0,"output_tokens":10,"reasoning_output_tokens":2,"total_tokens":50}}}}'
        '{"type":"event_msg","timestamp":"2026-12-29T00:00:03Z","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":80,"cached_input_tokens":20,"output_tokens":20,"reasoning_output_tokens":4,"total_tokens":100}}}}'
        '{"type":"event_msg","timestamp":"2026-12-29T00:00:04Z","payload":{"type":"task_complete"}}'
        '{"type":"event_msg","timestamp":"2026-12-29T00:00:05Z","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":5000,"total_tokens":5000}}}}'
    ) | Set-Content -LiteralPath (Join-Path $rollouts 'rollout-fixture-child.jsonl') -Encoding utf8

    $window = @{
        AgentPath = '/root/phase'
        SpawnedAt = [DateTimeOffset]'2026-12-29T00:00:00Z'
        ObservedAt = [DateTimeOffset]'2026-12-29T00:00:06Z'
        ThreadId = 'child'
        SessionsDirectory = $scratch
    }
    $collector = Join-Path $scripts 'Get-PhaseTokenUsage.ps1'
    $child = & $collector @window -ParentThreadId 'parent'
    $unrelated = & $collector @window -ParentThreadId 'other-parent'
    Assert-That ($child.Coverage -eq 'Measured' -and $child.TotalTokens -eq 100) 'Child scope included cumulative snapshots or later turns.'
    Assert-That ($unrelated.Coverage -eq 'Unavailable' -and $null -eq $unrelated.TotalTokens) 'Telemetry leaked across parent scopes.'
}
finally {
    # The generated directory holds only this isolated telemetry fixture.
    [IO.Directory]::Delete($scratch, $true)
}

$usage = @{
    semantics = 'inclusive'; model = 'fixture-model'; tier = 'standard'
    input = 80; cached = 20; output = 20; reasoning = 4
}
$price = @{
    model = 'fixture-model'; tier = 'standard'; currency = 'USD'
    inputRate = 2; cachedRate = [decimal]'0.5'; outputRate = 5
    source = 'Fixture pricing'; asOf = '2026-12-28'
}
$exchange = @{
    from = 'USD'; to = 'AUD'; rate = [decimal]'1.5'
    source = 'Fixture exchange'; asOf = '2026-12-29'; direction = 'native-to-AUD'
}
$estimate = Get-OnyxUsageEstimate $usage $price $exchange
Assert-That ($estimate.totalTokens -eq $child.TotalTokens) 'Cached input or reasoning inflated token counts.'
Assert-That ($estimate.estimatedAud -eq [decimal]'0.000345') 'Verified AUD arithmetic or precision is incorrect.'
Assert-That ($estimate.priceSource -eq $price.source -and $estimate.priceDate -eq $price.asOf) 'Pricing provenance was lost.'
Assert-That ($estimate.fxSource -eq $exchange.source -and $estimate.fxDate -eq $exchange.asOf -and
    $estimate.audPerNative -eq $exchange.rate) 'Exchange provenance or conversion direction was lost.'

# Direction and qualifier evidence must be explicit before a rate can be used.
$wrongDirection = @{} + $exchange
$wrongDirection.direction = 'AUD-per-native (declared as native-per-AUD)'
$reverseEstimate = Get-OnyxUsageEstimate $usage $price $wrongDirection
Assert-That ($null -eq $reverseEstimate.estimatedAud) 'A wrongly declared FX direction produced an estimate.'
$qualifiedPrice = @{} + $price
$qualifiedPrice.qualifiers = @('unsupported-context-window')
$qualifiedEstimate = Get-OnyxUsageEstimate $usage $qualifiedPrice $exchange
Assert-That ($null -eq $qualifiedEstimate.estimatedAud) 'Unsupported price qualifiers produced an estimate.'
$inverseFx = @{} + $exchange
$inverseFx.direction = 'native-per-AUD'
$inverseFx.rate = [decimal]'0.6666666666666667'
$inverseFx.transform = 'reciprocal'
$inverseEstimate = Get-OnyxUsageEstimate $usage $price $inverseFx
Assert-That ([math]::Abs([double]$inverseEstimate.audPerNative - 1.5) -lt 0.0000000001 -and
    $inverseEstimate.fxTransform -eq 'reciprocal') 'Approved inverse FX evidence lost its source direction or reciprocal provenance.'

$partialUsage = @{} + $usage
$partialUsage.Remove('output')
$partialEstimate = Get-OnyxUsageEstimate $partialUsage $price $exchange
Assert-That ($null -eq $partialEstimate.totalTokens -and $null -eq $partialEstimate.estimatedAud) `
    'Partial usage fabricated a total or a cost.'

$zeroUsage = @{} + $usage
$zeroUsage.input = $zeroUsage.cached = $zeroUsage.output = $zeroUsage.reasoning = 0
$zero = Get-OnyxUsageEstimate $zeroUsage $price $exchange
Assert-That ($null -ne $zero.totalTokens -and $zero.totalTokens -eq 0 -and
    $null -ne $zero.estimatedAud -and $zero.estimatedAud -eq 0) 'Measured zero became unavailable.'

$missingFx = Get-OnyxUsageEstimate $usage $price
$missingPrice = Get-OnyxUsageEstimate $usage -Exchange $exchange
$wrongTier = @{} + $price
$wrongTier.tier = 'priority'
$mismatchedPrice = Get-OnyxUsageEstimate $usage $wrongTier $exchange
$undatedExchange = @{} + $exchange
$undatedExchange.Remove('asOf')
$unverifiedFx = Get-OnyxUsageEstimate $usage $price $undatedExchange
$malformedPrice = @{} + $price
$malformedPrice.inputRate = 'not a rate'
$badRate = Get-OnyxUsageEstimate $usage $malformedPrice $exchange
$malformedPrice.inputRate = ''
$emptyRate = Get-OnyxUsageEstimate $usage $malformedPrice $exchange
$malformedFx = @{} + $exchange
$malformedFx.asOf = 'not a date'
$badDate = Get-OnyxUsageEstimate $usage $price $malformedFx
foreach ($unpriced in @($missingFx, $missingPrice, $mismatchedPrice, $unverifiedFx, $badRate, $emptyRate, $badDate)) {
    Assert-That ($unpriced.totalTokens -eq 100 -and $null -eq $unpriced.estimatedAud) 'Unverified pricing or FX produced an estimate or lost usage.'
}
$missingInput = @{} + $usage
$missingInput.Remove('input')
$unmeasured = Get-OnyxUsageEstimate $missingInput $price $exchange
Assert-That ($null -eq $unmeasured.totalTokens -and $null -eq $unmeasured.estimatedAud) 'Missing token usage became zero or produced an estimate.'
$nativePrice = @{} + $price
$nativePrice.currency = 'AUD'
$native = Get-OnyxUsageEstimate $usage $nativePrice
Assert-That ($native.estimatedAud -eq [decimal]'0.00023' -and $native.audPerNative -eq 1) 'Native AUD pricing requires identity conversion.'

$cutoff = [DateTimeOffset]'2026-12-29T00:00:10Z'
$phase = @{
    scope = 'implement-1'; cutoff = '2026-12-29T00:00:04Z'
    totalTokens = $estimate.totalTokens; estimatedAud = $estimate.estimatedAud
}
$scopes = @('implement-1', 'implement-2', 'orchestration-1', 'orchestration-2', 'end-build-1', 'future')
$measurements = @(
    $phase
    $phase
    @{ scope = 'implement-2'; cutoff = '2026-12-29T00:00:05Z'; totalTokens = 25 }
    @{ scope = 'orchestration-1'; cutoff = '2026-12-29T00:00:06Z'; totalTokens = 150; overlaps = $true }
    @{ scope = 'orchestration-2'; cutoff = '2026-12-29T00:00:07Z'; totalTokens = 15 }
    @{ scope = 'end-build-1'; cutoff = $cutoff; totalTokens = 0; estimatedAud = [decimal]0 }
    @{ scope = 'another-issue'; cutoff = $cutoff; totalTokens = 1000; estimatedAud = [decimal]25 }
    @{ scope = 'future'; cutoff = '2026-12-29T00:00:11Z'; totalTokens = 999; estimatedAud = [decimal]1 }
)
$aggregate = Measure-OnyxLifecycleUsage $scopes $measurements $cutoff
Assert-That ($aggregate.tokenSubtotal -eq 140 -and $aggregate.audSubtotal -eq $estimate.estimatedAud) 'Cross-session subtotal duplicated a measurement or included out-of-scope activity.'
Assert-That ($aggregate.expected -eq 6 -and $aggregate.tokenCoverage -eq 4 -and $aggregate.costCoverage -eq 2) 'Token and pricing coverage did not preserve missing, overlapping or zero data.'
Assert-That ([DateTimeOffset]$aggregate.cutoff -eq $cutoff) 'The lifecycle measurement cutoff changed.'
Assert-That ($aggregate.tokenCoverageLabel -eq 'Partial' -and $aggregate.costCoverageLabel -eq 'Partial' -and
    $aggregate.missingUsage -eq 2 -and $aggregate.overlapping -eq 1 -and $aggregate.unpriced -eq 2) `
    'Lifecycle usage did not expose independent partial coverage and safe scope counts.'
$publicAggregate = Get-OnyxPublicLifecycleUsageReport @{ issueKey = 'OK-29'; lifecycleId = ('e' * 32) } $aggregate
Assert-That ($publicAggregate.closureBlockedByMissingTelemetry -eq $false -and
    $publicAggregate.tokenCompleteness -eq 'Attributable partial subtotal' -and
    $publicAggregate.overlapping -eq 1) 'Lifecycle public projection blocked on telemetry or hid partial coverage.'

$lifecycleRecord = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29' ('c' * 40)
$phaseAttempt = New-OnyxPhaseAttempt $lifecycleRecord 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
$retained = Set-OnyxPhaseAttemptUsage $lifecycleRecord $phaseAttempt @{
    input = 80; cached = 20; output = 20; reasoning = 4; semantics = 'inclusive'
    actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'fixture-runtime'
    sourceReference = 'PRIVATE_SESSION_SCOPE'; startedAt = '2026-12-29T00:00:01Z'
    finishedAt = '2026-12-29T00:00:04Z'; cutoff = '2026-12-29T00:00:04Z'
} $price $exchange
$retryRecord = Set-OnyxPhaseAttemptUsage $lifecycleRecord $phaseAttempt @{
    input = 80; cached = 20; output = 20; reasoning = 4; semantics = 'inclusive'
    actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'fixture-runtime'
    sourceReference = 'PRIVATE_SESSION_SCOPE'; startedAt = '2026-12-29T00:00:01Z'
    finishedAt = '2026-12-29T00:00:04Z'; cutoff = '2026-12-29T00:00:04Z'
} $price $exchange
Assert-That ($retained.scope -eq $phaseAttempt.id -and $retained.totalTokens -eq 100 -and
    $retryRecord.scope -eq $retained.scope -and $lifecycleRecord.usage.Count -eq 1) `
    'Retaining or retrying usage was not idempotent for the stable phase attempt.'
$publicUsage = Get-OnyxPublicUsageReport $lifecycleRecord $retained
$retryProjection = Get-OnyxPublicUsageReport $lifecycleRecord $retained -ReportRetry
$publicJson = ConvertTo-Json $publicUsage -Depth 20
Assert-That ($publicUsage.estimatedCostLabel -eq 'Estimated API-equivalent cost (AUD)' -and
    $publicUsage.usageScope -eq 'Phase attempt' -and $retryProjection.reportRetry -eq $true -and
    $retryProjection.totalTokens -eq $publicUsage.totalTokens -and
    $publicJson -notmatch 'PRIVATE_SESSION_SCOPE|fixture-runtime|C:\\') `
    'Public usage projection leaked private evidence or omitted the estimate label.'
$conflicting = @{} + $retained
$conflicting.inputTokens = 81
$conflictRejected = $false
try { $null = Set-OnyxPhaseAttemptUsage $lifecycleRecord $phaseAttempt @{
        input = 81; cached = 20; output = 20; reasoning = 4; semantics = 'inclusive'
        actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'fixture-runtime'
        sourceReference = 'PRIVATE_SESSION_SCOPE'; startedAt = '2026-12-29T00:00:01Z'
        finishedAt = '2026-12-29T00:00:04Z'; cutoff = '2026-12-29T00:00:04Z'
    } $price $exchange } catch { $conflictRejected = $true }
Assert-That $conflictRejected 'Conflicting repeat measurement for one attempt was not rejected.'
$snapshotLifecycle = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29' ('d' * 40)
$snapshotAttempt = New-OnyxPhaseAttempt $snapshotLifecycle 'Plan' @{ model = 'gpt-6-luna'; effort = 'medium' }
$snapshotObservation = @{
    input = 10; cached = 0; output = 2; reasoning = 0; semantics = 'inclusive'
    actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'runtime'
    startedAt = '2026-12-29T00:00:01Z'; finishedAt = '2026-12-29T00:00:04Z'
    cutoff = '2026-12-29T00:00:04Z'; snapshots = @(
        @{ timestamp = '2026-12-29T00:00:02Z'; input = 40; cached = 10; output = 10; reasoning = 2; semantics = 'inclusive' }
        @{ timestamp = '2026-12-29T00:00:03Z'; input = 80; cached = 20; output = 20; reasoning = 4; semantics = 'inclusive' }
        @{ timestamp = '2026-12-29T00:00:05Z'; input = 500; cached = 100; output = 100; reasoning = 20; semantics = 'inclusive' }
    )
}
$snapshotUsage = Set-OnyxPhaseAttemptUsage $snapshotLifecycle $snapshotAttempt $snapshotObservation $price $exchange
Assert-That ($snapshotUsage.totalTokens -eq 100) 'Cumulative usage snapshots were summed or post-cutoff evidence was selected.'
$partialSnapshotObservation = @{
    input = 50; cached = 20; output = 40; reasoning = 3; semantics = 'inclusive'
    actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'runtime'
    startedAt = '2026-12-29T00:00:01Z'; finishedAt = '2026-12-29T00:00:04Z'
    cutoff = '2026-12-29T00:00:04Z'; snapshots = @(
        @{ timestamp = '2026-12-29T00:00:03Z'; input = 50 }
    )
}
$partialSnapshotLifecycle = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29' ('f' * 40)
$partialSnapshotAttempt = New-OnyxPhaseAttempt $partialSnapshotLifecycle 'Plan' @{ model = 'gpt-6-luna'; effort = 'medium' }
$partialSnapshotUsage = Set-OnyxPhaseAttemptUsage $partialSnapshotLifecycle $partialSnapshotAttempt $partialSnapshotObservation $null $null
Assert-That ($partialSnapshotUsage.inputTokens -eq 50 -and $null -eq $partialSnapshotUsage.outputTokens -and
    $null -eq $partialSnapshotUsage.totalTokens -and $partialSnapshotObservation.output -eq 40) `
    'Selected partial snapshot inherited stale counters or mutated the source observation.'
$sameTimestampConflict = $false
try {
    $null = Set-OnyxPhaseAttemptUsage $partialSnapshotLifecycle $partialSnapshotAttempt @{
        input = 50; cached = 20; output = 40; reasoning = 3; semantics = 'inclusive'
        actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'runtime'
        startedAt = '2026-12-29T00:00:01Z'; finishedAt = '2026-12-29T00:00:04Z'
        cutoff = '2026-12-29T00:00:04Z'; snapshots = @(
            @{ timestamp = '2026-12-29T00:00:03Z'; input = 50; output = 40 }
            @{ timestamp = '2026-12-29T00:00:03Z'; input = 60; output = 40 }
        )
    } $null $null
} catch { $sameTimestampConflict = $true }
Assert-That $sameTimestampConflict 'Conflicting snapshots at the same timestamp were not rejected.'
$permutationLifecycle = New-OnyxLifecycle 'OK-29' 'https://jira.example.invalid/browse/OK-29' `
    'forge.example.invalid/example/project' 'task/OK-29' ('9' * 40)
$permutationAttempt = New-OnyxPhaseAttempt $permutationLifecycle 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
$permutationObservation = @{
    input = 80; cached = 20; output = 20; reasoning = 4; semantics = 'inclusive'
    actualModel = 'fixture-model'; serviceTier = 'standard'; source = 'fixture-runtime'
    sourceReference = 'PRIVATE_SESSION_SCOPE'; startedAt = '2026-12-29T00:00:01Z'
    finishedAt = '2026-12-29T00:00:04Z'; cutoff = '2026-12-29T00:00:04Z'
}
$null = Set-OnyxPhaseAttemptUsage $permutationLifecycle $permutationAttempt $permutationObservation $price $exchange
$permutationPath = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-usage-state-' + [guid]::NewGuid().ToString('N') + '.json')
try {
    Save-OnyxLifecycle $permutationPath $permutationLifecycle
    $permutationLoaded = Read-OnyxLifecycle $permutationPath 'OK-29' 'forge.example.invalid/example/project' 'task/OK-29' `
        -IssueUrl 'https://jira.example.invalid/browse/OK-29'
    $reordered = [ordered]@{}
    foreach ($key in @('cutoff','finishedAt','startedAt','sourceReference','source','serviceTier','actualModel','semantics','reasoning','output','cached','input')) {
        $reordered[$key] = $permutationObservation[$key]
    }
    $reordered.startedAt = '2026-12-29T00:00:01+00:00'
    $reordered.finishedAt = '2026-12-29T00:00:04+00:00'
    $reordered.cutoff = '2026-12-29T00:00:04+00:00'
    $retryAfterRead = Set-OnyxPhaseAttemptUsage $permutationLoaded $permutationAttempt $reordered $price $exchange
    Assert-That ($retryAfterRead.totalTokens -eq 100 -and $permutationLoaded.usage.Count -eq 1) `
        'Save/read retry with reordered dictionaries or normalized timestamps was not idempotent.'
} finally { if (Test-Path -LiteralPath $permutationPath) { Remove-Item -LiteralPath $permutationPath -Force } }
$independentCoverage = Measure-OnyxLifecycleUsage @('a','b') @(
    @{ scope = 'a'; totalTokens = $null; estimatedAud = [decimal]1; cutoff = '2026-12-29T00:00:04Z' }
    @{ scope = 'b'; totalTokens = [decimal]100; estimatedAud = $null; cutoff = '2026-12-29T00:00:04Z' }
) ([DateTimeOffset]'2026-12-29T00:00:04Z')
Assert-That ($independentCoverage.tokenCoverage -eq 1 -and $independentCoverage.costCoverage -eq 1 -and
    $independentCoverage.unpriced -eq 1 -and $independentCoverage.pricedWithoutTokens -eq 1 -and
    $independentCoverage.costCompleteness -ne 'Complete') `
    'Independent token/pricing scope coverage was hidden, negative or falsely complete.'
$independentPublic = Get-OnyxPublicLifecycleUsageReport @{ issueKey = 'OK-29'; lifecycleId = ('e' * 32) } $independentCoverage
Assert-That ($independentPublic.unpriced -eq 1 -and $independentPublic.pricedWithoutTokens -eq 1) `
    'Public lifecycle projection omitted a side of independent usage/pricing coverage.'
$savePath = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-usage-state-' + [guid]::NewGuid().ToString('N') + '.json')
try {
    Save-OnyxLifecycle $savePath $lifecycleRecord
    $loadedUsage = Read-OnyxLifecycle $savePath 'OK-29' 'forge.example.invalid/example/project' 'task/OK-29' `
        -IssueUrl 'https://jira.example.invalid/browse/OK-29'
    Assert-That ($loadedUsage.usage.Count -eq 1 -and $loadedUsage.usage[0].sourceReference -eq 'PRIVATE_SESSION_SCOPE' -and
        $loadedUsage.usage[0].inputTokens -eq 80) 'Lifecycle usage serialization or v1 reader compatibility failed.'
}
finally { if (Test-Path -LiteralPath $savePath) { Remove-Item -LiteralPath $savePath -Force } }

$context = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' `
    'forge.example.invalid/example/project' 'task/OK-28-usage' ('a' * 40)
$context.usage = @(@{ scope = 'PRIVATE_TELEMETRY_SCOPE'; expected = 1; tokenCoverage = 1; privateId = 'PRIVATE_ID' })
$attempt = New-OnyxPhaseAttempt $context 'Implement' @{ model = 'gpt-6-luna'; effort = 'medium' }
$attempt.usageReference = 'PRIVATE_USAGE_REFERENCE'
$attempt.privateTranscript = 'PRIVATE_TRANSCRIPT_MARKER'
$attempt.result = 'PASSED'
$attempt.evidence = @(@{ check = 'tests'; result = 'PASSED'; fingerprint = 'b' * 40; rawTranscript = 'PRIVATE_TRANSCRIPT_MARKER' })
$consumerSnapshot = Get-OnyxPublicPhaseEvidence $context $attempt
$snapshotJson = ConvertTo-Json $consumerSnapshot -Depth 20
Assert-That ($consumerSnapshot.lifecycleId -ceq $context.lifecycleId -and $consumerSnapshot.attemptId -ceq $attempt.id) `
    'Public usage and phase evidence must correlate to the verified attempt.'
Assert-That ($snapshotJson -notmatch 'PRIVATE_TELEMETRY_SCOPE|PRIVATE_ID|PRIVATE_USAGE_REFERENCE|PRIVATE_TRANSCRIPT_MARKER') `
    'Consumer evidence must omit private usage, transcript and unrelated fields.'
$consumerSnapshot.evidence[0].result = 'FAILED'
Assert-That ($attempt.evidence[0].result -ceq 'PASSED') 'Consumer projections must not mutate authoritative attempt evidence.'

Write-Output 'OnyxKit lifecycle usage checks passed.'
