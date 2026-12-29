#Requires -Version 7.0
Set-StrictMode -Version Latest

$script:phaseOrder = @('StartBuild', 'Specify', 'Clarify', 'Plan', 'Tasks', 'Analyse',
    'Implement', 'Converge', 'Gitflow', 'EndBuild')

function ConvertTo-OnyxIssue {
    param([Parameter(Mandatory)][string]$Reference)

    if ($Reference -match '^[A-Z][A-Z0-9]+-\d+$') {
        return @{ key = $Reference.ToUpperInvariant(); site = $null; url = $null }
    }

    $uri = $null
    if ([uri]::TryCreate($Reference, [UriKind]::Absolute, [ref]$uri) -and
        $uri.Scheme -eq 'https' -and !$uri.UserInfo -and $uri.IsDefaultPort -and
        $uri.AbsolutePath -match '^/(?:jira/)?browse/([A-Z][A-Z0-9]+-\d+)/?$') {
        $key = $Matches[1].ToUpperInvariant()
        return @{ key = $key; site = $uri.IdnHost; url = "https://$($uri.IdnHost)/browse/$key" }
    }

    throw 'Pass a Jira issue key or an HTTPS Jira issue link.'
}

function Resolve-OnyxBuildArguments {
    param([string[]]$Tokens = @(), [string]$SavedMode, [string]$ResumeBranch)

    $references = [Collections.Generic.List[hashtable]]::new()
    $explicitMode = $null
    $resume = $false
    $namedIssue = $false
    for ($index = 0; $index -lt $Tokens.Count; $index++) {
        $token = $Tokens[$index]
        switch ($token) {
            '--resume' {
                if ($resume) { throw 'Pass --resume once.' }
                $resume = $true
            }
            '--mode' {
                if ($explicitMode -or ++$index -ge $Tokens.Count) { throw 'Pass one value for --mode.' }
                $explicitMode = $Tokens[$index].ToLowerInvariant()
                if ($explicitMode -cnotin @('manual', 'semi', 'auto')) {
                    throw 'Mode must be manual, semi or auto.'
                }
            }
            '--issue' {
                if ($namedIssue -or $references.Count -or $index + 1 -ge $Tokens.Count -or
                    $Tokens[$index + 1].StartsWith('--')) {
                    throw 'Pass one ordered issue list using --issue or positional arguments.'
                }
                $namedIssue = $true
            }
            default {
                if ($token.StartsWith('--')) { throw "Unknown Build argument: $token" }
                foreach ($reference in ($token -split ',')) {
                    $value = $reference.Trim()
                    if (!$value) { continue }
                    $references.Add((ConvertTo-OnyxIssue $value))
                }
            }
        }
    }

    if (($namedIssue -or !$resume) -and !$references.Count) { throw 'An issue is required.' }
    if ($ResumeBranch) {
        if (!$resume -or $ResumeBranch.StartsWith('-') -or $ResumeBranch.StartsWith('@')) {
            throw 'An existing workflow branch requires explicit resume.'
        }
        & git check-ref-format "refs/heads/$ResumeBranch" | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Invalid existing workflow branch.' }
    }
    if ($SavedMode -and $SavedMode -cnotin @('manual', 'semi', 'auto')) {
        throw 'The saved mode is invalid. Reconcile the lifecycle record.'
    }
    $mode = if ($explicitMode) { $explicitMode } elseif ($resume) { $SavedMode } else { 'auto' }
    return @{ Issues = $references.ToArray(); Resume = $resume; Mode = $mode; ExplicitMode = $explicitMode
        ResumeBranch = $ResumeBranch }
}

function Merge-OnyxPolicy {
    param([System.Collections.IDictionary]$Defaults, [System.Collections.IDictionary]$Overrides, [string]$Section)

    foreach ($key in $Overrides.Keys) {
        if (!$Defaults.Contains($key) -and $Section -notin 'models','git.prefixes') {
            throw "Unknown OnyxKit policy setting: $Section $key"
        }
        $value = $Overrides[$key]
        if ($Defaults[$key] -is [System.Collections.IDictionary]) {
            if ($value -isnot [System.Collections.IDictionary]) { throw "OnyxKit policy section $key must be an object." }
            $child = if ($Section) { "$Section.$key" } else { $key }
            Merge-OnyxPolicy $Defaults[$key] $value $child
        }
        else {
            $Defaults[$key] = $value
        }
    }
}

