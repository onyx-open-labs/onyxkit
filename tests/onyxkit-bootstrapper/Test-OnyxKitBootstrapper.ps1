#Requires -Version 5.1

# Coverage: initialise (FR-002, FR-006-008), update/conflicts/repeats
# (FR-009-011), action choice and switches (FR-003-005), diagnostics (FR-001),
# and real filesystem, source-validation and compatibility checks (FR-012-014).
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '../../build/Start-OnyxKitBootstrapper.ps1'
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-test-' + [guid]::NewGuid().ToString('N'))
$paths = @(
    '.agents/skills/fixture/SKILL.md'
    '.specify/templates/fixture.md'
    'specs/001-onyx-constitution/spec.md'
    'docs/standards/README.md'
    'docs/constitution/constitution.md'
    '.codex/config.toml'
)
$mainSha = 'a' * 40
$nextSha = 'b' * 40
$manifestPath = '.onyxkit/installation.json'

function Assert-That($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Set-FixtureFile([string]$Directory, [string]$Relative, [string]$Content) {
    $path = Join-Path $Directory $Relative
    $null = [IO.Directory]::CreateDirectory((Split-Path $path))
    [IO.File]::WriteAllText($path, $Content)
}

function New-Target([string]$Name, [switch]$WithoutGit) {
    $target = Join-Path $scratch $Name
    Set-FixtureFile $target 'project.txt' 'project content'
    if (-not $WithoutGit) {
        git -C $target init --quiet
        if ($LASTEXITCODE -ne 0) { throw 'Could not initialise Git fixture.' }
    }
    return $target
}

function Get-Snapshot([string]$Directory) {
    @(Get-ChildItem -LiteralPath $Directory -Recurse -Force | ForEach-Object {
        $relative = $_.FullName.Substring($Directory.Length)
        if ($_.PSIsContainer) { "dir $relative" }
        else { "$relative $((Get-FileHash -LiteralPath $_.FullName).Hash)" }
    } | Sort-Object) -join [Environment]::NewLine
}

function New-Archive([string]$Name, [switch]$Incomplete, [switch]$Unsafe, [switch]$Link) {
    $archive = Join-Path $scratch "$Name.zip"
    $zip = [IO.Compression.ZipFile]::Open($archive, 'Create')
    try {
        foreach ($relative in $paths) {
            if ($Incomplete -and $relative -eq '.codex/config.toml') { continue }
            $entry = $zip.CreateEntry("onyxkit-fixture/$relative")
            $writer = [IO.StreamWriter]::new($entry.Open())
            try { $writer.Write("$Name/$relative") } finally { $writer.Dispose() }
        }
        if ($Unsafe) { $null = $zip.CreateEntry('onyxkit-fixture/../escape.txt') }
        if ($Link) {
            $entry = $zip.CreateEntry('onyxkit-fixture/.specify/link')
            $entry.ExternalAttributes = -1610612736 # Unix symlink mode, stored in the high word.
        }
    }
    finally { $zip.Dispose() }
    return $archive
}

function New-InstrumentedScript {
    # Substitute external I/O boundaries in a private copy. The public CLI, archive
    # validation, conflict planning, transaction and log code all still execute.
    $definitions = @{
        'Invoke-SourceRequest' = @'
param($Uri, $TimeoutSeconds, $OutputPath)
Add-Content -LiteralPath $env:ONYX_TEST_TRACE -Value $Uri
if ($OutputPath) {
    if ($env:ONYX_TEST_ARCHIVE_FAIL) { throw 'https://example.invalid/?token=private-fixture-detail' }
    [IO.File]::Copy($env:ONYX_TEST_ARCHIVE, $OutputPath)
    return
}
if ($Uri -match '/main$' -and $env:ONYX_TEST_NO_MAIN -or $env:ONYX_TEST_NO_SOURCE) {
    throw 'https://example.invalid/?token=private-fixture-detail'
}
@{ sha = $env:ONYX_TEST_SHA }
'@
        'Get-InteractiveChoice' = @'
if ($env:ONYX_TEST_CHOICE -eq 'redirected') { Stop-Operation 'Input is redirected. Supply -Init or -Update.' }
if ($env:ONYX_TEST_CHOICE -eq 'closed') { return [string][char]26 }
$env:ONYX_TEST_CHOICE
'@
        'Publish-PreparedFile' = @'
param($Temporary, $Destination, $Replace)
if ($env:ONYX_TEST_FAIL_WRITE -and $Destination.EndsWith($env:ONYX_TEST_FAIL_WRITE)) {
    throw 'private-fixture-detail'
}
if ($env:ONYX_TEST_FAIL_ROLLBACK -and $Temporary.EndsWith('.restore') -and
    $Destination.EndsWith($env:ONYX_TEST_FAIL_ROLLBACK)) { throw 'private-fixture-detail' }
if ($Replace) { [IO.File]::Replace($Temporary, $Destination, [NullString]::Value) }
else { [IO.File]::Move($Temporary, $Destination) }
'@
    }
    $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($source, [ref]$null, [ref]$parseErrors)
    Assert-That ($parseErrors.Count -eq 0) ($parseErrors | Out-String)
    $body = [IO.File]::ReadAllText($source)
    $functions = $ast.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $definitions.ContainsKey($node.Name)
    }, $false)
    Assert-That ($functions.Count -eq $definitions.Count) 'A test boundary is missing.'
    foreach ($function in ($functions | Sort-Object { $_.Body.Extent.StartOffset } -Descending)) {
        $extent = $function.Body.Extent
        $replacement = '{' + [Environment]::NewLine + $definitions[$function.Name] + [Environment]::NewLine + '}'
        $body = $body.Remove($extent.StartOffset, $extent.EndOffset - $extent.StartOffset).Insert($extent.StartOffset, $replacement)
    }
    Set-FixtureFile $scratch 'Start-OnyxKitBootstrapper.ps1' $body
    return (Join-Path $scratch 'Start-OnyxKitBootstrapper.ps1')
}

