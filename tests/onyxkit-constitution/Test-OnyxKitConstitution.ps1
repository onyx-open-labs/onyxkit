#Requires -Version 7.0

$ErrorActionPreference = 'Stop'
$sourceRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$initialiser = Join-Path $sourceRoot 'build/Initialize-OnyxKit.ps1'
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-test-' + [guid]::NewGuid().ToString('N'))
$basePath = 'docs/constitution/constitution.md'
$overridePath = '.specify/templates/overrides/constitution-template.md'
$livePath = '.specify/memory/constitution.md'
$skillPath = '.agents/skills/onyxkit-constitution/SKILL.md'
$publisherPath = '.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1'
$nativePath = '.agents/skills/speckit-constitution/SKILL.md'
$expectedBase = (Get-FileHash -LiteralPath (Join-Path $sourceRoot $basePath)).Hash

function Assert-That($Condition, $Message) {
    if (-not $Condition) { throw $Message }
}

function Assert-Fails([scriptblock]$Action, [string]$Pattern) {
    try { & $Action | Out-Null } catch {
        if ($_.Exception.Message -notmatch $Pattern) { throw }
        return
    }
    throw "Expected failure matching '$Pattern'."
}

function Assert-PublicationFailure([scriptblock]$Action, [string]$Category) {
    try { & $Action | Out-Null } catch {
        $message = $_.Exception.Message
        if (-not $message.Contains("[$Category]") -or -not $message.Contains($livePath)) {
            throw "Expected publication diagnostic [$Category] for $livePath."
        }
        if ($message.Contains($scratch, [StringComparison]::OrdinalIgnoreCase) -or
            $message.Contains('private-fixture-detail')) {
            throw 'Publication diagnostics exposed fixture internals.'
        }
        return
    }
    throw "Expected publication to fail with [$Category]."
}