function Get-OnyxLifecyclePolicy {
    param([string]$ProjectPath)

    $policy = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot '../config/lifecycle.json') |
        ConvertFrom-Json -AsHashtable
    if ($ProjectPath -and (Test-Path -LiteralPath $ProjectPath -PathType Leaf)) {
        $overrides = Get-Content -Raw -LiteralPath $ProjectPath | ConvertFrom-Json -AsHashtable
        Merge-OnyxPolicy $policy $overrides
    }
    if ($policy.schemaVersion -ne 1 -or $policy.convergence.maxCorrections -isnot [long] -or
        $policy.convergence.maxCorrections -lt 0 -or $policy.external.timeoutSeconds -isnot [long] -or
        $policy.external.timeoutSeconds -lt 1 -or $policy.external.timeoutSeconds -gt 600 -or
        $policy.external.maxReadAttempts -isnot [long] -or
        $policy.external.maxReadAttempts -lt 1 -or $policy.delivery.routine -isnot [bool] -or
        ($null -ne $policy.retention.completedDays -and
            ($policy.retention.completedDays -isnot [long] -or $policy.retention.completedDays -lt 0 -or
                $policy.retention.completedDays -gt 36500))) {
        throw 'Invalid lifecycle policy values.'
    }
    $statuses = @($policy.status.active, $policy.status.review, $policy.status.closed)
    if (@($statuses | Where-Object { !($_ -is [string]) -or !$_.Trim() }).Count) {
        throw 'Each Jira status requires a name.'
    }
    if (@($statuses | Sort-Object -Unique).Count -ne 3) { throw 'Jira status names must be distinct.' }
    if ('Clarify' -cnotin $policy.review.semiAfter -or 'Plan' -cnotin $policy.review.semiAfter) {
        throw 'Semi policy must preserve the clarification and plan gates.'
    }
    foreach ($phase in @($policy.review.semiAfter) + @($policy.review.additionalAfter)) {
        if ($phase -cnotin $script:phaseOrder) { throw "Invalid review phase: $phase" }
    }
    return $policy
}

function Resolve-OnyxPhaseRoute {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
        [Parameter(Mandatory)][string]$Phase, [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Catalogue)

    if ($Phase -cnotin $script:phaseOrder) { throw "Unknown stage: $Phase" }
    $route = $Policy.phases[$Phase]
    $model = $Policy.models[$route.profile]
    $match = @($Catalogue | Where-Object { $_.id -ceq $model -and $route.effort -cin $_.efforts })
    if ($match.Count -ne 1) { throw "Model or reasoning unavailable for $Phase. Obtain approval for an alternative." }
    return @{ model = $model; effort = $route.effort }
}

function Get-OnyxIssueBranch {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
        [Parameter(Mandatory)][string]$IssueKey, [Parameter(Mandatory)][string]$WorkType,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Summary)

    $issue = ConvertTo-OnyxIssue $IssueKey
    if ($issue.site) { throw 'Branch naming needs a Jira key.' }
    $prefix = $Policy.git.prefixes[$WorkType]
    if (!$prefix -or $prefix -cnotmatch '^[a-z][a-z0-9-]*/$') {
        throw 'The Jira work type has no valid configured branch prefix.'
    }
    $slug = ($Summary.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (!$slug) { $slug = 'work' }
    if ($slug.Length -gt 72) { $slug = $slug.Substring(0, 72).TrimEnd('-') }
    $branch = "$prefix$($issue.key)-$slug"
    & git check-ref-format --branch $branch | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Git rejected the derived issue branch.' }
    return $branch
}

function Invoke-OnyxGit {
    param([string]$RepositoryPath, [string[]]$Arguments, [int]$TimeoutSeconds, [switch]$AllowMissing)

    $startInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.Environment['GIT_TERMINAL_PROMPT'] = '0'
    foreach ($argument in @('-C', $RepositoryPath) + $Arguments) {
        $startInfo.ArgumentList.Add($argument)
    }
    $process = [Diagnostics.Process]::Start($startInfo)
    try {
        $standardOutput = $process.StandardOutput.ReadToEndAsync()
        $standardError = $process.StandardError.ReadToEndAsync()
        if (!$process.WaitForExit($TimeoutSeconds * 1000)) {
            if (!$process.HasExited) { $process.Kill($true) }
            throw "Git timed out during $($Arguments[0]). Verify the operation before retrying."
        }
        $output = $standardOutput.GetAwaiter().GetResult().TrimEnd()
        $null = $standardError.GetAwaiter().GetResult()
        if ($process.ExitCode -eq 0) { return $output }
        if ($AllowMissing -and $process.ExitCode -eq 1) { return $null }
        throw "Git could not complete $($Arguments[0]) (exit $($process.ExitCode))."
    }
    finally {
        $process.Dispose()
    }
}

