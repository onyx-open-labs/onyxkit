#Requires -Version 5.1

# Coverage: initialise (FR-002, FR-006-008), update/conflicts/repeats
# (FR-009-011), action choice and switches (FR-003-005), diagnostics (FR-001),
# and real filesystem, source-validation and compatibility checks (FR-012-014).
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '../../build/Start-OnyxKitBootstrapper.ps1'
$scratch = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-test-' + [guid]::NewGuid().ToString('N'))
$workflowPaths = @(
    '.agents/skills/onyxkit-analyse/SKILL.md'
    '.agents/skills/onyxkit-build/config/lifecycle.json'
    '.agents/skills/onyxkit-build/references/delivery.md'
    '.agents/skills/onyxkit-build/references/jira-reporting.md'
    '.agents/skills/onyxkit-build/references/phase-execution.md'
    '.agents/skills/onyxkit-build/references/stages.md'
    '.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1'
    '.agents/skills/onyxkit-clarify/SKILL.md'
    '.agents/skills/onyxkit-converge/SKILL.md'
    '.agents/skills/onyxkit-end-build/SKILL.md'
    '.agents/skills/onyxkit-gitflow/SKILL.md'
    '.agents/skills/onyxkit-implement/SKILL.md'
    '.agents/skills/onyxkit-plan/SKILL.md'
    '.agents/skills/onyxkit-specify/SKILL.md'
    '.agents/skills/onyxkit-start-build/SKILL.md'
    '.agents/skills/onyxkit-tasks/SKILL.md'
)
$paths = @(
    '.agents/skills/onyxkit-conventional-commits/SKILL.md'
    '.agents/skills/onyxkit-docs-maintenance/SKILL.md'
    '.agents/skills/onyxkit-semantic-versioning/SKILL.md'
    '.agents/skills/onyxkit-standards/SKILL.md'
    '.agents/skills/onyxkit-build/SKILL.md'
    '.agents/skills/onyxkit-build/scripts/Get-PhaseTokenUsage.ps1'
    '.agents/skills/onyxkit-constitution/SKILL.md'
    '.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1'
    '.agents/skills/onyxkit-usage-reporting/SKILL.md'
    'docs/constitution/constitution.md'
    '.specify/templates/overrides/constitution-template.md'
    'docs/standards/onyxkit/README.md'
    'docs/standards/onyxkit/testing.md'
) + $workflowPaths
$specKitPaths = @(
    '.agents/skills/speckit-plan/SKILL.md'
    '.agents/skills/speckit-companion-plan/SKILL.md'
    '.agents/skills/speckit-companion-plan/references/workflow.md'
    '.specify/extensions/companion/extension.yml'
    '.specify/extensions/companion/scripts/writer.py'
    '.specify/scripts/powershell/check-prerequisites.ps1'
    '.specify/templates/fixture.md'
    '.specify/extensions.yml'
)
$legacyPayloadPaths = @(
    '.agents/skills/onyx-standards/SKILL.md'
    'docs/standards/README.md'
    'docs/standards/project-standard.md'
)
$liveConstitution = '.specify/memory/constitution.md'
$unrelatedSourcePaths = @(
    $liveConstitution
    '.agents/skills/fixture/SKILL.md'
    '.agents/skills/onyxkit-build-extra/SKILL.md'
    '.agents/skills/speckit-companion/SKILL.md'
    '.specify/extensions/companion-extra/extension.yml'
    'specs/001-onyx-constitution/spec.md'
    '.codex/config.toml'
    '.onyxkit/unrelated.json'
    'docs/constitution/notes.md'
    'src/sentinel.txt'
    'project.txt'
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

function New-Archive([string]$Name, [string]$Omit, [switch]$Unsafe, [switch]$Link) {
    $archive = Join-Path $scratch "$Name.zip"
    $zip = [IO.Compression.ZipFile]::Open($archive, 'Create')
    try {
        foreach ($relative in ($paths + $specKitPaths + $legacyPayloadPaths + $unrelatedSourcePaths)) {
            if ($relative -eq $Omit) { continue }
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

function Assert-InstalledInventory([string]$Target, [string]$Revision, [string]$Sha, [string[]]$Existing) {
    $actualPaths = @(Get-ChildItem -LiteralPath $Target -File -Recurse -Force |
        ForEach-Object { $_.FullName.Substring($Target.Length + 1).Replace('\', '/') } |
        Where-Object { -not $_.StartsWith('.git/') })
    $expectedPaths = $paths + $manifestPath + $Existing
    $difference = Compare-Object $expectedPaths $actualPaths -CaseSensitive
    Assert-That (-not $difference) "Unexpected installed inventory: $($difference | Out-String)"

    $state = Get-Content -LiteralPath (Join-Path $Target $manifestPath) -Raw | ConvertFrom-Json
    $recordedPaths = @($state.files.PSObject.Properties.Name)
    Assert-That ($state.commitSha -eq $Sha -and -not (Compare-Object $paths $recordedPaths -CaseSensitive)) 'Invalid state inventory.'
    foreach ($relative in $paths) {
        $destination = Join-Path $Target $relative
        Assert-That ([IO.File]::ReadAllText($destination) -eq "$Revision/$relative") "Incorrect file $relative."
        Assert-That ($state.files.$relative -eq (Get-FileHash -LiteralPath $destination).Hash) "Invalid hash for $relative."
    }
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
    $sourceRoot = Split-Path -Parent (Split-Path -Parent ([IO.Path]::GetFullPath($source)))
    $baseHash = (Get-FileHash -LiteralPath (Join-Path $sourceRoot 'docs/constitution/constitution.md')).Hash
    $overrideHash = (Get-FileHash -LiteralPath (Join-Path $sourceRoot '.specify/templates/overrides/constitution-template.md')).Hash
    Assert-That ($overrideHash -eq $baseHash) 'The source constitution override differs from the shared base.'

    $revisionOne = New-Archive one
    $revisionTwo = New-Archive two
    $incomplete = New-Archive incomplete -Omit 'docs/constitution/constitution.md'
    $missingConstitutionSkill = New-Archive missing-constitution-skill -Omit '.agents/skills/onyxkit-constitution/SKILL.md'
    $missingConstitutionPublisher = New-Archive missing-constitution-publisher -Omit '.agents/skills/onyxkit-constitution/scripts/Publish-Constitution.ps1'
    $missingConstitutionOverride = New-Archive missing-constitution-override -Omit '.specify/templates/overrides/constitution-template.md'
    $missingRoot = New-Archive missing-root -Omit '.agents/skills/onyxkit-usage-reporting/SKILL.md'
    $missingSkill = New-Archive missing-skill -Omit '.agents/skills/onyxkit-build/SKILL.md'
    $missingStandardsIndex = New-Archive missing-standards-index -Omit 'docs/standards/onyxkit/README.md'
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
        Assert-InstalledInventory $target one $mainSha @('project.txt')
        Assert-That (-not (Test-Path -LiteralPath (Join-Path $target $liveConstitution))) 'Initialisation created a live constitution.'
        $expectedDirectories = @('existing') + @(($paths + $manifestPath) | ForEach-Object {
            $segments = $_.Split('/')
            for ($i = 1; $i -lt $segments.Count; $i++) { $segments[0..($i - 1)] -join '/' }
        } | Sort-Object -Unique)
        $actualDirectories = @(Get-ChildItem -LiteralPath $target -Directory -Recurse -Force |
            ForEach-Object { $_.FullName.Substring($target.Length + 1).Replace('\', '/') } |
            Where-Object { $_ -ne '.git' -and -not $_.StartsWith('.git/') })
        Assert-That (-not (Compare-Object $expectedDirectories $actualDirectories -CaseSensitive)) 'Unexpected directories were created.'
        Assert-That ((Get-Snapshot (Join-Path $target '.git')) -eq $gitBefore) 'Git metadata changed.'
        Assert-That ((Get-Content -LiteralPath (Join-Path $target 'project.txt')) -eq 'project content') 'Project file changed.'
    }

    Invoke-Scenario 'Initialise and update preserve target Spec Kit and unrelated files, including old baselines' {
        $target = New-Target protected-payload
        $protected = $specKitPaths + $legacyPayloadPaths + @($liveConstitution, '.codex/config.toml', 'specs/001-onyx-constitution/spec.md', 'project.txt')
        $before = @{}
        foreach ($relative in $protected) {
            Set-FixtureFile $target $relative "target/$relative"
            $before[$relative] = (Get-FileHash -LiteralPath (Join-Path $target $relative)).Hash
        }
        Assert-Result (Invoke-Bootstrapper $target '-Init') $true "Initialisation complete from main revision $mainSha.*0 conflict"
        Assert-InstalledInventory $target one $mainSha $protected
        foreach ($relative in $protected) {
            Assert-That ((Get-FileHash -LiteralPath (Join-Path $target $relative)).Hash -eq $before[$relative]) "Initialisation changed $relative."
        }

        $recordPath = Join-Path $target $manifestPath
        $record = Get-Content -LiteralPath $recordPath -Raw | ConvertFrom-Json
        foreach ($relative in $protected | Where-Object { $_ -ne 'project.txt' }) {
            Add-Member -InputObject $record.files -NotePropertyName $relative -NotePropertyValue $before[$relative]
        }
        $oldMissingPath = '.specify/scripts/previously-deleted.ps1'
        Add-Member -InputObject $record.files -NotePropertyName $oldMissingPath -NotePropertyValue ('c' * 64)
        Set-FixtureFile $target $manifestPath ($record | ConvertTo-Json -Depth 4)

        $snapshot = Get-Snapshot $target
        $result = Invoke-Bootstrapper $target '-Update' @{ SHA = $nextSha; ARCHIVE = $missingSkill }
        Assert-Result $result $false 'missing.*onyxkit-build'
        Assert-That ((Get-Snapshot $target) -eq $snapshot) 'Update with incomplete source changed the target.'

        $result = Invoke-Bootstrapper $target '-Update' @{ SHA = $nextSha; ARCHIVE = $revisionTwo }
        Assert-Result $result $true "Update complete from main revision $nextSha.*0 conflict"
        Assert-InstalledInventory $target two $nextSha $protected
        foreach ($relative in $protected) {
            Assert-That ((Get-FileHash -LiteralPath (Join-Path $target $relative)).Hash -eq $before[$relative]) "Update changed $relative."
        }
    }

    Invoke-Scenario 'Update installs lifecycle assets into an older installation and preserves an untracked local skill' {
        $target = New-Target workflow-upgrade
        $record = @{
            schemaVersion = 1
            repository = 'onyx-open-labs/onyxkit'
            branch = 'main'
            commitSha = $mainSha
            files = @{}
        }
        foreach ($relative in $paths | Where-Object { $_ -cnotin $workflowPaths }) {
            Set-FixtureFile $target $relative "one/$relative"
            $record.files[$relative] = (Get-FileHash -LiteralPath (Join-Path $target $relative)).Hash
        }
        Set-FixtureFile $target $manifestPath ($record | ConvertTo-Json -Depth 4)
        $customSkill = '.agents/skills/onyxkit-plan/SKILL.md'
        Set-FixtureFile $target $customSkill 'project-authored plan skill'

        $result = Invoke-Bootstrapper $target '-Update' @{ SHA = $nextSha; ARCHIVE = $revisionTwo }
        Assert-Result $result $true "main revision $nextSha.*1 conflict"
        Assert-That ($result.Output.Contains("Conflict: $customSkill (preserved)")) 'Update omitted the new skill conflict.'
        Assert-That ([IO.File]::ReadAllText((Join-Path $target $customSkill)) -eq 'project-authored plan skill') 'Update replaced the local skill.'
        $state = Get-Content -LiteralPath (Join-Path $target $manifestPath) -Raw | ConvertFrom-Json
        Assert-That ($null -eq $state.files.$customSkill) 'Update claimed ownership of the local skill.'
        foreach ($relative in $workflowPaths | Where-Object { $_ -cne $customSkill }) {
            $destination = Join-Path $target $relative
            Assert-That ([IO.File]::ReadAllText($destination) -eq "two/$relative") "Update omitted $relative."
            Assert-That ($state.files.$relative -eq (Get-FileHash -LiteralPath $destination).Hash) "Update did not record $relative."
        }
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
            @{ Control = @{ ARCHIVE = $incomplete }; Error = 'missing.*constitution.md'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingConstitutionSkill }; Error = 'missing.*onyxkit-constitution/SKILL\.md'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingConstitutionPublisher }; Error = 'missing.*onyxkit-constitution/scripts/Publish-Constitution\.ps1'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingConstitutionOverride }; Error = 'missing.*\.specify/templates/overrides/constitution-template\.md'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingRoot }; Error = 'missing.*onyxkit-usage-reporting'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingSkill }; Error = 'missing.*onyxkit-build'; Expected = 2 }
            @{ Control = @{ ARCHIVE = $missingStandardsIndex }; Error = 'missing.*docs/standards/onyxkit/README.md'; Expected = 2 }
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
        $conflicts = $paths[0..1] + '.specify/templates/overrides/constitution-template.md'
        foreach ($relative in $conflicts) { Set-FixtureFile $target $relative 'project collision' }
        Set-FixtureFile $target $liveConstitution 'authored constitution'
        $gitBefore = Get-Snapshot (Join-Path $target '.git')
        $result = Invoke-Bootstrapper $target '-Init'
        Assert-Result $result $true '3 conflict'
        foreach ($relative in $conflicts) {
            Assert-That ($result.Output.IndexOf("Conflict: $relative") -ge 0 -and $result.Output.IndexOf("Conflict: $relative") -lt $result.Output.IndexOf('Applying')) "Conflict reported too late for $relative."
            Assert-That ((Get-Content -LiteralPath (Join-Path $target $relative)) -eq 'project collision') "Overwrote $relative."
        }
        Assert-That ((Get-Content -LiteralPath (Join-Path $target $liveConstitution)) -eq 'authored constitution') 'Setup changed the live constitution while preserving a conflicting override.'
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
        foreach ($relative in $paths[2..($paths.Count - 1)]) {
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
        $residualPath = 'docs/standards/onyxkit/README.md'
        $result = Invoke-Bootstrapper $target '-Update' @{
            SHA = $nextSha; ARCHIVE = $revisionTwo; FAIL_WRITE = 'installation.json'; FAIL_ROLLBACK = $residualPath.Replace('/', '\')
        }
        Assert-Result $result $false 'Rollback requires recovery.*README\.md'
        $diagnostic = ($result.Error -split '\r?\n' | Where-Object { $_ -match '^\{' } | Select-Object -First 1) | ConvertFrom-Json
        $residualDestination = Join-Path $target $residualPath
        Assert-That ($diagnostic.message.Contains($residualDestination)) 'Recovery diagnostic did not identify the residual destination.'
        $backup = [regex]::Match($diagnostic.message, "from '([^']+)'").Groups[1].Value
        Assert-That ($backup -and (Get-Content -LiteralPath $backup) -eq "one/$residualPath") 'Recovery file is missing or contains incorrect bytes.'
        $recoveryDirectory = Split-Path -LiteralPath $backup
        Assert-That ($recoveryDirectory.StartsWith([IO.Path]::GetTempPath(), [StringComparison]::OrdinalIgnoreCase) -and
            (Split-Path -Leaf $recoveryDirectory) -match '^onyxkit-[a-f0-9]{32}$') 'Unexpected recovery directory.'
        [IO.Directory]::Delete($recoveryDirectory, $true)
        Assert-That ((Get-Content -LiteralPath $residualDestination) -eq "two/$residualPath") 'Expected residual asset is absent.'
        foreach ($relative in $paths | Where-Object { $_ -ne $residualPath }) {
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
