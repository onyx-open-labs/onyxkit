<#
.SYNOPSIS
Initialises or updates OnyxKit in the current Git repository.
.DESCRIPTION
Install shared Onyx and OnyxKit skills, Companion, standards, and the Onyx
constitution from one OnyxKit revision. Standard Spec Kit assets are managed
by Spec Kit initialization.
Run without action switches to choose Initialise, Update or Cancel.
Set GH_TOKEN in the environment when the source repository requires authentication.
.PARAMETER Init
Initialise the repository without prompting.
.PARAMETER Update
Refresh a repository that already has valid OnyxKit installation state.
.EXAMPLE
.\Start-OnyxKitBootstrapper.ps1 -Init
.EXAMPLE
.\Start-OnyxKitBootstrapper.ps1 -Update -EnableLogging
.PARAMETER EnableLogging
Appends console interactions to Start-OnyxKitBootstrapper.log. Logs are
written beside the script or, when the script is in the target, in the
OnyxKit-Bootstrapper-logs directory under TEMP.
Disabled by default. Do not enter secrets in free text when recording is enabled.
.PARAMETER EnableTextLogging
Appends human-readable console interactions to Start-OnyxKitBootstrapper.txt.log.
Independent of EnableLogging; disabled by default. Do not enter secrets while recording.
#>
#requires -Version 5.1
[CmdletBinding()]
param([switch]$Init, [switch]$Update, [switch]$EnableLogging, [switch]$EnableTextLogging)

$ErrorActionPreference = 'Stop'

# Logging and welcome adapted from Onyx Open Labs solution-bootstrapper-cli (MIT).
$sourceRepository = 'onyx-open-labs/onyxkit'
$manifestRelativePath = '.onyxkit/installation.json'
$payloadDirectories = [ordered]@{
    '.agents/skills/onyx-conventional-commits' = 'SKILL.md'
    '.agents/skills/onyx-docs-maintenance' = 'SKILL.md'
    '.agents/skills/onyx-semantic-versioning' = 'SKILL.md'
    '.agents/skills/onyx-standards' = 'SKILL.md'
    '.agents/skills/onyxkit-build' = 'SKILL.md'
    '.agents/skills/onyxkit-constitution' = 'SKILL.md'
    '.agents/skills/onyxkit-usage-reporting' = 'SKILL.md'
    '.specify/extensions/companion' = 'extension.yml'
    'docs/standards' = 'README.md'
}
$companionSkillRoot = '.agents/skills/speckit-companion-'
$payloadFiles = @('docs/constitution/constitution.md')

function New-ConsoleLogState {
    param([bool]$Enabled, [string]$Directory, [switch]$Text)
    # Disabled runs do not resolve a path, create an identity or touch storage.
    if (-not $Enabled) { return @{ status = 'Disabled' } }
    return @{
        status = 'Active'
        sessionId = [Guid]::NewGuid().ToString()
        sequence = 0
        warningEmitted = $false
        text = [bool]$Text
        path = if ($Directory) {
            [IO.Path]::Combine($Directory, $(if ($Text) { 'Start-OnyxKitBootstrapper.txt.log' } else { 'Start-OnyxKitBootstrapper.log' }))
        }
    }
}

function ConvertTo-ConsoleLogJson {
    param($Record)
    ConvertTo-Json -InputObject $Record -Depth 4 -Compress -ErrorAction Stop
}

function Open-ConsoleLogStream {
    param([string]$Path)
    if (-not $Path) { throw 'No log location outside the target is available.' }
    $directory = Split-Path -LiteralPath $Path
    if ((Get-PathKind $directory) -eq 'Missing') {
        Assert-DirectoryChain (Split-Path -LiteralPath $directory)
        $null = [IO.Directory]::CreateDirectory($directory)
    }
    Assert-DirectoryChain $directory
    if ((Get-PathKind $Path) -notin @('Missing', 'File')) { throw 'The log path is not a regular file.' }
    [IO.File]::Open($Path, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::Read)
}

function Flush-ConsoleLogStream {
    param($Stream)
    $Stream.Flush()
}

function Close-ConsoleLogStream {
    param($Stream)
    $Stream.Dispose()
}