function Get-OnyxGitKickoff {
    param([Parameter(Mandatory)][string]$RepositoryPath, [Parameter(Mandatory)][string]$Remote,
        [Parameter(Mandatory)][string]$IntegrationBranch, [Parameter(Mandatory)][string]$IssueBranch,
        [ValidateRange(1,600)][int]$TimeoutSeconds = 45)

    if ($Remote -cnotmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]*$' -or $IntegrationBranch -ceq $IssueBranch) {
        throw 'Invalid remote or integration/issue branch combination.'
    }
    foreach ($branch in @($IntegrationBranch, $IssueBranch)) {
        if ($branch.StartsWith('-') -or $branch.StartsWith('@')) { throw 'Invalid Git branch.' }
        $null = Invoke-OnyxGit $RepositoryPath @('check-ref-format', "refs/heads/$branch") $TimeoutSeconds
    }

    $changes = Invoke-OnyxGit $RepositoryPath @('status', '--porcelain=v1', '--untracked-files=all') $TimeoutSeconds
    if ($changes) { throw 'StartBuild requires a clean worktree including untracked files.' }
    $existing = Invoke-OnyxGit $RepositoryPath @('show-ref', '--verify', '--quiet', "refs/heads/$IssueBranch") `
        $TimeoutSeconds -AllowMissing
    if ($null -ne $existing) { throw 'The issue branch already exists. Explicitly resume verified work.' }
    $tracking = "refs/remotes/$Remote/$IntegrationBranch"
    $null = Invoke-OnyxGit $RepositoryPath @('fetch', '--no-tags', '--', $Remote,
        "+refs/heads/${IntegrationBranch}:$tracking") $TimeoutSeconds
    $base = Invoke-OnyxGit $RepositoryPath @('rev-parse', '--verify', "$tracking^{commit}") $TimeoutSeconds
    Test-OnyxIntegrationBase $RepositoryPath $IntegrationBranch $base $TimeoutSeconds
    return @{ remote = $Remote; integrationBranch = $IntegrationBranch; issueBranch = $IssueBranch; baseSha = $base }
}

function Test-OnyxIntegrationBase {
    param([string]$RepositoryPath, [string]$IntegrationBranch, [string]$BaseSha, [int]$TimeoutSeconds)

    $matches = Invoke-OnyxGit $RepositoryPath @('show-ref', '--verify', '--quiet', "refs/heads/$IntegrationBranch") `
        $TimeoutSeconds -AllowMissing
    if ($null -ne $matches) {
        $ancestor = Invoke-OnyxGit $RepositoryPath @('merge-base', '--is-ancestor',
            "refs/heads/$IntegrationBranch", $BaseSha) $TimeoutSeconds -AllowMissing
        if ($null -eq $ancestor) { throw 'Local integration branch is ahead of or diverged from the fetched base.' }
    }
}

function Initialize-OnyxIssueBranch {
    param([Parameter(Mandatory)][string]$RepositoryPath,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Kickoff,
        [ValidateRange(1,600)][int]$TimeoutSeconds = 45)

    $integration = $Kickoff.integrationBranch
    $issue = $Kickoff.issueBranch
    $base = $Kickoff.baseSha
    if (!$integration -or !$issue -or $integration -ceq $issue -or
        $base -notmatch '^(?:[a-f0-9]{40}|[a-f0-9]{64})$') {
        throw 'The recorded Git kickoff is invalid.'
    }
    foreach ($branch in @($integration, $issue)) {
        if ($branch.StartsWith('-') -or $branch.StartsWith('@')) { throw 'Invalid Git branch.' }
        $null = Invoke-OnyxGit $RepositoryPath @('check-ref-format', "refs/heads/$branch") $TimeoutSeconds
    }
    if (Invoke-OnyxGit $RepositoryPath @('status', '--porcelain=v1', '--untracked-files=all') $TimeoutSeconds) {
        throw 'The worktree changed after Git kickoff inspection.'
    }

    $active = Invoke-OnyxGit $RepositoryPath @('branch', '--show-current') $TimeoutSeconds
    $head = Invoke-OnyxGit $RepositoryPath @('rev-parse', 'HEAD') $TimeoutSeconds
    if ($active -ceq $issue -and $head -ceq $base) { return $head }
    $existing = Invoke-OnyxGit $RepositoryPath @('show-ref', '--verify', '--quiet', "refs/heads/$issue") `
        $TimeoutSeconds -AllowMissing
    if ($null -ne $existing) { throw 'The issue branch needs manual reconciliation before switching.' }
    Test-OnyxIntegrationBase $RepositoryPath $integration $base $TimeoutSeconds
    $localBase = Invoke-OnyxGit $RepositoryPath @('show-ref', '--verify', '--quiet', "refs/heads/$integration") `
        $TimeoutSeconds -AllowMissing
    if ($null -eq $localBase) {
        $null = Invoke-OnyxGit $RepositoryPath @('switch', '-c', $integration, $base) $TimeoutSeconds
    }
    else {
        $null = Invoke-OnyxGit $RepositoryPath @('switch', '--no-guess', $integration) $TimeoutSeconds
        $null = Invoke-OnyxGit $RepositoryPath @('merge', '--ff-only', $base) $TimeoutSeconds
    }
    if ((Invoke-OnyxGit $RepositoryPath @('rev-parse', 'HEAD') $TimeoutSeconds) -cne $base) {
        throw 'The local integration branch does not match the verified base.'
    }
    $null = Invoke-OnyxGit $RepositoryPath @('switch', '-c', $issue, $base) $TimeoutSeconds
    if ((Invoke-OnyxGit $RepositoryPath @('branch', '--show-current') $TimeoutSeconds) -cne $issue -or
        (Invoke-OnyxGit $RepositoryPath @('rev-parse', 'HEAD') $TimeoutSeconds) -cne $base) {
        throw 'Verify the new branch and base before proceeding.'
    }
    return $base
}