function Invoke-Bootstrapper([string]$Target, [string[]]$Arguments, [hashtable]$Fixture = @{}, [switch]$Original, [string]$ScriptPath) {
    $start = [Diagnostics.ProcessStartInfo]::new()
    $start.FileName = (Join-Path $PSHOME 'powershell.exe')
    if ($Original) { $ScriptPath = [IO.Path]::GetFullPath($source) }
    elseif (-not $ScriptPath) { $ScriptPath = $instrumented }
    $start.Arguments = '-NoProfile -File "' + $scriptPath + '" ' + ($Arguments -join ' ')
    $start.WorkingDirectory = $Target
    $start.UseShellExecute = $false
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.EnvironmentVariables['ONYX_TEST_ARCHIVE'] = $revisionOne
    $start.EnvironmentVariables['ONYX_TEST_SHA'] = $mainSha
    $start.EnvironmentVariables['ONYX_TEST_TRACE'] = Join-Path $scratch 'source-trace.txt'
    foreach ($key in $Fixture.Keys) { $start.EnvironmentVariables["ONYX_TEST_$key"] = $Fixture[$key] }
    if ($Fixture.TEMP) {
        $start.EnvironmentVariables['TEMP'] = $Fixture.TEMP
        $start.EnvironmentVariables['TMP'] = $Fixture.TEMP
    }
    [IO.File]::WriteAllText($start.EnvironmentVariables['ONYX_TEST_TRACE'], '')
    $process = [Diagnostics.Process]::Start($start)
    try {
        $process.StandardInput.Close()
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit(45000)) { $process.Kill(); throw 'Bootstrapper timed out.' }
        [pscustomobject]@{
            Code = $process.ExitCode
            Output = $stdout.Result
            Error = $stderr.Result
            Calls = [IO.File]::ReadAllLines($start.EnvironmentVariables['ONYX_TEST_TRACE'])
        }
    }
    finally { $process.Dispose() }
}

function Assert-Result($Result, [bool]$Success, [string]$Pattern) {
    Assert-That (($Result.Code -eq 0) -eq $Success) ($Result | Out-String)
    $message = if ($Success) { $Result.Output } else { $Result.Error }
    Assert-That ($message -match $Pattern) "Expected '$Pattern'. Received: $message"
    Assert-That ($Result.Error -notmatch 'private-fixture-detail') 'Unsafe dependency details were disclosed.'
    if (-not $Success) { Assert-That ($Result.Output -notmatch 'revision [0-9a-f]{40}') 'Failure reported success.' }
}

