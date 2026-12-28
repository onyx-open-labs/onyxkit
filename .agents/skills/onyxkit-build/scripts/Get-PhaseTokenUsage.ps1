[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $AgentPath,
    [Parameter(Mandatory)] [DateTimeOffset] $SpawnedAt,
    [DateTimeOffset] $ObservedAt = [DateTimeOffset]::UtcNow,
    [string] $ParentThreadId = $env:CODEX_THREAD_ID,
    [string] $ThreadId,
    [string] $SessionsDirectory = $(
        if ($env:CODEX_HOME) { Join-Path $env:CODEX_HOME 'sessions' }
        else { Join-Path $HOME '.codex/sessions' }
    )
)

$ErrorActionPreference = 'Stop'

function New-UsageResult($Reason, $Usage = $null) {
    $coverage = 'Unavailable'
    if ($null -ne $Usage) {
        $missing = @('input_tokens', 'cached_input_tokens', 'output_tokens', 'reasoning_output_tokens', 'total_tokens') |
            Where-Object { $null -eq $Usage.$_ }
        $coverage = if ($missing) { 'Partial' } else { 'Measured' }
        if ($missing) { $Reason = "Missing runtime counters: $($missing -join ', ')." }
    }
    [pscustomobject]@{
        Coverage = $coverage
        Source = if ($null -ne $Usage) { 'Codex rollout event_msg/token_count/total_token_usage' } else { $null }
        Reason = $Reason
        InputTokens = $Usage.input_tokens
        CachedInputTokens = $Usage.cached_input_tokens
        OutputTokens = $Usage.output_tokens
        ReasoningTokens = $Usage.reasoning_output_tokens
        TotalTokens = $Usage.total_tokens
    }
}

if (-not $ParentThreadId) {
    return New-UsageResult 'The parent Codex thread ID is unavailable.'
}
if ($ObservedAt -lt $SpawnedAt) {
    throw 'ObservedAt must be at or after SpawnedAt.'
}

$matchingFiles = @(
    # Codex rollout directories use the writer's calendar date.
    for ($date = $SpawnedAt.UtcDateTime.Date.AddDays(-1); $date -le $ObservedAt.UtcDateTime.Date.AddDays(1); $date = $date.AddDays(1)) {
        $folder = Join-Path $SessionsDirectory $date.ToString('yyyy/MM/dd', [cultureinfo]::InvariantCulture)
        if (-not (Test-Path -LiteralPath $folder -PathType Container)) { continue }
        foreach ($file in Get-ChildItem -LiteralPath $folder -Filter 'rollout-*.jsonl' -File) {
            if ($ThreadId -and -not $file.Name.EndsWith("-$ThreadId.jsonl")) { continue }
            $header = Get-Content -LiteralPath $file.FullName -TotalCount 1 -ErrorAction SilentlyContinue
            if (-not $header) { continue }
            try { $session = $header | ConvertFrom-Json }
            catch { continue }
            if ($session.type -ne 'session_meta') { continue }
            $spawn = $session.payload.source.subagent.thread_spawn
            if ($spawn.parent_thread_id -ne $ParentThreadId -or $spawn.agent_path -cne $AgentPath) { continue }
            if ($ThreadId -and $session.payload.id -ne $ThreadId) { continue }
            $sessionStart = [DateTimeOffset] $session.timestamp
            if ($sessionStart -ge $SpawnedAt -and $sessionStart -le $ObservedAt) { $file }
        }
    }
)

if ($matchingFiles.Count -ne 1) {
    return New-UsageResult "Expected one child rollout in the phase window and found $($matchingFiles.Count)."
}

try {
    $sharing = [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete
    $stream = [IO.File]::Open($matchingFiles[0].FullName, [IO.FileMode]::Open, [IO.FileAccess]::Read, $sharing)
    $reader = [IO.StreamReader]::new($stream)
    $usage = $null
    while ($null -ne ($line = $reader.ReadLine())) {
        if ($line -notmatch '"type"\s*:\s*"(token_count|task_complete)"') { continue }
        try { $entry = $line | ConvertFrom-Json }
        catch { continue }
        if ($entry.type -ne 'event_msg') { continue }
        if ([DateTimeOffset] $entry.timestamp -gt $ObservedAt) { break }
        if ($entry.payload.type -eq 'task_complete') {
            if ($null -ne $usage) { return New-UsageResult $null $usage }
            break
        }
        if ($entry.payload.type -eq 'token_count' -and $null -ne $entry.payload.info.total_token_usage) {
            $usage = $entry.payload.info.total_token_usage
        }
    }
}
catch [IO.IOException], [UnauthorizedAccessException] {
    return New-UsageResult 'The matching child rollout could not be read.'
}
finally {
    if ($reader) { $reader.Dispose() }
    elseif ($stream) { $stream.Dispose() }
}

New-UsageResult 'The first completed child turn has no readable cumulative token telemetry in the phase window.'