function Get-OnyxLifecycleLocation {
    param([Parameter(Mandatory)][string]$RepositoryPath, [Parameter(Mandatory)][string]$IssueKey)

    $issue = ConvertTo-OnyxIssue $IssueKey
    if ($issue.site) { throw 'The lifecycle file requires a Jira key.' }
    $gitDirectory = & git -C $RepositoryPath rev-parse --absolute-git-dir
    if ($LASTEXITCODE -ne 0 -or !$gitDirectory) { throw 'Cannot resolve the verified Git worktree.' }
    return Join-Path $gitDirectory "onyxkit/lifecycle/$($issue.key).json"
}

function Find-OnyxLifecycle {
    param([Parameter(Mandatory)][string]$RepositoryPath, [Parameter(Mandatory)][string]$Repository,
        [Parameter(Mandatory)][string]$Branch)

    $directory = Split-Path -Parent (Get-OnyxLifecycleLocation $RepositoryPath 'ONYX-0')
    if (!(Test-Path -LiteralPath $directory -PathType Container)) { return $null }
    $matchesByBranch = @(
        foreach ($file in Get-ChildItem -LiteralPath $directory -Filter '*.json' -File) {
            $candidate = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
            if ($candidate['branch'] -ceq $Branch -and $candidate['repository'] -ceq $Repository) {
                Read-OnyxLifecycle $file.FullName $file.BaseName $Repository $Branch
            }
        }
    )
    if ($matchesByBranch.Count -gt 1) { throw 'Multiple Jira issues match this worktree branch. Pass an explicit issue.' }
    if ($matchesByBranch.Count -eq 1) { return $matchesByBranch[0] }
    return $null
}

function New-OnyxLifecycle {
    param([Parameter(Mandatory)][string]$IssueKey, [Parameter(Mandatory)][string]$IssueUrl,
        [Parameter(Mandatory)][string]$Repository, [Parameter(Mandatory)][string]$Branch,
        [Parameter(Mandatory)][string]$BaseSha, [ValidateSet('manual', 'semi', 'auto')][string]$Mode = 'auto')

    $key = (ConvertTo-OnyxIssue $IssueKey).key
    $issue = ConvertTo-OnyxIssue $IssueUrl
    if ($IssueKey -ine $key -or !$issue.site -or $issue.key -cne $key -or
        $BaseSha -notmatch '^(?:[a-f0-9]{40}|[a-f0-9]{64})$') {
        throw 'Lifecycle identity or base revision is invalid.'
    }
    & git check-ref-format --branch $Branch | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'The verified issue branch is invalid.' }
    return @{
        schemaVersion = 1; revision = 0; lifecycleId = [guid]::NewGuid().ToString('N')
        issueKey = $key; issueUrl = $issue.url; repository = $Repository; branch = $Branch; baseSha = $BaseSha
        mode = $Mode.ToLowerInvariant(); modeChanges = @()
        createdAt = [DateTimeOffset]::UtcNow.ToString('o'); completedAt = $null
        stage = 'StartBuild'; nextAction = 'Verify and establish issue branch'; pendingGate = $null
        artefacts = @{}; attempts = @(); usage = @(); receipts = @{}; reviews = @(); correctionCount = 0
        backlog = @()
    }
}

function Set-OnyxBacklog {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$RemainingIssues)

    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $null = $seen.Add($Record.issueUrl)
    $Record['backlog'] = @(
        foreach ($issue in $RemainingIssues) {
            $reference = ConvertTo-OnyxIssue $issue['url']
            if (!$reference.site -or !$seen.Add($reference.url)) {
                throw 'Backlog entries must be unique verified Jira issue URLs.'
            }
            $reference
        }
    )
}

