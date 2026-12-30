#Requires -Version 7.3

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1') -Force
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-version-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $testRoot
function Assert-Version([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }
function Assert-VersionRejected([scriptblock]$Action, [string]$Pattern) {
    try { & $Action | Out-Null } catch { if ($_.Exception.Message -match $Pattern) { return }; throw }
    throw "Expected lifecycle version rejection matching $Pattern."
}

try {
    $repo = 'forge.example.invalid/example/project'
    $branch = 'task/OK-28-version-fixture'
    $key = 'OK-28'
    $path = Join-Path $testRoot "$key.json"
    $record = New-OnyxLifecycle $key 'https://jira.example.invalid/browse/OK-28' $repo $branch ('a' * 40)
    Save-OnyxLifecycle $path $record

    # A known v1 record with absent additive fields remains readable without inventing approval or receipt evidence.
    $legacy = Read-OnyxLifecycle $path $key $repo $branch
    foreach ($field in @('attempts','receipts','reviews','artefacts','usage','modeChanges',
            'completedAt','correctionCount','backlog')) { $legacy.Remove($field) }
    [IO.File]::WriteAllText($path, (ConvertTo-Json $legacy -Depth 40))
    $sourceSnapshot = [IO.File]::ReadAllText($path)
    $sourceCopy = Join-Path $testRoot 'legacy-source.snapshot'
    [IO.File]::WriteAllText($sourceCopy, $sourceSnapshot)
    $read = Read-OnyxLifecycle $path $key $repo $branch
    Assert-Version ($read.attempts.Count -eq 0 -and $read.receipts.Count -eq 0 -and $read.reviews.Count -eq 0) `
        'Unambiguous additive v1 collections should default empty.'
    Assert-Version ($read.modeChanges.Count -eq 0 -and $read.backlog.Count -eq 0 -and
        $read.correctionCount -eq 0 -and $null -eq $read.completedAt) 'Additive v1 lifecycle defaults were not applied.'
    Assert-Version ($read.revision -eq 1 -and $read.lifecycleId -ceq $legacy.lifecycleId) `
        'Compatible v1 read changed identity or revision.'
    Save-OnyxLifecycle $path $read
    $converted = Read-OnyxLifecycle $path $key $repo $branch
    Assert-Version ($converted.revision -eq 2 -and $converted.reviews.Count -eq 0 -and
        $converted.receipts.Count -eq 0 -and $converted.attempts.Count -eq 0) `
        'Validated additive v1 conversion synthesized progress, receipt or approval evidence.'
    Assert-Version ([IO.File]::ReadAllText($sourceCopy) -ceq $sourceSnapshot) `
        'The preserved source fixture changed during validated conversion.'
    $failedConversion = $converted.Clone()
    $failedConversion['attempts'] = @(@{ id = 'invalid-record' })
    Assert-VersionRejected { Save-OnyxLifecycle $path $failedConversion } 'attempt shape'
    Assert-Version ((Read-OnyxLifecycle $path $key $repo $branch).revision -eq $converted.revision) `
        'A failed conversion must preserve the last accepted record.'

    $future = $read.Clone()
    $future.schemaVersion = 2
    $futureBytes = ConvertTo-Json $future -Depth 40
    [IO.File]::WriteAllText($path, $futureBytes)
    Assert-VersionRejected { Read-OnyxLifecycle $path $key $repo $branch } 'version is unsupported'
    Assert-Version ([IO.File]::ReadAllText($path) -ceq $futureBytes) 'Unknown future schema was modified.'

    $unknownShape = $converted.Clone()
    $unknownShape.Remove('mode')
    $unknownShapeBytes = ConvertTo-Json $unknownShape -Depth 40
    [IO.File]::WriteAllText($path, $unknownShapeBytes)
    Assert-VersionRejected { Read-OnyxLifecycle $path $key $repo $branch } 'record shape'
    Assert-Version ([IO.File]::ReadAllText($path) -ceq $unknownShapeBytes) 'Unknown legacy shape was modified.'

    $malformed = '{"schemaVersion":'
    [IO.File]::WriteAllText($path, $malformed)
    Assert-VersionRejected { Read-OnyxLifecycle $path $key $repo $branch } 'malformed'
    Assert-Version ([IO.File]::ReadAllText($path) -ceq $malformed) 'Malformed record was modified.'
}
finally {
    Remove-Item -LiteralPath $testRoot -Recurse -Force
}

Write-Output 'OnyxKit lifecycle version and compatible v1 checks passed.'
