#Requires -Version 7.0

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ProjectRoot
)

$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $ProjectRoot).FullName
$sourceRoot = Split-Path -Parent $PSScriptRoot

function Get-ProjectItem([string]$RelativePath, [switch]$File) {
    $path = [IO.Path]::GetFullPath((Join-Path $root $RelativePath))
    for ($current = $path; $current; $current = Split-Path -Path $current) {
        $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unsafe linked path for $RelativePath."
        }
        if ($item -and ($item.PSIsContainer -eq ($File -and $current -eq $path))) {
            throw "Unexpected file or directory at $RelativePath."
        }
    }

    Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
}

function New-ProjectDirectory([string]$Path) {
    if ([IO.Directory]::Exists($Path)) { return }

    New-ProjectDirectory (Split-Path -Parent $Path)
    New-Item -ItemType Directory -Path $Path | Out-Null
    $createdDirectories.Add($Path)
}

$requiredFiles = @(
    '.specify/integration.json',
    '.specify/scripts/powershell/resolve-template.ps1',
    '.specify/scripts/powershell/common.ps1',
    '.agents/skills/speckit-constitution/SKILL.md'
)
foreach ($relative in $requiredFiles) {
    if (-not (Get-ProjectItem $relative -File)) {
        throw "Missing prerequisite $relative. Initialise Spec Kit with the Codex integration and PowerShell scripts."
    }
}

$integration = Get-Content -LiteralPath (Join-Path $root $requiredFiles[0]) -Raw | ConvertFrom-Json
if ($integration.version -ne '1.5.2.dev0' -or
    $integration.installed_integrations -notcontains 'codex' -or
    $integration.integration_settings.codex.script -ne 'ps') {
    throw 'Unsupported setup in .specify/integration.json. Use Spec Kit 1.5.2.dev0 with the Codex integration and PowerShell scripts.'
}

$basePath = 'docs/constitution/constitution.md'
$skillRoot = '.agents/skills/onyxkit-constitution'
$assets = [ordered]@{
    $basePath = $basePath
    '.specify/templates/overrides/constitution-template.md' = $basePath
    "$skillRoot/SKILL.md" = "$skillRoot/SKILL.md"
    "$skillRoot/scripts/Publish-Constitution.ps1" = "$skillRoot/scripts/Publish-Constitution.ps1"
}

$lockKey = if ($IsWindows) { $root.ToUpperInvariant() } else { $root }
$lockName = 'OnyxKit-Setup-' + [Convert]::ToHexString(
    [Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($lockKey))
)
$mutex = [Threading.Mutex]::new($false, $lockName)
$acquired = $false
try {
    try {
        $acquired = $mutex.WaitOne([TimeSpan]::FromSeconds(5))
    } catch [Threading.AbandonedMutexException] {
        $acquired = $true
    }
    if (-not $acquired) { throw 'Another OnyxKit setup is in progress. Retry after it completes.' }

    $missing = [Collections.Generic.List[object]]::new()
    foreach ($entry in $assets.GetEnumerator()) {
        $relative = $entry.Key
        $source = Join-Path $sourceRoot $entry.Value
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
            throw "OnyxKit installation source is missing $($entry.Value)."
        }

        $sourceHash = (Get-FileHash -LiteralPath $source).Hash
        $existing = Get-ProjectItem $relative -File
        if ($existing) {
            if ((Get-FileHash -LiteralPath $existing.FullName).Hash -ne $sourceHash) {
                throw "Setup collision at $relative. Review the existing file before installing OnyxKit."
            }
        } else {
            $missing.Add(@{ Relative = $relative; Source = $source; Hash = $sourceHash })
        }
    }

    foreach ($kind in 'presets', 'extensions') {
        $layerRoot = Get-ProjectItem ".specify/$kind"
        if (-not $layerRoot) { continue }

        foreach ($layer in (Get-ChildItem -LiteralPath $layerRoot.FullName -Directory)) {
            $layerPath = ".specify/$kind/$($layer.Name)"
            if ($layer.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                Write-Warning "Review linked template layer $layerPath. The Onyx override has precedence."
                continue
            }

            $contribution = Get-ProjectItem "$layerPath/templates/constitution-template.md" -File
            if (-not $contribution -and $kind -eq 'presets') {
                $contribution = Get-ProjectItem "$layerPath/constitution-template.md" -File
            }
            if ($contribution) {
                Write-Warning "The Onyx override takes precedence over the constitution template in $layerPath."
            } elseif ($kind -eq 'presets' -and (Get-ProjectItem "$layerPath/preset.yml" -File)) {
                Write-Warning "Review any manifest-defined constitution template in $layerPath. The Onyx override has precedence."
            }
        }
    }

    $createdFiles = [Collections.Generic.List[object]]::new()
    $createdDirectories = [Collections.Generic.List[string]]::new()
    try {
        foreach ($asset in $missing) {
            $existing = Get-ProjectItem $asset.Relative -File
            if ($existing) { throw "Setup collision at $($asset.Relative). Retry after reviewing the intervening change." }

            $target = Join-Path $root $asset.Relative
            $directory = Split-Path -Parent $target
            New-ProjectDirectory $directory
            $temporary = Join-Path $directory ('.onyxkit-' + [guid]::NewGuid().ToString('N') + '.tmp')
            try {
                [IO.File]::Copy($asset.Source, $temporary)
                if ((Get-FileHash -LiteralPath $temporary).Hash -ne $asset.Hash) {
                    throw "Installation source changed for $($asset.Relative)."
                }
                [IO.File]::Move($temporary, $target)
                $createdFiles.Add(@{ Path = $target; Hash = $asset.Hash; Relative = $asset.Relative })
            } finally {
                [IO.File]::Delete($temporary)
            }
        }
    } catch {
        $failure = $_
        for ($index = $createdFiles.Count - 1; $index -ge 0; $index--) {
            $created = $createdFiles[$index]
            try {
                $item = Get-ProjectItem $created.Relative -File
                if ($item -and (Get-FileHash -LiteralPath $item.FullName).Hash -eq $created.Hash) {
                    [IO.File]::Delete($created.Path)
                }
            } catch {
                Write-Warning "Review $($created.Relative). Setup could not roll back this file."
            }
        }
        for ($index = $createdDirectories.Count - 1; $index -ge 0; $index--) {
            $directory = $createdDirectories[$index]
            try {
                if ([IO.Directory]::Exists($directory) -and -not (Get-ChildItem -LiteralPath $directory -Force | Select-Object -First 1)) {
                    [IO.Directory]::Delete($directory)
                }
            } catch {
                Write-Warning "Setup could not remove an empty installation directory."
            }
        }
        throw $failure
    }

    if ($createdFiles.Count -eq 0) {
        'OnyxKit constitution assets are already installed.'
    } else {
        'OnyxKit constitution assets installed. Open Codex at the project root and enter onyx.constitution.'
    }
} finally {
    if ($acquired) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}