function Get-OnyxLifecycleArchiveCandidate {
    param([Parameter(Mandatory)][string]$RepositoryPath, [ValidateRange(0,36500)][int]$CompletedDays,
        [DateTimeOffset]$Now = [DateTimeOffset]::UtcNow)

    $directory = Split-Path -Parent (Get-OnyxLifecycleLocation $RepositoryPath 'ONYX-0')
    if (!(Test-Path -LiteralPath $directory -PathType Container)) { return }
    $cutoff = $Now.AddDays(-$CompletedDays)
    foreach ($file in Get-ChildItem -LiteralPath $directory -Filter '*.json' -File) {
        $record = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
        if ($record['schemaVersion'] -ne 1 -or !(Test-OnyxDateEvidence $record['completedAt'] -RequireTime) -or
            $record['pendingGate'] -or !$record['attempts'] -or !$record['receipts'] -or
            @($record['attempts'] | Where-Object { !$_['closedAt'] -or !$_['commentId'] }).Count -or
            @($record['receipts'].Values | Where-Object { $_['state'] -cne 'confirmed' }).Count) { continue }
        $last = $record['attempts'][-1]
        $closure = $record['receipts']['closed-status']
        if (!$closure -or $closure['state'] -cne 'confirmed' -or $last['phase'] -cne 'EndBuild' -or
            $last['result'] -cne 'PASSED') { continue }
        if ([DateTimeOffset]$record['completedAt'] -le $cutoff) {
            [pscustomobject]@{ IssueKey = $record['issueKey']; CompletedAt = $record['completedAt']; Path = $file.FullName }
        }
    }
}

function Read-OnyxLifecycle {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$IssueKey,
        [Parameter(Mandatory)][string]$Repository, [Parameter(Mandatory)][string]$Branch,
        [string]$IssueUrl)

    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    $record = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json -AsHashtable
    $savedIssue = ConvertTo-OnyxIssue $record['issueUrl']
    $verifiedIssue = if ($IssueUrl) { ConvertTo-OnyxIssue $IssueUrl } else { $savedIssue }
    if ($record.schemaVersion -ne 1 -or $record.revision -lt 1 -or $record.lifecycleId -cnotmatch '^[a-f0-9]{32}$' -or
        $record.issueKey -cne $IssueKey -or $record.repository -cne $Repository -or $record.branch -cne $Branch -or
        !$savedIssue.site -or $savedIssue.key -cne $IssueKey -or $savedIssue.url -cne $verifiedIssue.url) {
        throw 'Lifecycle version or issue, repository and branch identity do not match.'
    }
    return $record
}

function Read-OnyxPendingKickoff {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$IssueUrl,
        [Parameter(Mandatory)][string]$Repository, [Parameter(Mandatory)][string]$CurrentBranch)

    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    $issue = ConvertTo-OnyxIssue $IssueUrl
    $candidate = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json -AsHashtable
    $record = Read-OnyxLifecycle $Path $issue.key $Repository $candidate['branch'] -IssueUrl $IssueUrl
    $receipt = $record.receipts['branch']
    if ($record.stage -cne 'StartBuild' -or !$receipt -or $receipt['state'] -cne 'pending') { return $null }
    $kickoff = $receipt['kickoff']
    if (!$kickoff -or $kickoff['baseSha'] -cne $record.baseSha -or $kickoff['issueBranch'] -cne $record.branch -or
        $CurrentBranch -cnotin @($receipt['previousBranch'], $kickoff['integrationBranch'], $record.branch)) {
        throw 'The current worktree does not match the recorded pending kickoff.'
    }
    return $record
}