function Add-ConsoleLogLine {
    param([string]$Path, [string]$Json)
    $stream = $null
    try {
        $stream = Open-ConsoleLogStream -Path $Path
        $separator = ''
        if ($stream.Length -gt 0) {
            $null = $stream.Seek(-1, [IO.SeekOrigin]::End)
            if ($stream.ReadByte() -ne 10) { $separator = "`r`n" }
        }
        $null = $stream.Seek(0, [IO.SeekOrigin]::End)
        $encoding = New-Object System.Text.UTF8Encoding($false)
        $bytes = $encoding.GetBytes($separator + $Json + "`r`n")
        $stream.Write($bytes, 0, $bytes.Length)
        Flush-ConsoleLogStream -Stream $stream
    }
    finally {
        if ($null -ne $stream) { Close-ConsoleLogStream -Stream $stream }
    }
}

function Write-ConsoleLogRecord {
    param(
        [hashtable[]]$State,
        [string]$EventName,
        [string]$Type = 'session',
        [AllowEmptyString()][string]$Content = '',
        [string]$Stream = 'output',
        [string]$Level = 'Information',
        [string]$Reason,
        [switch]$Sensitive,
        [string]$Outcome
    )
    # Each destination owns its failure latch so a failed file cannot stop the other.
    $arguments = @{} + $PSBoundParameters
    foreach ($destination in $State) {
        $arguments.State = $destination
        Write-SingleConsoleLogRecord @arguments
    }
}

