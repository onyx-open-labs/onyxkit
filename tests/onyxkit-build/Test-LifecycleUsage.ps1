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
    source = 'Fixture exchange'; asOf = '2026-12-29'
}
$estimate = Get-OnyxUsageEstimate $usage $price $exchange
Assert-That ($estimate.totalTokens -eq $child.TotalTokens) 'Cached input or reasoning inflated token counts.'
Assert-That ($estimate.estimatedAud -eq [decimal]'0.000345') 'Verified AUD arithmetic or precision is incorrect.'
Assert-That ($estimate.priceSource -eq $price.source -and $estimate.priceDate -eq $price.asOf) 'Pricing provenance was lost.'
Assert-That ($estimate.fxSource -eq $exchange.source -and $estimate.fxDate -eq $exchange.asOf -and
    $estimate.audPerNative -eq $exchange.rate) 'Exchange provenance or conversion direction was lost.'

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