function Save-OnyxLifecycle {
    param([Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Record)

    $directory = Split-Path -Parent $Path
    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $lease = [IO.File]::Open((Join-Path $directory 'state.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    $temporaryPath = Join-Path $directory ([guid]::NewGuid().ToString('N') + '.tmp')
    $revision = $Record.revision
    try {
        $current = Read-OnyxLifecycle $Path $Record.issueKey $Record.repository $Record.branch -IssueUrl $Record.issueUrl
        if ((!$current -and $revision -ne 0) -or
            ($current -and ($current.revision -ne $revision -or $current.lifecycleId -cne $Record.lifecycleId))) {
            throw 'Lifecycle record changed. Reload it and reconcile pending work before continuing.'
        }
        $active = @($Record.attempts | Where-Object { !$_['closedAt'] })
        if ($active.Count -gt 1) { throw 'Only one phase attempt can be active in a worktree.' }
        if ($active.Count -eq 1) {
            foreach ($file in Get-ChildItem -LiteralPath $directory -Filter '*.json' -File) {
                if ($file.FullName -eq [IO.Path]::GetFullPath($Path)) { continue }
                $other = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
                if ($other.schemaVersion -ne 1 -or @($other.attempts | Where-Object { !$_['closedAt'] }).Count) {
                    throw 'Another lifecycle has an active or unreadable phase in this worktree. Reconcile it first.'
                }
            }
        }
        $Record.revision = $revision + 1
        [IO.File]::WriteAllText($temporaryPath, (ConvertTo-Json -InputObject $Record -Depth 40 -WarningAction Stop))
        [IO.File]::Move($temporaryPath, $Path, $true)
    }
    catch {
        $Record.revision = $revision
        throw
    }
    finally {
        try { [IO.File]::Delete($temporaryPath) } finally { $lease.Dispose() }
    }
}

function Set-OnyxLifecycleMode {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][ValidateSet('manual','semi','auto')][string]$Mode)

    $Mode = $Mode.ToLowerInvariant()
    if ($Record.mode -ceq $Mode) { return }
    $Record.modeChanges += @{
        previous = $Record.mode; selected = $Mode; at = [DateTimeOffset]::UtcNow.ToString('o')
    }
    $Record.mode = $Mode
}

function New-OnyxPhaseAttempt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][string]$Phase, [System.Collections.IDictionary]$Route = @{})

    if ($Phase -cnotin $script:phaseOrder) { throw "Unknown stage: $Phase" }
    foreach ($previous in $Record.attempts) {
        if (!$previous.closedAt -or !$previous.commentId) {
            throw 'Reconcile the unfinished phase or its report before starting another attempt.'
        }
    }
    $attempt = @{
        id = [guid]::NewGuid().ToString('N'); phase = $Phase
        number = @($Record.attempts | Where-Object phase -CEQ $Phase).Count + 1
        startedAt = [DateTimeOffset]::UtcNow.ToString('o'); closedAt = $null
        requestedModel = $Route['model']; requestedEffort = $Route['effort']
        result = $null; commentId = $null
    }
    $attempt.marker = "OnyxKit/$($Record.lifecycleId)/$($attempt.id)"
    $Record.attempts += $attempt
    $Record.stage = $Phase
    return $attempt
}

function Get-OnyxReviewGate {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
        [Parameter(Mandatory)][ValidateSet('manual','semi','auto')][string]$Mode,
        [Parameter(Mandatory)][string]$Phase, [switch]$ClarifyWaived, [switch]$Mandatory)

    if ($Phase -cnotin $script:phaseOrder) { throw "Unknown stage: $Phase" }
    if ($Mandatory -or $Phase -cin $Policy.review.additionalAfter) { return "required:$Phase" }
    if ($Phase -eq 'EndBuild') { return $null }
    if ($Phase -eq 'Gitflow') { return 'engineering-review' }
    if ($Mode -eq 'manual') { return "manual:$Phase" }
    if ($Mode -eq 'semi' -and ($Phase -cin $Policy.review.semiAfter -or ($ClarifyWaived -and $Phase -eq 'Specify'))) {
        return "semi:$Phase"
    }
    return $null
}