function Invoke-Scenario([string]$Name, [scriptblock]$Check) {
    & $Check
    $script:passed++
    Write-Output "PASS $Name"
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$null = [IO.Directory]::CreateDirectory($scratch)
$passed = 0
try {
    $revisionOne = New-Archive one
    $revisionTwo = New-Archive two
    $incomplete = New-Archive incomplete -Incomplete
    $unsafe = New-Archive unsafe -Unsafe
    $link = New-Archive link -Link
    $instrumented = New-InstrumentedScript

    Invoke-Scenario 'Unattended initialise from a nested Git path with a single pinned source' {
        $target = New-Target init
        $gitBefore = Get-Snapshot (Join-Path $target '.git')
        $child = [IO.Directory]::CreateDirectory((Join-Path $target 'existing')).FullName
        $result = Invoke-Bootstrapper $child '-Init'
        Assert-Result $result $true "main revision $mainSha"
        Assert-That ($result.Calls.Count -eq 2 -and $result.Calls[0].EndsWith('/main') -and $result.Calls[1].EndsWith("/$mainSha")) 'Source was not pinned.'
        Assert-That ($result.Output -notmatch 'Initialise, Update') 'Unattended action prompted.'
        foreach ($relative in $paths) {
            Assert-That ([IO.File]::ReadAllText((Join-Path $target $relative)) -eq "one/$relative") "Incorrect file $relative."
        }
        $state = Get-Content -LiteralPath (Join-Path $target $manifestPath) -Raw | ConvertFrom-Json
        Assert-That ($state.commitSha -eq $mainSha -and @($state.files.PSObject.Properties).Count -eq $paths.Count) 'Invalid state.'
        foreach ($relative in $paths) {
            Assert-That ($state.files.$relative -eq (Get-FileHash -LiteralPath (Join-Path $target $relative)).Hash) "Invalid hash for $relative."
        }
        $files = @(Get-ChildItem -LiteralPath $target -File -Recurse -Force | Where-Object {
            -not $_.FullName.StartsWith((Join-Path $target '.git') + '\')
        })
        Assert-That ($files.Count -eq ($paths.Count + 2)) 'Unexpected files were installed.'
        $directories = @('.agents', '.agents/skills', '.agents/skills/fixture', '.codex', '.onyxkit',
            '.specify', '.specify/templates', 'docs', 'docs/constitution', 'docs/standards',
            'existing', 'specs', 'specs/001-onyx-constitution')
        $actualDirectories = @(Get-ChildItem -LiteralPath $target -Directory -Recurse -Force |
            ForEach-Object { $_.FullName.Substring($target.Length + 1).Replace('\', '/') } |
            Where-Object { $_ -ne '.git' -and -not $_.StartsWith('.git/') })
        Assert-That (@(Compare-Object $directories $actualDirectories).Count -eq 0) 'Unexpected directories were created.'
        Assert-That ((Get-Snapshot (Join-Path $target '.git')) -eq $gitBefore) 'Git metadata changed.'
        Assert-That ((Get-Content -LiteralPath (Join-Path $target 'project.txt')) -eq 'project content') 'Project file changed.'
    }

    Invoke-Scenario 'Initialise finds a non-ASCII Git root under a legacy console code page' {
        $target = New-Target ('unicode-caf' + [char]0xe9)
        Set-FixtureFile $scratch 'UseLegacyConsoleEncoding.ps1' @'
param([switch]$Init)
$previousEncoding = [Console]::OutputEncoding
try {
    [Console]::OutputEncoding = [Text.Encoding]::GetEncoding(437)
    & (Join-Path $PSScriptRoot 'Start-OnyxKitBootstrapper.ps1') -Init:$Init
}
finally { [Console]::OutputEncoding = $previousEncoding }
'@
        $wrapper = Join-Path $scratch 'UseLegacyConsoleEncoding.ps1'
        Assert-Result (Invoke-Bootstrapper $target '-Init' -ScriptPath $wrapper) $true "main revision $mainSha"
        Assert-That (Test-Path -LiteralPath (Join-Path $target $manifestPath)) 'Installation state was not written to the Git root.'
    }

    Invoke-Scenario 'Interactive initialise and repeat initialise' {
        $target = New-Target interactive-init
        $result = Invoke-Bootstrapper $target @() @{ CHOICE = 'Initialise' }
        Assert-Result $result $true "main revision $mainSha"
        Assert-That ($result.Output -match 'Initialise, Update or Cancel') 'Input menu was absent.'
        $before = (Get-Item -LiteralPath (Join-Path $target $manifestPath)).LastWriteTimeUtc
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true 'No files changed'
        Assert-That ((Get-Item -LiteralPath (Join-Path $target $manifestPath)).LastWriteTimeUtc -eq $before) 'Identical initialisation rewrote the manifest.'
    }

    Invoke-Scenario 'Invalid Git target fails before source access' {
        $target = New-Target invalid-target -WithoutGit
        $result = Invoke-Bootstrapper $target '-Init'
        Assert-Result $result $false 'existing Git working tree'
        Assert-That ($result.Calls.Count -eq 0) 'Invalid target accessed source.'
    }

    Invoke-Scenario 'Fallback develops only when main cannot resolve' {
        $target = New-Target fallback
        $result = Invoke-Bootstrapper $target '-Init' @{ NO_MAIN = '1'; SHA = $nextSha }
        Assert-Result $result $true "develop revision $nextSha"
        Assert-That ($result.Calls.Count -eq 3 -and $result.Calls[1].EndsWith('/develop')) 'Fallback did not resolve develop once.'
    }

    Invoke-Scenario 'Unavailable source, failed download, incomplete and unsafe archive leave target untouched' {
        $target = New-Target source-failure
        $before = Get-Snapshot $target
        foreach ($case in @(
            @{ Control = @{ NO_SOURCE = '1' }; Error = 'resolve.*main.*develop'; Expected = 2 }
            @{ Control = @{ ARCHIVE_FAIL = '1' }; Error = 'retrieve'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $incomplete }; Error = 'missing.*config.toml'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $unsafe }; Error = 'unsafe'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $link }; Error = 'link'; Expected = 2 }
        )) {
            $result = Invoke-Bootstrapper $target '-Init' $case.Control
            Assert-Result $result $false $case.Error
            Assert-That ($result.Calls.Count -eq $case.Expected -and -not ($result.Calls -match '/develop$' -and -not $case.Control.NO_SOURCE)) 'Unexpected fallback or retry.'
            Assert-That ((Get-Snapshot $target) -eq $before) 'Source failure changed the target.'
        }
    }

    Invoke-Scenario 'Initialise reports all project collisions before applying nonconflicting files' {
        $target = New-Target collisions
        foreach ($relative in $paths[0..1]) { Set-FixtureFile $target $relative 'project collision' }
        $gitBefore = Get-Snapshot (Join-Path $target '.git')
        $result = Invoke-Bootstrapper $target '-Init'
        Assert-Result $result $true '2 conflict'
        foreach ($relative in $paths[0..1]) {
            Assert-That ($result.Output.IndexOf("Conflict: $relative") -ge 0 -and $result.Output.IndexOf("Conflict: $relative") -lt $result.Output.IndexOf('Applying')) "Conflict reported too late for $relative."
            Assert-That ((Get-Content -LiteralPath (Join-Path $target $relative)) -eq 'project collision') "Overwrote $relative."
        }
        Assert-That ((Get-Snapshot (Join-Path $target '.git')) -eq $gitBefore) 'Git metadata changed.'
    }

    Invoke-Scenario 'Update requires installation state' {
        $target = New-Target uninstalled
        $before = Get-Snapshot $target
        $result = Invoke-Bootstrapper $target '-Update'
        Assert-Result $result $false 'initialisation is required'
        Assert-That ($result.Calls.Count -eq 0 -and (Get-Snapshot $target) -eq $before) 'Missing state triggered effects.'
    }

    Invoke-Scenario 'Interactive and unattended update refresh unchanged files and preserve local edits' {
        $target = New-Target update
        $gitBefore = Get-Snapshot (Join-Path $target '.git')
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true "main revision $mainSha"
        $beforeHash = (Get-FileHash -LiteralPath (Join-Path $target $paths[0])).Hash
        Set-FixtureFile $target $paths[0] 'local edit'
        Set-FixtureFile $target $paths[1] 'second edit'
        $fixture = @{ SHA = $nextSha; ARCHIVE = $revisionTwo; CHOICE = 'Update' }
        $result = Invoke-Bootstrapper $target @() $fixture
        Assert-Result $result $true "main revision $nextSha.*2 conflict"
        Assert-That ($result.Output -match 'Choose Initialise, Update or Cancel') 'Interactive update skipped the prompt.'
        foreach ($relative in $paths[0..1]) {
            Assert-That ($result.Output.IndexOf("Conflict: $relative") -ge 0 -and $result.Output.IndexOf("Conflict: $relative") -lt $result.Output.IndexOf('Applying')) 'Conflict reported too late.'
        }
        Assert-That ((Get-Content -LiteralPath (Join-Path $target $paths[0])) -eq 'local edit') 'Local edit lost.'
        foreach ($relative in $paths[2..5]) {
            Assert-That ((Get-Content -LiteralPath (Join-Path $target $relative)) -eq "two/$relative") "File did not update: $relative"
        }
        $state = Get-Content -LiteralPath (Join-Path $target $manifestPath) -Raw | ConvertFrom-Json
        Assert-That ($state.files.($paths[0]) -eq $beforeHash -and $state.commitSha -eq $nextSha) 'Conflict baseline was lost.'
        $before = Get-Snapshot $target
        $time = (Get-Item -LiteralPath (Join-Path $target $manifestPath)).LastWriteTimeUtc
        $result = Invoke-Bootstrapper $target '-Update' $fixture
        Assert-Result $result $true 'Preserved 2 conflict'
        Assert-That ($result.Output -match 'No files changed' -and $result.Output -notmatch 'Choose Initialise') 'Repeat update changed files or prompted.'
        Assert-That ((Get-Snapshot $target) -eq $before -and (Get-Item -LiteralPath (Join-Path $target $manifestPath)).LastWriteTimeUtc -eq $time) 'Repeat update rewrote state.'
        Assert-That ((Get-Snapshot (Join-Path $target '.git')) -eq $gitBefore) 'Git metadata changed.'
    }

    Invoke-Scenario 'Invalid installation state conservatively reports conflicts and stops' {
        $target = New-Target invalid-state
        Set-FixtureFile $target $manifestPath '{"schemaVersion": 99}'
        Set-FixtureFile $target $paths[0] 'local edit'
        $before = Get-Snapshot $target
        $result = Invoke-Bootstrapper $target '-Update'
        Assert-Result $result $false 'state.*invalid'
        Assert-That ($result.Output.Contains("Conflict: $($paths[0])") -and $result.Output -notmatch 'Applying') 'Invalid state did not report conflicts before stopping.'
        Assert-That ((Get-Snapshot $target) -eq $before) 'Invalid state was changed.'
    }

    Invoke-Scenario 'A locally deleted managed file remains deleted after update' {
        $target = New-Target local-deletion
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true "main revision $mainSha"
        [IO.File]::Delete((Join-Path $target $paths[0]))
        $result = Invoke-Bootstrapper $target '-Update' @{ SHA = $nextSha; ARCHIVE = $revisionTwo }
        Assert-Result $result $true "main revision $nextSha.*1 conflict"
        Assert-That ($result.Output.Contains("Conflict: $($paths[0])") -and
            -not (Test-Path -LiteralPath (Join-Path $target $paths[0]))) 'Local deletion was not preserved.'
    }

    Invoke-Scenario 'Linked target parent is rejected' {
        $target = New-Target junction
        $outside = Join-Path $scratch 'outside-target'
        $null = [IO.Directory]::CreateDirectory($outside)
        $junction = Join-Path $target '.agents'
        $null = New-Item -Path $junction -ItemType Junction -Target $outside
        try {
            $result = Invoke-Bootstrapper $target '-Init'
            Assert-Result $result $false 'link or reparse'
            Assert-That (@(Get-ChildItem -LiteralPath $outside -Force).Count -eq 0) 'Write escaped the target through a junction.'
            Assert-That (-not (Test-Path -LiteralPath (Join-Path $target $manifestPath))) 'Invalid target published state.'
        }
        finally { [IO.Directory]::Delete($junction) }
    }

    Invoke-Scenario 'Initialise write failure removes files and directories created by the run' {
        $target = New-Target initial-rollback
        $before = Get-Snapshot $target
        $result = Invoke-Bootstrapper $target '-Init' @{ FAIL_WRITE = 'constitution.md' }
        Assert-Result $result $false "Write failed at 'docs/constitution/constitution.md'.*rolled back"
        Assert-That ((Get-Snapshot $target) -eq $before) 'Initial rollback left target changes.'
    }

    Invoke-Scenario 'Update restores replacements on file or installation-state publication failure' {
        $target = New-Target restored
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true "main revision $mainSha"
        $before = Get-Snapshot $target
        foreach ($failedPath in @('constitution.md', 'installation.json')) {
            $result = Invoke-Bootstrapper $target '-Update' @{ SHA = $nextSha; ARCHIVE = $revisionTwo; FAIL_WRITE = $failedPath }
            Assert-Result $result $false "Write failed at.*$failedPath.*rolled back"
            Assert-That ((Get-Snapshot $target) -eq $before) "Rollback left target changes after failing at $failedPath."
        }
    }

    Invoke-Scenario 'Rollback failure identifies residual paths and preserves recovery bytes' {
        $target = New-Target recovery
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true "main revision $mainSha"
        $gitBefore = Get-Snapshot (Join-Path $target '.git')
        $result = Invoke-Bootstrapper $target '-Update' @{
            SHA = $nextSha; ARCHIVE = $revisionTwo; FAIL_WRITE = 'installation.json'; FAIL_ROLLBACK = 'config.toml'
        }
        Assert-Result $result $false "Rollback requires recovery.*config.toml"
        $diagnostic = ($result.Error -split '\r?\n' | Where-Object { $_ -match '^\{' } | Select-Object -First 1) | ConvertFrom-Json
        $backup = [regex]::Match($diagnostic.message, "from '([^']+)'").Groups[1].Value
        Assert-That ($backup -and (Get-Content -LiteralPath $backup) -eq "one/$($paths[5])") 'Recovery file is missing or contains incorrect bytes.'
        $recoveryDirectory = Split-Path -LiteralPath $backup
        Assert-That ($recoveryDirectory.StartsWith([IO.Path]::GetTempPath(), [StringComparison]::OrdinalIgnoreCase) -and
            (Split-Path -Leaf $recoveryDirectory) -match '^onyxkit-[a-f0-9]{32}$') 'Unexpected recovery directory.'
        [IO.Directory]::Delete($recoveryDirectory, $true)
        Assert-That ((Get-Content -LiteralPath (Join-Path $target $paths[5])) -eq "two/$($paths[5])") 'Expected residual asset is absent.'
        foreach ($relative in $paths[0..4]) {
            Assert-That ((Get-Content -LiteralPath (Join-Path $target $relative)) -eq "one/$relative") "Unexpected residual change: $relative."
        }
        Assert-That ((Get-Snapshot (Join-Path $target '.git')) -eq $gitBefore) 'Git metadata changed.'
        Assert-That ((Get-Content -LiteralPath (Join-Path $target 'project.txt')) -eq 'project content') 'Unrelated file changed.'
    }

    Invoke-Scenario 'Cancel, invalid input, EOF, redirected no-switch and simultaneous switches have no effects' {
        $target = New-Target input
        $before = Get-Snapshot $target
        foreach ($case in @(
            @{ Args = @(); Choice = 'Cancel'; Success = $true; Expected = 'cancelled' }
            @{ Args = @(); Choice = 'wrong'; Success = $false; Expected = 'Choose Initialise' }
            @{ Args = @(); Choice = 'closed'; Success = $false; Expected = 'Input closed' }
            @{ Args = @(); Choice = 'redirected'; Success = $false; Expected = 'redirected' }
            @{ Args = @('-Init', '-Update'); Choice = 'Init'; Success = $false; Expected = 'exactly one action' }
        )) {
            $result = Invoke-Bootstrapper $target $case.Args @{ CHOICE = $case.Choice }
            Assert-Result $result $case.Success $case.Expected
            Assert-That ($result.Calls.Count -eq 0 -and (Get-Snapshot $target) -eq $before) 'Rejected or cancelled action changed the target.'
        }
        Assert-Result (Invoke-Bootstrapper $target @() -Original) $false 'redirected'
    }

    Invoke-Scenario 'Help, banner, logging opt-in, independent sinks and safe correlated diagnostics' {
        $target = New-Target logging
        $jsonPath = Join-Path $scratch 'Start-OnyxKitBootstrapper.log'
        $textPath = Join-Path $scratch 'Start-OnyxKitBootstrapper.txt.log'
        $help = Get-Help $instrumented -Full | Out-String
        Assert-That ($help -match 'Initialises or updates OnyxKit' -and $help -match '-Init' -and
            $help -match '-Update' -and $help -match '-EnableTextLogging') 'OnyxKit help is incomplete.'
        Assert-That (-not (Test-Path -LiteralPath $jsonPath) -and -not (Test-Path -LiteralPath $textPath)) 'Logging was not opt-in.'
        $result = Invoke-Bootstrapper $target @('-Init', '-EnableLogging') @{ ARCHIVE_FAIL = '1' }
        Assert-Result $result $false 'retrieve'
        Assert-That ($result.Output -match 'Welcome to Onyx Open Labs OnyxKit Bootstrapper') 'Welcome was absent.'
        Assert-That (-not (Test-Path -LiteralPath $textPath)) 'JSON logging unexpectedly enabled text.'
        $records = @(Get-Content -LiteralPath $jsonPath | ForEach-Object { $_ | ConvertFrom-Json })
        Assert-That ($records[0].'event.name' -eq 'bootstrapper.session.started' -and
            $records[-1].'event.name' -eq 'bootstrapper.session.completed' -and $records[-1].outcome -eq 'failed') 'Missing lifecycle records.'
        for ($i = 0; $i -lt $records.Count; $i++) {
            Assert-That ($records[$i].sequence -eq ($i + 1) -and $records[$i].'session.id' -eq $records[0].'session.id') 'Session correlation is incomplete.'
        }
        Assert-That ((Get-Content -LiteralPath $jsonPath -Raw) -notmatch 'private-fixture-detail') 'Logs included unsafe details.'
        [IO.File]::Delete($jsonPath)
        Assert-Result (Invoke-Bootstrapper $target '-EnableTextLogging' @{ CHOICE = 'Cancel' }) $true 'cancelled'
        Assert-That (-not (Test-Path -LiteralPath $jsonPath) -and (Get-Content -LiteralPath $textPath -Raw) -match 'OnyxKit Bootstrapper started') 'Text sink was not independent.'
        $null = [IO.Directory]::CreateDirectory($jsonPath)
        $result = Invoke-Bootstrapper $target @('-EnableTextLogging', '-EnableLogging') @{ CHOICE = 'Cancel' }
        Assert-Result $result $true 'cancelled'
        Assert-That ([regex]::Matches($result.Error, 'bootstrapper.logging.failed').Count -eq 1) 'Sink failure did not latch.'
        Assert-That ((Get-Content -LiteralPath $textPath -Raw) -match 'OnyxKit Bootstrapper completed') 'Other sink stopped after a log failure.'
    }

    Invoke-Scenario 'Logging cancellation from a script inside the target leaves the target unchanged' {
        $target = New-Target logged-cancel
        $separateTemp = [IO.Directory]::CreateDirectory((Join-Path $scratch 'separate-temp')).FullName
        $embeddedScript = Join-Path $target 'Start-OnyxKitBootstrapper.ps1'
        [IO.File]::Copy($instrumented, $embeddedScript)
        $before = Get-Snapshot $target
        $result = Invoke-Bootstrapper $target '-EnableLogging' @{ CHOICE = 'Cancel'; TEMP = $separateTemp } -ScriptPath $embeddedScript
        Assert-Result $result $true 'cancelled'
        Assert-That ((Get-Snapshot $target) -eq $before) 'Cancellation wrote a log into the target.'
        Assert-That (Test-Path -LiteralPath (Join-Path $separateTemp 'OnyxKit-Bootstrapper-logs/Start-OnyxKitBootstrapper.log')) 'External cancellation log was not written.'
    }

    Write-Output "$passed bootstrapper scenarios passed on Windows PowerShell $($PSVersionTable.PSVersion)."
}
finally {
    [IO.Directory]::Delete($scratch, $true)
}