function Write-SingleConsoleLogRecord {
    param(
        [hashtable]$State,
        [string]$EventName,
        [string]$Type = 'session',
        [AllowEmptyString()][string]$Content = '',
        [string]$Stream = 'output',
        [string]$Level = 'Information',
        [string]$Reason,
        [switch]$Sensitive,
        [string]$Outcome
    )
    if ($State.status -ne 'Active') { return }
    # This boundary deliberately handles all logging failures without failing the app.
    try {
        $State.sequence++
        $eventMessage = switch ($EventName) {
            'bootstrapper.session.started' { 'Console logging session started.' }
            'bootstrapper.session.completed' { 'Console logging session completed.' }
            'bootstrapper.console.input' { 'Console input submitted.' }
            'bootstrapper.input.failed' { 'Unable to read an OnyxKit action.' }
            'bootstrapper.operation.failed' { 'Unable to complete the OnyxKit action.' }
            'bootstrapper.source.resolve.failed' { 'Unable to resolve the OnyxKit source branch.' }
            default { 'Console output displayed.' }
        }
        $record = [ordered]@{
            'schema.version' = 1
            timestamp = [DateTime]::UtcNow.ToString('o')
            level = $Level
            message = $eventMessage
            'event.name' = $EventName
            'service.name' = 'onyxkit-bootstrapper'
            environment = 'local'
            'session.id' = $State.sessionId
            sequence = $State.sequence
            type = $Type
        }
        if ($Type -in @('input', 'output')) {
            $record.content = if ($Sensitive) { '[REDACTED]' } else { $Content }
            $record.redacted = [bool]$Sensitive
            if ($Type -eq 'output') { $record.stream = $Stream }
        }
        if ($Reason -in @('input.redirected', 'host.unsupported', 'input.closed', 'input.read.failed')) {
            $record.reason = $Reason
        }
        if ($Outcome -in @('completed', 'cancelled', 'failed')) { $record.outcome = $Outcome }
        if ($State.text) {
            $label = switch ($Level) {
                'Information' { 'INFO' }
                'Warning' { 'WARN' }
                default { $Level.ToUpperInvariant() }
            }
            $textMessage = switch ($EventName) {
                'bootstrapper.session.started' { 'OnyxKit Bootstrapper started.' }
                'bootstrapper.session.completed' { 'OnyxKit Bootstrapper completed.' }
                'bootstrapper.input.failed' { $eventMessage }
                'bootstrapper.operation.failed' { $eventMessage }
                default {
                    if ($Type -in @('input', 'output')) { $record.content }
                    else { $eventMessage }
                }
            }
            if ($Type -eq 'input') { $textMessage = 'Input: ' + $textMessage }
            # Prefix every physical line to keep multiline input readable and labelled.
            $prefix = [DateTime]::Parse($record.timestamp, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().ToString("HH':'mm':'ss zzz", [Globalization.CultureInfo]::InvariantCulture) + ' ' + $label + ' '
            $line = (($textMessage -split '\r\n|\n|\r' | ForEach-Object { $prefix + $_ }) -join "`r`n")
        }
        else { $line = ConvertTo-ConsoleLogJson -Record $record }
        Add-ConsoleLogLine -Path $State.path -Json $line
        if ($EventName -eq 'bootstrapper.session.completed') { $State.status = 'Completed' }
    }
    catch {
        $State.status = 'Faulted'
        $State.warningEmitted = $true
        # Independent of the failed serializer, recording path and WarningPreference.
        $warning = '{"timestamp":"' + [DateTime]::UtcNow.ToString('o') +
            '","level":"Warning","message":"Console logging is unavailable or incomplete for this run. Check access and free space beside the script before enabling logging again.",' +
            '"event.name":"bootstrapper.logging.failed","service.name":"onyxkit-bootstrapper","environment":"local","session.id":"' +
            $State.sessionId + '"}'
        [Console]::Error.WriteLine($warning)
    }
}

function Write-BootstrapperOutput {
    param([AllowEmptyString()][string]$Content)
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.output' -Type 'output' -Content $Content
    Write-Output $Content
}

function Stop-Bootstrapper {
    param([string]$Message, [string]$EventName, [string]$Reason)

    $diagnostic = [ordered]@{
        timestamp = [DateTime]::UtcNow.ToString('o')
        level = 'Error'
        message = $Message
        'event.name' = $EventName
        'service.name' = 'onyxkit-bootstrapper'
        environment = 'local'
    }
    if ($Reason) { $diagnostic.reason = $Reason }
    $diagnosticJson = $diagnostic | ConvertTo-Json -Compress
    Write-ConsoleLogRecord -State $logState -EventName $EventName -Type 'output' -Stream 'stderr' -Level 'Error' -Reason $Reason -Content $diagnosticJson
    [Console]::Error.WriteLine($diagnosticJson)
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.output' -Type 'output' -Stream 'stderr' -Level 'Error' -Content $Message
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.completed' -Outcome 'failed'
    # Terminate this script without terminating the calling PowerShell process.
    throw $Message
}

function Stop-Operation {
    param([string]$Message)
    $errorDetail = [InvalidOperationException]::new($Message)
    $errorDetail.Data['OnyxKitSafeMessage'] = $true
    throw $errorDetail
}

function Get-PathKind {
    param([string]$Path)
    try { $attributes = [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { return 'Missing' }
    catch [IO.DirectoryNotFoundException] { return 'Missing' }
    if ($attributes -band [IO.FileAttributes]::ReparsePoint) { return 'Link' }
    if ($attributes -band [IO.FileAttributes]::Directory) { return 'Directory' }
    return 'File'
}

function Test-SafeRelativePath {
    param([string]$RelativePath)
    foreach ($part in $RelativePath.Split('/')) {
        if ($part -in @('', '.', '..', '.git') -or $part -match '[\\:*?"<>|\x00-\x1f]|[ .]$' -or
            $part -match '^(CON|PRN|AUX|NUL|COM[1-9\u00b9\u00b2\u00b3]|LPT[1-9\u00b9\u00b2\u00b3])(?:\.|$)') {
            return $false
        }
    }
    return $true
}

function Get-DestinationKind {
    param([string]$Root, [string]$RelativePath)
    $segments = $RelativePath.Split('/')
    $currentPath = $Root
    for ($i = 0; $i -lt $segments.Count; $i++) {
        $currentPath = Join-Path $currentPath $segments[$i]
        $kind = Get-PathKind $currentPath
        if ($kind -eq 'Link') { Stop-Operation "Destination '$RelativePath' crosses a link or reparse point. Move the link before retrying." }
        if ($i -eq $segments.Count - 1 -or $kind -eq 'Missing') { return $kind }
        if ($kind -ne 'Directory') { return 'Blocked' }
    }
}

function Assert-DirectoryChain {
    param([string]$Path)
    $directory = [IO.DirectoryInfo]::new($Path)
    while ($null -ne $directory) {
        if ((Get-PathKind $directory.FullName) -ne 'Directory') {
            Stop-Operation 'A required directory is unavailable or crosses a link or reparse point. Use a regular filesystem directory.'
        }
        $directory = $directory.Parent
    }
}

function Get-TargetRoot {
    $location = Get-Location
    $git = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($location.Provider.Name -ne 'FileSystem' -or -not $git) {
        Stop-Operation 'Run from an existing Git working tree with Git available on PATH.'
    }
    Assert-DirectoryChain $location.ProviderPath
    # Git emits repository paths as UTF-8 regardless of the console code page.
    $start = [Diagnostics.ProcessStartInfo]::new($git.Source, 'rev-parse --show-toplevel')
    $start.WorkingDirectory = $location.ProviderPath
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = [Text.Encoding]::UTF8
    $process = $null
    try {
        $process = [Diagnostics.Process]::Start($start)
        $output = $process.StandardOutput.ReadToEndAsync()
        $null = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(15000)) {
            $process.Kill()
            Stop-Operation 'Git took too long to resolve the working tree. Check Git and the repository filesystem before retrying.'
        }
        $root = $output.GetAwaiter().GetResult().TrimEnd("`r", "`n")
        if ($process.ExitCode -ne 0 -or -not $root) {
            Stop-Operation 'Run from an existing Git working tree and check Git trusts the repository.'
        }
    }
    catch {
        if ($_.Exception.Data['OnyxKitSafeMessage']) { throw }
        Stop-Operation 'Run from an existing Git working tree and check Git trusts the repository.'
    }
    finally { if ($process) { $process.Dispose() } }
    $root = [IO.Path]::GetFullPath($root)
    Assert-DirectoryChain $root
    return $root
}

function Test-PathInsideRoot {
    param([string]$Path, [string]$Root)
    $prefix = $Root.TrimEnd('\', '/') + '\'
    return ($Path.TrimEnd('\', '/') + '\').StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)
}

function Get-LogDirectory {
    try { $root = Get-TargetRoot }
    catch { return $PSScriptRoot }
    if (-not (Test-PathInsideRoot $PSScriptRoot $root)) { return $PSScriptRoot }
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    if (-not (Test-PathInsideRoot $tempRoot $root)) { return (Join-Path $tempRoot 'OnyxKit-Bootstrapper-logs') }
    return $null
}

function Invoke-SourceRequest {
    param([string]$Uri, [int]$TimeoutSeconds, [string]$OutputPath)
    $headers = @{ Accept = 'application/vnd.github+json' }
    if ($env:GH_TOKEN) { $headers.Authorization = "Bearer $env:GH_TOKEN" }
    $options = @{ Uri = $Uri; Headers = $headers; UseBasicParsing = $true; TimeoutSec = $TimeoutSeconds }
    if ($OutputPath) {
        Invoke-WebRequest @options -OutFile $OutputPath
        return
    }
    Invoke-RestMethod @options
}

function Resolve-SourceRevision {
    foreach ($branch in @('main', 'develop')) {
        try {
            $revision = Invoke-SourceRequest -Uri "https://api.github.com/repos/$sourceRepository/commits/$branch" -TimeoutSeconds 20
            if ($revision.sha -cmatch '^[0-9a-f]{40}$') {
                return [pscustomobject]@{ Branch = $branch; Sha = [string]$revision.sha }
            }
        }
        catch {
            # Branch resolution is the only operation that permits fallback.
            Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.source.resolve.failed' -Level 'Warning'
        }
    }
    Stop-Operation "Unable to resolve main or develop for $sourceRepository. Check network access and, for private access, supply a GitHub read token through GH_TOKEN."
}

function Test-ManagedPath {
    param([string]$Path)
    if ($Path -cin $payloadFiles) { return $true }
    foreach ($directory in $payloadDirectories.Keys) {
        if ($Path.StartsWith("$directory/", [StringComparison]::Ordinal)) { return $true }
    }
    return $Path.StartsWith($companionSkillRoot, [StringComparison]::Ordinal) -and
        $Path.IndexOf('/', $companionSkillRoot.Length) -gt $companionSkillRoot.Length
}

function Get-FileSha {
    param([string]$Path)
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Get-StagedPayload {
    param($Revision, [string]$Workspace)
    $archivePath = Join-Path $Workspace 'source.zip'
    try {
        Invoke-SourceRequest -Uri "https://api.github.com/repos/$sourceRepository/zipball/$($Revision.Sha)" -TimeoutSeconds 90 -OutputPath $archivePath
    }
    catch { Stop-Operation "Unable to retrieve the OnyxKit archive for $($Revision.Branch) at $($Revision.Sha). Check GitHub access and retry." }

    $sourceRoot = Join-Path $Workspace 'payload'
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $files = @{}
    $wrapper = $null
    try {
        Add-Type -AssemblyName System.IO.Compression
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive = [IO.Compression.ZipFile]::OpenRead($archivePath)
        try {
            foreach ($entry in $archive.Entries) {
                $archiveName = $entry.FullName
                $isDirectory = $archiveName.EndsWith('/')
                $name = if ($isDirectory) { $archiveName.Substring(0, $archiveName.Length - 1) } else { $archiveName }
                if (-not (Test-SafeRelativePath $name) -or -not $seen.Add($name)) {
                    Stop-Operation 'The pinned OnyxKit archive contains an unsafe or duplicate path. Check the source revision.'
                }
                # Unix file type is in the high word. DOS attributes are in the low word.
                $unixType = ($entry.ExternalAttributes -shr 16) -band 0xf000
                if ($unixType -notin @(0, 0x4000, 0x8000) -or ($entry.ExternalAttributes -band 0x400)) {
                    Stop-Operation 'The pinned OnyxKit archive contains a link or special file. Check the source revision.'
                }
                $parts = $name.Split('/', 2)
                if (-not $wrapper) { $wrapper = $parts[0] }
                if ($wrapper -cne $parts[0] -or ($parts.Count -eq 1 -and -not $isDirectory)) {
                    Stop-Operation 'The pinned OnyxKit archive has an invalid root. Check the source revision.'
                }
                if ($isDirectory -or -not (Test-ManagedPath $parts[1])) { continue }
                $relative = $parts[1]
                $stagedPath = Join-Path $sourceRoot $relative
                $null = [IO.Directory]::CreateDirectory((Split-Path -LiteralPath $stagedPath))
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $stagedPath)
                $files[$relative] = [pscustomobject]@{ Path = $stagedPath; Hash = Get-FileSha $stagedPath }
            }
        }
        finally { $archive.Dispose() }
    }
    catch {
        if ($_.Exception.Data['OnyxKitSafeMessage']) { throw }
        Stop-Operation 'Unable to validate and stage the pinned OnyxKit archive. Check the source revision, temporary storage access and free space.'
    }

    $missing = @(
        foreach ($file in $payloadFiles) {
            if (-not $files.ContainsKey($file)) { $file }
        }
        foreach ($directory in $payloadDirectories.Keys) {
            $entryPoint = "$directory/$($payloadDirectories[$directory])"
            if ($entryPoint -cnotin $files.Keys) { $entryPoint }
        }
        $companionSkills = @($files.Keys -clike "$companionSkillRoot*" | ForEach-Object {
            $_.Substring(0, $_.IndexOf('/', $companionSkillRoot.Length))
        } | Sort-Object -Unique)
        if ($companionSkills.Count -eq 0) { "$companionSkillRoot*/SKILL.md" }
        foreach ($directory in $companionSkills) {
            $entryPoint = "$directory/SKILL.md"
            if ($entryPoint -cnotin $files.Keys) { $entryPoint }
        }
    )
    if ($missing.Count -gt 0) {
        Stop-Operation "The pinned OnyxKit archive for $($Revision.Branch) at $($Revision.Sha) is missing required payload paths: $($missing -join ', '). Publish the complete payload to the resolved branch before retrying."
    }
    return $files
}

function Read-InstallationState {
    param([string]$Root, [string]$Kind, [string]$Action)
    if ($Kind -eq 'Missing') {
        if ($Action -eq 'Update') { Stop-Operation 'OnyxKit initialisation is required. Run with -Init first.' }
        return @{ Files = @{}; Hash = $null }
    }
    if ($Kind -eq 'File') {
        try {
            $path = Join-Path $Root $manifestRelativePath
            $bytes = [IO.File]::ReadAllBytes($path)
            $content = [Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xfeff) | ConvertFrom-Json
            if ($content.schemaVersion -isnot [int] -or $content.schemaVersion -ne 1 -or
                $content.repository -cne $sourceRepository -or $content.branch -cnotin @('main', 'develop') -or
                $content.commitSha -cnotmatch '^[0-9a-f]{40}$' -or $content.files -isnot [pscustomobject]) {
                throw 'Invalid state.'
            }
            $baselines = @{}
            foreach ($entry in $content.files.PSObject.Properties) {
                if (-not (Test-SafeRelativePath $entry.Name) -or
                    $entry.Value -isnot [string] -or $entry.Value -notmatch '^[0-9a-f]{64}$') { throw 'Invalid file baseline.' }
                # Older records included project and Spec Kit files. Retire their baselines without touching the files.
                if (-not (Test-ManagedPath $entry.Name)) { continue }
                $baselines.Add($entry.Name, $entry.Value)
            }
            $sha = [Security.Cryptography.SHA256]::Create()
            try { $hash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '') } finally { $sha.Dispose() }
            return @{ Files = $baselines; Hash = $hash }
        }
        catch {
            # An invalid record cannot vouch for any installed file or be overwritten.
        }
    }
    return @{ Files = @{}; Hash = $null; Invalid = $true }
}

function New-ChangePlan {
    param([string]$Root, [hashtable]$Payload, [hashtable]$Prior)
    $conflicts = [Collections.Generic.List[string]]::new()
    $changes = [Collections.Generic.List[object]]::new()
    $baselines = @{} + $Prior
    foreach ($relative in ($Payload.Keys | Sort-Object)) {
        $staged = $Payload[$relative]
        $kind = Get-DestinationKind $Root $relative
        $currentHash = if ($kind -eq 'File') { Get-FileSha (Join-Path $Root $relative) } else { $null }
        $isUnchanged = $kind -eq 'File' -and $Prior.ContainsKey($relative) -and $currentHash -eq $Prior[$relative]
        $isNew = $kind -eq 'Missing' -and -not $Prior.ContainsKey($relative)
        if (-not ($isUnchanged -or $isNew)) {
            $conflicts.Add($relative)
            continue
        }
        $baselines[$relative] = $staged.Hash
        if ($currentHash -ne $staged.Hash) {
            $changes.Add([pscustomobject]@{ Relative = $relative; Source = $staged.Path; Before = $currentHash; Backup = $null })
        }
    }
    return @{ Conflicts = $conflicts; Changes = $changes; Baselines = $baselines }
}

function New-ManifestChange {
    param([string]$Workspace, $Revision, [hashtable]$Baselines, [string]$PriorHash)
    $files = [ordered]@{}
    foreach ($relative in ($Baselines.Keys | Sort-Object)) { $files[$relative] = $Baselines[$relative] }
    $record = [ordered]@{
        schemaVersion = 1
        repository = $sourceRepository
        branch = $Revision.Branch
        commitSha = $Revision.Sha
        files = $files
    }
    $path = Join-Path $Workspace 'installation.json'
    [IO.File]::WriteAllText($path, ($record | ConvertTo-Json -Depth 4), [Text.UTF8Encoding]::new($false))
    if ((Get-FileSha $path) -ne $PriorHash) {
        return [pscustomobject]@{ Relative = $manifestRelativePath; Source = $path; Before = $PriorHash; Backup = $null }
    }
}

function Publish-PreparedFile {
    param([string]$Temporary, [string]$Destination, [bool]$Replace)
    if ($Replace) { [IO.File]::Replace($Temporary, $Destination, [NullString]::Value) }
    else { [IO.File]::Move($Temporary, $Destination) }
}

function New-TargetDirectories {
    param([string]$Root, [string]$Relative, $Created)
    $current = $Root
    $parts = $Relative.Split('/')
    for ($i = 0; $i -lt ($parts.Count - 1); $i++) {
        $current = Join-Path $current $parts[$i]
        $kind = Get-PathKind $current
        if ($kind -eq 'Missing') {
            $null = [IO.Directory]::CreateDirectory($current)
            $Created.Add($current)
        }
        elseif ($kind -ne 'Directory') { throw 'Parent directory changed after preflight.' }
    }
}

function Assert-UnchangedDestination {
    param([string]$Root, $Change)
    $kind = Get-DestinationKind $Root $Change.Relative
    if ($Change.Before) {
        if ($kind -eq 'File' -and (Get-FileSha (Join-Path $Root $Change.Relative)) -eq $Change.Before) { return }
    }
    elseif ($kind -eq 'Missing') { return }
    throw 'Destination changed after preflight.'
}

function New-SiblingCopy {
    param([string]$Source, [string]$Destination, [string]$Suffix, $TemporaryFiles)
    $temporary = Join-Path (Split-Path -LiteralPath $Destination) ('.onyxkit-' + [guid]::NewGuid().ToString('N') + $Suffix)
    $TemporaryFiles.Add($temporary)
    [IO.File]::Copy($Source, $temporary)
    return $temporary
}

function Invoke-FileTransaction {
    param([string]$Root, $Changes, $Workspace)
    $createdDirectories = [Collections.Generic.List[string]]::new()
    $temporaryFiles = [Collections.Generic.List[string]]::new()
    $applied = [Collections.Generic.List[object]]::new()
    $recovery = [Collections.Generic.List[string]]::new()
    $failed = $null
    try {
        $number = 0
        foreach ($change in $Changes) {
            $failed = $change.Relative
            Assert-UnchangedDestination $Root $change
            if ($change.Before) {
                $change.Backup = Join-Path $Workspace.Path "backup-$number"
                [IO.File]::Copy((Join-Path $Root $change.Relative), $change.Backup)
                if ((Get-FileSha $change.Backup) -ne $change.Before) { throw 'Backup changed during preflight.' }
                $number++
            }
        }
        foreach ($change in $Changes) {
            $failed = $change.Relative
            $destination = Join-Path $Root $change.Relative
            Assert-UnchangedDestination $Root $change
            New-TargetDirectories $Root $change.Relative $createdDirectories
            $temporary = New-SiblingCopy $change.Source $destination '.incoming' $temporaryFiles
            Assert-UnchangedDestination $Root $change
            $applied.Add($change)
            Publish-PreparedFile $temporary $destination ([bool]$change.Before)
        }
    }
    catch {
        for ($i = $applied.Count - 1; $i -ge 0; $i--) {
            $change = $applied[$i]
            $destination = Join-Path $Root $change.Relative
            try {
                $kind = Get-DestinationKind $Root $change.Relative
                $currentHash = if ($kind -eq 'File') { Get-FileSha $destination }
                if (($kind -eq 'Missing' -and -not $change.Before) -or ($kind -eq 'File' -and $currentHash -eq $change.Before)) { continue }
                if ($kind -ne 'Missing' -and ($kind -ne 'File' -or $currentHash -ne (Get-FileSha $change.Source))) {
                    throw 'Destination changed after publication.'
                }
                if ($change.Backup) {
                    $restore = New-SiblingCopy $change.Backup $destination '.restore' $temporaryFiles
                    Publish-PreparedFile $restore $destination ($kind -eq 'File')
                }
                else { [IO.File]::Delete($destination) }
            }
            catch {
                if ($change.Backup) {
                    $recovery.Add("Restore '$destination' from '$($change.Backup)' after reviewing local changes.")
                }
                else { $recovery.Add("Review and remove '$destination' if it is the file created by this run.") }
            }
        }
        # Temporary siblings must go before removing directories created by this operation.
        foreach ($temporary in $temporaryFiles) {
            try { [IO.File]::Delete($temporary) }
            catch { $recovery.Add("Review and remove temporary file '$temporary'.") }
        }
        for ($i = $createdDirectories.Count - 1; $i -ge 0; $i--) {
            $directory = $createdDirectories[$i]
            try { [IO.Directory]::Delete($directory, $false) }
            catch { $recovery.Add("Review and remove directory '$directory' if empty.") }
        }
        if ($recovery.Count -gt 0) {
            $Workspace.Keep = $true
            Stop-Operation "Write failed at '$failed'. Rollback requires recovery. $($recovery -join ' ') Backups are in '$($Workspace.Path)'."
        }
        Stop-Operation "Write failed at '$failed'. Changes from this run were rolled back. Check permissions, available space and file locks before retrying."
    }
}

function Get-InteractiveChoice {
    if ($Host.Name -notin @('ConsoleHost', 'Visual Studio Code Host')) {
        Stop-Operation 'This host cannot read an interactive action. Supply -Init or -Update.'
    }
    if ($Host.Name -eq 'ConsoleHost' -and [Console]::IsInputRedirected) {
        Stop-Operation 'Input is redirected. Supply -Init or -Update.'
    }
    try { Read-Host -ErrorAction Stop }
    catch { Stop-Operation 'Unable to read the action. Run interactively or supply -Init or -Update.' }
}

function Invoke-OnyxKitAction {
    param([string]$Action)
    $root = Get-TargetRoot
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $rootHash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($root.ToUpperInvariant()))).Replace('-', '')
    }
    finally { $sha.Dispose() }
    $mutex = [Threading.Mutex]::new($false, "OnyxKit-$rootHash")
    $acquired = $false
    $workspace = $null
    try {
        try { $acquired = $mutex.WaitOne(0) }
        catch [Threading.AbandonedMutexException] { $acquired = $true }
        if (-not $acquired) { Stop-Operation 'Another OnyxKit operation is running in this repository. Wait for it to finish and retry.' }
        $state = Read-InstallationState $root (Get-DestinationKind $root $manifestRelativePath) $Action
        $revision = Resolve-SourceRevision
        $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
        Assert-DirectoryChain $tempRoot
        if (Test-PathInsideRoot $tempRoot $root) {
            Stop-Operation 'The temporary directory is inside the target. Set TEMP to a writable directory outside the repository and retry.'
        }
        $workspace = @{ Path = Join-Path $tempRoot ('onyxkit-' + [guid]::NewGuid().ToString('N')); Keep = $false }
        $null = [IO.Directory]::CreateDirectory($workspace.Path)
        $payload = Get-StagedPayload $revision $workspace.Path
        $plan = New-ChangePlan $root $payload $state.Files
        foreach ($conflict in $plan.Conflicts) { Write-BootstrapperOutput "Conflict: $conflict (preserved)" }
        if ($state.Invalid) {
            Stop-Operation "Installation state at '$manifestRelativePath' is invalid or blocked. Restore a valid record, or back it up and run -Init to review existing files as conflicts."
        }
        $manifest = New-ManifestChange $workspace.Path $revision $plan.Baselines $state.Hash
        if ($manifest) { $plan.Changes.Add($manifest) }
        if ($plan.Changes.Count -gt 0) {
            Write-BootstrapperOutput "Applying $($plan.Changes.Count) file change(s)."
            Invoke-FileTransaction $root $plan.Changes $workspace
        }
        else { Write-BootstrapperOutput 'No files changed.' }
        $result = if ($Action -eq 'Init') { 'Initialisation complete' } else { 'Update complete' }
        Write-BootstrapperOutput "$result from $($revision.Branch) revision $($revision.Sha). Preserved $($plan.Conflicts.Count) conflict(s)."
    }
    finally {
        if ($workspace -and -not $workspace.Keep) {
            try { [IO.Directory]::Delete($workspace.Path, $true) }
            catch [IO.DirectoryNotFoundException] { }
            catch { Write-Warning "Unable to remove temporary OnyxKit data at '$($workspace.Path)'. Review and remove it when available." -WarningAction Continue }
        }
        if ($acquired) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
}

if ($Init -and $Update) {
    $logState = @()
    Stop-Bootstrapper -EventName 'bootstrapper.input.failed' -Message 'Supply exactly one action switch: -Init or -Update.'
}
$logDirectory = if ($EnableLogging -or $EnableTextLogging) { Get-LogDirectory }
$logState = @(
    New-ConsoleLogState -Enabled ([bool]$EnableLogging) -Directory $logDirectory
    New-ConsoleLogState -Enabled ([bool]$EnableTextLogging) -Directory $logDirectory -Text
)
Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.started'

$appVersion = '1.0.0' # x-release-please-version

# Literal text preserves the banner's backtick and leading spaces.
$banner = @'
  ___                      ___                     _          _
 / _ \ _ __  _   ___  __  / _ \ _ __   ___ _ __   | |    __ _| |__  ___
| | | | '_ \| | | \ \/ / | | | | '_ \ / _ \ '_ \  | |   / _` | '_ \/ __|
| |_| | | | | |_| |>  <  | |_| | |_) |  __/ | | | | |__| (_| | |_) \__ \
 \___/|_| |_|\__, /_/\_\  \___/| .__/ \___|_| |_| |_____\__,_|_.__/|___/
             |___/             |_|
'@
# Decorative art belongs only in the terminal, not the debugging history.
Write-Output $banner
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Onyx Open Labs OnyxKit Bootstrapper'
Write-BootstrapperOutput "Version: $appVersion"
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Published by Onyx Open Labs | MIT License (see LICENSE)'
Write-BootstrapperOutput 'GitHub: https://github.com/onyx-open-labs'
Write-BootstrapperOutput '------------------------------------------------------------------------'
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Welcome to Onyx Open Labs OnyxKit Bootstrapper'
Write-BootstrapperOutput ''
$action = if ($Init) { 'Init' } elseif ($Update) { 'Update' }
if (-not $action) {
    try {
        Write-BootstrapperOutput 'Choose Initialise, Update or Cancel [I/U/C]:'
        $choice = Get-InteractiveChoice
        if ($null -eq $choice -or ($choice.Length -eq 1 -and [int][char]$choice[0] -eq 26)) {
            Stop-Operation 'Input closed before a choice was made. Run interactively or supply -Init or -Update.'
        }
        switch (([string]$choice).Trim()) {
            { $_ -in @('i', 'init', 'initialise') } { $action = 'Init' }
            { $_ -in @('u', 'update') } { $action = 'Update' }
            { $_ -in @('', 'c', 'cancel') } { $action = 'Cancel' }
            default { Stop-Operation 'Choose Initialise, Update or Cancel, or supply -Init or -Update.' }
        }
        Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.input' -Type 'input' -Content $action
    }
    catch {
        $message = if ($_.Exception.Data['OnyxKitSafeMessage']) { $_.Exception.Message } else { 'Unable to select an action. Supply -Init or -Update.' }
        Stop-Bootstrapper -EventName 'bootstrapper.input.failed' -Message $message
    }
}
if ($action -eq 'Cancel') {
    Write-BootstrapperOutput 'OnyxKit action cancelled.'
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.completed' -Outcome 'cancelled'
    return
}

try { Invoke-OnyxKitAction $action }
catch {
    $message = if ($_.Exception.Data['OnyxKitSafeMessage']) { $_.Exception.Message } else {
        'Unable to complete the OnyxKit action. Check Git, filesystem permissions and temporary storage, then retry.'
    }
    Stop-Bootstrapper -EventName 'bootstrapper.operation.failed' -Message $message
}
Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.completed' -Outcome 'completed'