function Test-OnyxDateEvidence {
    param($Value, [switch]$RequireTime)

    if ($Value -is [DateTimeOffset] -or $Value -is [datetime]) { return $true }
    if ($Value -isnot [string]) { return $false }
    if ($RequireTime -and $Value -cnotmatch '^\d{4}-\d{2}-\d{2}T.+(?:Z|[+-]\d{2}:\d{2})$') { return $false }
    if ($Value -cnotmatch '^\d{4}-\d{2}-\d{2}(?:$|T)') { return $false }
    $time = [DateTimeOffset]::MinValue
    return [DateTimeOffset]::TryParse($Value, [Globalization.CultureInfo]::InvariantCulture,
        [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$time)
}

function Test-OnyxReviewEvidence {
    param([System.Collections.IDictionary]$Evidence, [Parameter(Mandatory)][string]$Gate,
        [Parameter(Mandatory)][string]$CurrentRevision)

    return [bool]($Evidence -and $Evidence['gate'] -ceq $Gate -and $Evidence['decision'] -ceq 'approved' -and
        $Evidence['revision'] -ceq $CurrentRevision -and $Evidence['actor'] -is [string] -and
        ![string]::IsNullOrWhiteSpace($Evidence['actor']) -and $Evidence['reference'] -is [string] -and
        ![string]::IsNullOrWhiteSpace($Evidence['reference']) -and
        (Test-OnyxDateEvidence $Evidence['at'] -RequireTime))
}

function Get-OnyxCorrectiveAction {
    param([Parameter(Mandatory)][string]$TaskFingerprint,
        [System.Collections.IDictionary]$AnalysisEvidence, [switch]$CycleAuthorized, [switch]$Automatic,
        [ValidateRange(0,2147483647)][int]$CompletedCycles = 0,
        [ValidateRange(0,2147483647)][int]$MaximumAutomaticCycles = 2)

    if (!$CycleAuthorized -or ($Automatic -and $CompletedCycles -ge $MaximumAutomaticCycles)) { return 'Review' }
    if (!$AnalysisEvidence -or $AnalysisEvidence['tasks'] -cne $TaskFingerprint) { return 'Analyse' }
    if ($AnalysisEvidence['result'] -cne 'PASSED') { return 'Review' }
    return 'Implement'
}

function Select-OnyxJiraTransition {
    param([string]$Observed, [Parameter(Mandatory)][string]$Target,
        [Parameter(Mandatory)][string]$ClosedStatus, [object[]]$Transitions = @())

    if (!$Observed) { throw 'Jira status could not be confirmed.' }
    if ($Observed -ceq $Target) { return $null }
    if ($Observed -ceq $ClosedStatus) { throw "Closed issue cannot move from $Observed to $Target." }
    $matchesByDestination = @($Transitions | Where-Object { $_.destination -ceq $Target -and $_.id })
    if ($matchesByDestination.Count -ne 1) { throw "No unique transition from $Observed to $Target." }
    return $matchesByDestination[0].id
}

function Resolve-OnyxJiraReport {
    param([Parameter(Mandatory)][string]$Marker, [Parameter(Mandatory)][string]$PublisherId,
        [string]$MentionAccountId, [string]$RecordedCommentId, [switch]$Uncertain,
        [object[]]$ObservedComments = @())

    $matching = @($ObservedComments | Where-Object { $_['marker'] -ceq $Marker })
    if ($matching.Count -gt 1) { throw 'Multiple Jira comments match the attempt. Reconcile before continuing.' }
    if (!$matching.Count) {
        if ($Uncertain -or $RecordedCommentId) { throw 'The prior Jira comment outcome needs reconciliation.' }
        return @{ action = 'create'; commentId = $null }
    }

    $comment = $matching[0]
    if (!$comment['id'] -or $comment['publisherId'] -cne $PublisherId -or
        $comment['bodyMatches'] -isnot [bool] -or !$comment['bodyMatches'] -or
        ($RecordedCommentId -and $comment['id'] -cne $RecordedCommentId) -or
        ($MentionAccountId -and $MentionAccountId -cnotin $comment['nativeMentionIds'])) {
        throw 'The correlated Jira comment could not be verified.'
    }
    return @{ action = 'reuse'; commentId = $comment['id'] }
}

function Test-OnyxDeliveryAuthorization {
    param([Parameter(Mandatory)][ValidateSet('commit','push','pull-request','review-request','merge',
        'delete-branch','release','close')][string]$Action,
        [Parameter(Mandatory)][ValidateSet('manual','semi','auto')][string]$Mode,
        [switch]$Orchestrated, [switch]$RoutineAllowed, [switch]$ProjectPermits, [switch]$ExplicitAuthorization)

    return [bool]($ProjectPermits -and ($ExplicitAuthorization -or ($Orchestrated -and
        $RoutineAllowed -and $Mode -in 'semi','auto' -and $Action -in 'commit','push','pull-request')))
}

function Get-OnyxUsageEstimate {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Usage,
        [System.Collections.IDictionary]$Price, [System.Collections.IDictionary]$Exchange)

    $tokenFields = @('input', 'cached', 'output', 'reasoning')
    foreach ($field in $tokenFields) {
        $value = $Usage[$field]
        if ($null -ne $value -and ($value -isnot [int] -and $value -isnot [long] -or $value -lt 0)) {
            throw "Invalid measured token count: $field"
        }
    }
    if (($null -ne $Usage['cached'] -and $null -ne $Usage['input'] -and $Usage['cached'] -gt $Usage['input']) -or
        ($null -ne $Usage['reasoning'] -and $null -ne $Usage['output'] -and $Usage['reasoning'] -gt $Usage['output'])) {
        throw 'A token subset exceeds the corresponding measured count.'
    }

    $result = @{
        totalTokens = $null; estimatedAud = $null; priceSource = $null; priceDate = $null
        fxSource = $null; fxDate = $null; audPerNative = $null
    }
    if ($Usage['semantics'] -cne 'inclusive' -or $null -eq $Usage['input'] -or $null -eq $Usage['output']) {
        return $result
    }
    $result.totalTokens = [decimal]$Usage.input + [decimal]$Usage.output
    if ($null -eq $Usage['cached'] -or !$Price -or !$Usage['model'] -or !$Usage['tier'] -or
        $Price['model'] -cne $Usage['model'] -or $Price['tier'] -cne $Usage['tier'] -or
        $Price['source'] -isnot [string] -or [string]::IsNullOrWhiteSpace($Price['source']) -or
        !(Test-OnyxDateEvidence $Price['asOf']) -or $Price['currency'] -cnotmatch '^[A-Z]{3}$') {
        return $result
    }
    $rates = @{}
    foreach ($rate in @('inputRate', 'cachedRate', 'outputRate')) {
        $value = [decimal]0
        if (![decimal]::TryParse([string]$Price[$rate], [Globalization.NumberStyles]::Float,
            [Globalization.CultureInfo]::InvariantCulture, [ref]$value) -or $value -lt 0) { return $result }
        $rates[$rate] = $value
    }

    $factor = [decimal]1
    if ($Price.currency -cne 'AUD') {
        if (!$Exchange -or $Exchange['from'] -cne $Price.currency -or $Exchange['to'] -cne 'AUD' -or
            $Exchange['source'] -isnot [string] -or [string]::IsNullOrWhiteSpace($Exchange['source']) -or
            !(Test-OnyxDateEvidence $Exchange['asOf']) -or
            ![decimal]::TryParse([string]$Exchange['rate'], [Globalization.NumberStyles]::Float,
                [Globalization.CultureInfo]::InvariantCulture, [ref]$factor) -or $factor -le 0) {
            return $result
        }
        $result.fxSource = $Exchange.source
        $result.fxDate = $Exchange.asOf
    }

    $uncached = [decimal]$Usage.input - [decimal]$Usage.cached
    $native = ($uncached * $rates.inputRate + [decimal]$Usage.cached * $rates.cachedRate +
        [decimal]$Usage.output * $rates.outputRate) / 1000000
    $result.estimatedAud = $native * $factor
    $result.priceSource = $Price.source
    $result.priceDate = $Price.asOf
    $result.audPerNative = $factor
    return $result
}

