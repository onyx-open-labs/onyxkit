#Requires -Version 7.0

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ProjectRoot,

    [Parameter(Mandatory)]
    [string]$DraftPath,

    [Parameter(Mandatory)]
    [ValidatePattern('^(absent|[a-fA-F0-9]{64})$')]
    [string]$ExpectedConstitutionHash,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-fA-F0-9]{64}$')]
    [string]$ExpectedBaseHash
)

$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $ProjectRoot).FullName
$relativeTarget = '.specify/memory/constitution.md'

function Get-RegularProjectFile([string]$RelativePath) {
    $path = [IO.Path]::GetFullPath((Join-Path $root $RelativePath))
    for ($current = $path; $current; $current = Split-Path -Path $current) {
        $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
        if ($item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            ($item.PSIsContainer -eq ($current -eq $path)))) {
            throw "Unsafe publication path for $RelativePath."
        }
    }

    $path
}

function Assert-Base {
    foreach ($relative in 'docs/constitution/constitution.md', '.specify/templates/overrides/constitution-template.md') {
        $path = Get-RegularProjectFile $relative
        if (-not [IO.File]::Exists($path) -or (Get-FileHash -LiteralPath $path).Hash -ne $ExpectedBaseHash) {
            throw "Onyx base changed or is unavailable at $relative. Resolve the template again before publishing."
        }
    }
}

function Get-CurrentHash {
    $path = Get-RegularProjectFile $relativeTarget
    if ([IO.File]::Exists($path)) {
        (Get-FileHash -LiteralPath $path).Hash
    } else {
        'absent'
    }
}

function Stop-Publication([Exception]$Failure, [string]$Stage) {
    $cause = $Failure.GetBaseException()

    # Windows wraps native access and sharing errors in HRESULTs.
    if ($cause -is [UnauthorizedAccessException] -or $cause.HResult -eq 0x80070005) {
        throw "[AccessDenied] Could not $Stage for $relativeTarget. Check file and directory permissions before retrying."
    }
    if ($cause.HResult -in 0x80070020, 0x80070021) {
        throw "[SharingViolation] Could not $Stage for $relativeTarget. Close applications holding the file and retry from a fresh snapshot."
    }
    throw "[PublicationIO] Could not $Stage for $relativeTarget. Check the target directory and storage, then inspect the current document before retrying."
}

$target = Get-RegularProjectFile $relativeTarget
$directory = Split-Path -Parent $target

$draft = Get-Item -LiteralPath $DraftPath -Force
if ($draft.PSIsContainer -or ($draft.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Publish requires a regular draft file.'
}
$draftBytes = [IO.File]::ReadAllBytes($draft.FullName)
if ([string]::IsNullOrWhiteSpace([Text.UTF8Encoding]::new($false, $true).GetString($draftBytes))) {
    throw 'Publish requires a nonempty UTF-8 draft.'
}
$draftHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($draftBytes))

# Serialize publishers that target the same project. A final snapshot check
# also catches intervening edits made outside this publisher before the write.
$lockKey = if ($IsWindows) { $target.ToUpperInvariant() } else { $target }
$lockName = 'OnyxKit-Constitution-' + [Convert]::ToHexString(
    [Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($lockKey))
)
$mutex = [Threading.Mutex]::new($false, $lockName)
$acquired = $false
$temporary = $null
$createdDirectory = $false
$published = $false
try {
    try {
        $acquired = $mutex.WaitOne([TimeSpan]::FromSeconds(5))
    } catch [Threading.AbandonedMutexException] {
        $acquired = $true
    }
    if (-not $acquired) { throw 'Another OnyxKit publication is in progress. Rerun from a fresh snapshot.' }

    Assert-Base
    $currentHash = Get-CurrentHash
    if ($currentHash -ne $ExpectedConstitutionHash) {
        throw 'The constitution changed after the draft was prepared. Review the intervening edit and rerun.'
    }

    if ($currentHash -eq $draftHash) {
        return [pscustomobject]@{ Status = 'Unchanged'; Path = $relativeTarget }
    }

    try {
        if (-not [IO.Directory]::Exists($directory)) {
            New-Item -ItemType Directory -Path $directory | Out-Null
            $createdDirectory = $true
        }
        $temporary = Join-Path $directory ('.onyxkit-' + [guid]::NewGuid().ToString('N') + '.tmp')
        [IO.File]::WriteAllBytes($temporary, $draftBytes)
    } catch {
        Stop-Publication $_.Exception 'stage the draft'
    }
    Assert-Base
    if ((Get-CurrentHash) -ne $ExpectedConstitutionHash) {
        throw 'The constitution changed before publication. Review the intervening edit and rerun.'
    }

    try {
        if ($currentHash -eq 'absent') {
            [IO.File]::Move($temporary, $target)
            $status = 'Created'
        } else {
            [IO.File]::Replace($temporary, $target, [NullString]::Value)
            $status = 'Amended'
        }
        $published = $true
    } catch {
        Stop-Publication $_.Exception 'publish the draft'
    }

    [pscustomobject]@{ Status = $status; Path = $relativeTarget }
} finally {
    try {
        if ($temporary) { [IO.File]::Delete($temporary) }
        if ($createdDirectory -and -not $published -and
            -not (Get-ChildItem -LiteralPath $directory -Force | Select-Object -First 1)) {
            [IO.Directory]::Delete($directory)
        }
    } catch {
        Write-Warning "[PublicationCleanup] Could not clean up temporary publication files under .specify/memory."
    } finally {
        if ($acquired) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
}