function New-Fixture([string]$Name, [switch]$Authored) {
    $project = Join-Path $scratch $Name
    foreach ($relative in @(
        '.specify/integration.json',
        '.specify/init-options.json',
        '.specify/scripts/powershell/common.ps1',
        '.specify/scripts/powershell/resolve-template.ps1',
        '.specify/templates/constitution-template.md',
        '.specify/memory/.constitution-template.json',
        $nativePath
    )) {
        $target = Join-Path $project $relative
        [IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
        [IO.File]::Copy((Join-Path $sourceRoot $relative), $target)
    }
    if ($Authored) {
        Set-Content -LiteralPath (Join-Path $project $livePath) -Value '# Authored project policy'
    }
    return $project
}

function Get-ResolvedTemplate([string]$Project) {
    $previous = $env:SPECIFY_INIT_DIR
    try {
        $env:SPECIFY_INIT_DIR = $Project
        & (Join-Path $Project '.specify/scripts/powershell/resolve-template.ps1') constitution-template -Json |
            ConvertFrom-Json | Select-Object -ExpandProperty TEMPLATE_CONTENT
    } finally {
        $env:SPECIFY_INIT_DIR = $previous
    }
}

[IO.Directory]::CreateDirectory($scratch) | Out-Null
try {
    $project = New-Fixture 'installation' -Authored
    $live = Join-Path $project $livePath
    $original = (Get-FileHash -LiteralPath $live).Hash
    Assert-That ((Get-ResolvedTemplate $project) -match '\[PROJECT_NAME\]') 'Expected the generic fallback before installation.'
    $contribution = Join-Path $project '.specify/presets/team/templates/constitution-template.md'
    [IO.Directory]::CreateDirectory((Split-Path $contribution)) | Out-Null
    Set-Content -LiteralPath $contribution -Value '# Team policy'
    $result = @(& $initialiser -ProjectRoot $project 3>&1)
    Assert-That (($result -join ' ') -match 'presets/team') 'Setup should report the existing template contribution.'
    foreach ($asset in $basePath, $overridePath, $skillPath, $publisherPath) {
        Assert-That (Test-Path -LiteralPath (Join-Path $project $asset) -PathType Leaf) "Setup omitted $asset."
    }
    Assert-That ((Get-ResolvedTemplate $project) -ceq (Get-Content -Raw -LiteralPath (Join-Path $sourceRoot $basePath))) 'Installed template did not resolve to the shared base.'
    $installedBase = Get-Item -LiteralPath (Join-Path $project $basePath)
    $writeTime = $installedBase.LastWriteTimeUtc
    & $initialiser -ProjectRoot $project 3>$null | Out-Null
    $installedBase.Refresh()
    Assert-That ($installedBase.LastWriteTimeUtc -eq $writeTime) 'Identical reinstall rewrote an asset.'
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $original) 'Setup changed the authored constitution.'

    $fallback = New-Fixture 'fallback' -Authored
    & $initialiser -ProjectRoot $fallback | Out-Null
    [IO.File]::Delete((Join-Path $fallback $basePath))
    [IO.File]::Delete((Join-Path $fallback $overridePath))
    Assert-That ((Get-ResolvedTemplate $fallback) -match '\[PROJECT_NAME\]') 'Core fallback should still resolve without the Onyx base.'
    Assert-That ((Get-FileHash -LiteralPath (Join-Path $fallback $livePath)).Hash -eq $original) 'Reading the fallback changed the authored constitution.'

    $collision = New-Fixture 'collision' -Authored
    $collisionPath = Join-Path $collision $overridePath
    [IO.Directory]::CreateDirectory((Split-Path $collisionPath)) | Out-Null
    Set-Content -LiteralPath $collisionPath -Value 'Foreign override'
    Assert-Fails { & $initialiser -ProjectRoot $collision } 'overrides/constitution-template'
    Assert-That ((Get-Content -LiteralPath $collisionPath) -eq 'Foreign override') 'Setup replaced an existing override.'
    Assert-That (-not (Test-Path -LiteralPath (Join-Path $collision $basePath))) 'Setup published assets before identifying a collision.'
    Assert-That ((Get-FileHash -LiteralPath (Join-Path $collision $livePath)).Hash -eq $original) 'Collision changed the live document.'

    $rollback = New-Fixture 'rollback' -Authored
    Assert-Fails {
        & {
            function New-Item([string]$ItemType, [string]$Path) {
                if ((Split-Path -Leaf $Path) -eq 'overrides') {
                    throw 'Simulated installation failure creating overrides.'
                }
                Microsoft.PowerShell.Management\New-Item @PSBoundParameters
            }
            & $initialiser -ProjectRoot $rollback
        }
    } 'Simulated installation failure'
    Assert-That (-not (Test-Path -LiteralPath (Join-Path $rollback $basePath))) 'Setup left its earlier base copy after failure.'
    Assert-That ((Get-FileHash -LiteralPath (Join-Path $rollback $livePath)).Hash -eq $original) 'Rollback changed the live document.'

    $missing = New-Fixture 'missing'
    [IO.File]::Delete((Join-Path $missing $nativePath))
    Assert-Fails { & $initialiser -ProjectRoot $missing } 'speckit-constitution/SKILL'
    Assert-That (-not (Test-Path -LiteralPath (Join-Path $missing $livePath))) 'Failed setup created a constitution.'

    $unsafe = New-Fixture 'unsafe'
    New-Item -ItemType Junction -Path (Join-Path $unsafe 'docs') -Target $scratch | Out-Null
    try {
        Assert-Fails { & $initialiser -ProjectRoot $unsafe } 'docs'
        Assert-That (-not (Test-Path -LiteralPath (Join-Path $scratch 'constitution'))) 'Setup followed a junction.'
    } finally {
        [IO.Directory]::Delete((Join-Path $unsafe 'docs'))
    }

    $publisher = Join-Path $project $publisherPath
    $draft = Join-Path $scratch 'draft.md'
    Set-Content -LiteralPath $draft -Value "# New project policy`n`n**Version**: 0.6.0 | **Last Amended**: 2026-12-26" -Encoding utf8NoBOM
    $newHash = (Get-FileHash -LiteralPath $draft).Hash
    Assert-Fails { & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash 'absent' -ExpectedBaseHash $expectedBase } 'changed'
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $original) 'Stale snapshot replaced the live file.'
    Assert-Fails { & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash $original -ExpectedBaseHash ('0' * 64) } 'base'
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $original) 'Stale base replaced the live file.'

    $lock = [IO.File]::Open($live, 'Open', 'Read', 'Read')
    try {
        Assert-PublicationFailure {
            & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash $original -ExpectedBaseHash $expectedBase
        } 'SharingViolation'
    } finally {
        $lock.Dispose()
    }
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $original) 'Failed publication changed the live file.'

    $failureProject = New-Fixture 'publication-failure'
    & $initialiser -ProjectRoot $failureProject | Out-Null
    $failurePublisher = Join-Path $failureProject $publisherPath
    $failureLive = Join-Path $failureProject $livePath
    [IO.File]::Delete((Join-Path $failureProject '.specify/memory/.constitution-template.json'))
    [IO.Directory]::Delete((Split-Path -Parent $failureLive))
    $failureCases = [ordered]@{
        AccessDenied = [UnauthorizedAccessException]::new('private-fixture-detail')
        PublicationIO = [IO.IOException]::new('private-fixture-detail')
    }
    foreach ($case in $failureCases.GetEnumerator()) {
        Assert-PublicationFailure {
            & {
                function New-Item([string]$ItemType, [string]$Path) { throw $case.Value }
                & $failurePublisher -ProjectRoot $failureProject -DraftPath $draft -ExpectedConstitutionHash 'absent' -ExpectedBaseHash $expectedBase
            }
        } $case.Key
        Assert-That (-not (Test-Path -LiteralPath $failureLive)) 'Failed publication created a live document.'
    }

    & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash $original -ExpectedBaseHash $expectedBase | Out-Null
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $newHash) 'Replacement bytes differ from the draft.'
    $beforeRepeat = (Get-Item -LiteralPath $live).LastWriteTimeUtc
    $repeat = & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash $newHash -ExpectedBaseHash $expectedBase
    Assert-That ($repeat.Status -eq 'Unchanged') 'Identical draft should report unchanged.'
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $newHash -and (Get-Item -LiteralPath $live).LastWriteTimeUtc -eq $beforeRepeat) 'Identical draft changed the document.'

    [IO.File]::Delete($live)
    [IO.File]::Delete((Join-Path $project '.specify/memory/.constitution-template.json'))
    [IO.Directory]::Delete((Split-Path -Parent $live))
    & $publisher -ProjectRoot $project -DraftPath $draft -ExpectedConstitutionHash 'absent' -ExpectedBaseHash $expectedBase | Out-Null
    Assert-That ((Get-FileHash -LiteralPath $live).Hash -eq $newHash) 'Published creation differs from the draft.'
    'OnyxKit deterministic constitution fixture checks passed.'
} finally {
    $tempRoot = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath([IO.Path]::GetTempPath()))
    if ((Split-Path ([IO.Path]::GetFullPath($scratch))) -eq $tempRoot -and (Split-Path -Leaf $scratch) -match '^onyxkit-test-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $scratch -Recurse -Force
    }
}