function Measure-OnyxLifecycleUsage {
    param([Parameter(Mandatory)][AllowEmptyCollection()][string[]]$ExpectedScopes,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Measurements,
        [Parameter(Mandatory)][DateTimeOffset]$Cutoff)

    $expected = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($scope in $ExpectedScopes) {
        if (!$scope -or !$expected.Add($scope)) { throw 'Expected usage scopes must be nonempty and unique.' }
    }

    $tokenScopes = [Collections.Generic.Dictionary[string,decimal]]::new([StringComparer]::Ordinal)
    $pricedScopes = [Collections.Generic.Dictionary[string,decimal]]::new([StringComparer]::Ordinal)
    foreach ($measurement in $Measurements) {
        $scope = $measurement['scope']
        if (!$expected.Contains($scope) -or $measurement['overlaps'] -or
            !$measurement['cutoff'] -or [DateTimeOffset]$measurement['cutoff'] -gt $Cutoff) { continue }

        if ($null -ne $measurement['totalTokens']) {
            if ($tokenScopes.ContainsKey($scope) -and $tokenScopes[$scope] -ne $measurement.totalTokens) {
                throw 'Conflicting usage for the same measured scope.'
            }
            $tokenScopes[$scope] = [decimal]$measurement.totalTokens
        }
        if ($null -ne $measurement['estimatedAud']) {
            if ($pricedScopes.ContainsKey($scope) -and $pricedScopes[$scope] -ne $measurement.estimatedAud) {
                throw 'Conflicting costs for the same measured scope.'
            }
            $pricedScopes[$scope] = [decimal]$measurement.estimatedAud
        }
    }
    $tokenTotal = [decimal]0
    foreach ($tokens in $tokenScopes.Values) { $tokenTotal += $tokens }
    $audTotal = [decimal]0
    foreach ($cost in $pricedScopes.Values) { $audTotal += $cost }
    return @{
        expected = $expected.Count; tokenCoverage = $tokenScopes.Count; costCoverage = $pricedScopes.Count
        tokenSubtotal = if ($tokenScopes.Count) { $tokenTotal } else { $null }
        audSubtotal = if ($pricedScopes.Count) { $audTotal } else { $null }
        cutoff = $Cutoff.ToUniversalTime().ToString('o')
    }
}

Export-ModuleMember -Function ConvertTo-OnyxIssue, Resolve-OnyxBuildArguments, Get-OnyxLifecyclePolicy,
    Resolve-OnyxPhaseRoute, Get-OnyxIssueBranch, Get-OnyxGitKickoff, Initialize-OnyxIssueBranch,
    Get-OnyxLifecycleLocation, Find-OnyxLifecycle, New-OnyxLifecycle, Read-OnyxLifecycle, Read-OnyxPendingKickoff,
    Save-OnyxLifecycle,
    Set-OnyxBacklog, Get-OnyxLifecycleArchiveCandidate, Set-OnyxLifecycleMode, New-OnyxPhaseAttempt,
    Get-OnyxReviewGate, Test-OnyxReviewEvidence, Get-OnyxCorrectiveAction,
    Select-OnyxJiraTransition, Resolve-OnyxJiraReport, Test-OnyxDeliveryAuthorization,
    Get-OnyxUsageEstimate, Measure-OnyxLifecycleUsage
