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
    if ($policy.jira.site -and $policy.jira.site -cnotmatch '^(?:[a-zA-Z0-9](?:[a-zA-Z0-9.-]*[a-zA-Z0-9])?)$' -or
        ($null -ne $policy.jira.recipientAccountId -and
            ($policy.jira.recipientAccountId -isnot [string] -or !$policy.jira.recipientAccountId.Trim())) -or
        $policy.jira.useApprovedAssignee -isnot [bool] -or $policy.jira.mentionKickoff -isnot [bool] -or
        $policy.jira.mentionCloseout -isnot [bool] -or
        $policy.git.remote -isnot [string] -or $policy.git.remote -cnotmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]*$' -or
        $policy.git.integrationBranch -isnot [string] -or $policy.git.integrationBranch -cnotmatch '^[A-Za-z0-9._/-]+$' -or
        $policy.git.closureBranch -isnot [string] -or $policy.git.closureBranch -cnotmatch '^[A-Za-z0-9._/-]+$' -or
        $policy.models.Count -lt 1 -or $policy.phases.Count -ne $script:phaseOrder.Count -or
        $policy.review.semiAfter -isnot [array] -or $policy.review.additionalAfter -isnot [array] -or
        ($policy.usage.telemetry -isnot [string] -or !$policy.usage.telemetry.Trim()) -or
        ($null -ne $policy.usage.pricingPath -and $policy.usage.pricingPath -isnot [string]) -or
        ($null -ne $policy.usage.fxPath -and $policy.usage.fxPath -isnot [string])) {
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
    foreach ($workType in $policy.git.prefixes.Keys) {
        if ($workType -isnot [string] -or $workType -cnotmatch '^[A-Za-z][A-Za-z0-9 _-]*$' -or
            $policy.git.prefixes[$workType] -isnot [string] -or
            $policy.git.prefixes[$workType] -cnotmatch '^[a-z][a-z0-9-]*/$') {
            throw 'Invalid lifecycle policy values.'
        }
    }
    foreach ($profile in $policy.models.Keys) {
        if ($policy.models[$profile] -isnot [string] -or !$policy.models[$profile].Trim()) {
            throw 'Invalid lifecycle policy values.'
        }
    }
    foreach ($phase in $script:phaseOrder) {
        $route = $policy.phases[$phase]
        if (!$route -or !$policy.models.Contains($route.profile) -or $route.effort -isnot [string] -or
            $route.effort -cnotmatch '^[a-z][a-z0-9-]{0,31}$') { throw 'Invalid lifecycle policy values.' }
    }
    return $policy
}

function Resolve-OnyxPhaseRoute {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Policy,
        [Parameter(Mandatory)][string]$Phase, [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Catalogue,
        [System.Collections.IDictionary]$ApprovedAlternative)

    if ($Phase -cnotin $script:phaseOrder) { throw "Unknown stage: $Phase" }
    $route = $Policy.phases[$Phase]
    $model = $Policy.models[$route.profile]
    $match = @($Catalogue | Where-Object { $_.id -ceq $model -and $route.effort -cin $_.efforts })
    if ($match.Count -eq 1) {
        return @{ model = $model; effort = $route.effort; requestedModel = $model
            requestedEffort = $route.effort; approvedRoute = $null }
    }
    if (!$ApprovedAlternative -or !$ApprovedAlternative.model -or !$ApprovedAlternative.effort -or
        !$ApprovedAlternative.reference -or !$ApprovedAlternative.actor -or
        !(Test-OnyxDateEvidence $ApprovedAlternative.at -RequireTime)) {
        throw "Model or reasoning unavailable for $Phase. Obtain approval for an alternative."
    }
    $alternateMatch = @($Catalogue | Where-Object {
        $_.id -ceq $ApprovedAlternative.model -and $ApprovedAlternative.effort -cin $_.efforts
    })
    if ($alternateMatch.Count -ne 1) { throw "The approved alternative route is unavailable for $Phase." }
    return @{ model = $ApprovedAlternative.model; effort = $ApprovedAlternative.effort
        requestedModel = $model; requestedEffort = $route.effort
        approvedRoute = @{ model = $ApprovedAlternative.model; effort = $ApprovedAlternative.effort
            actor = $ApprovedAlternative.actor; reference = $ApprovedAlternative.reference; at = $ApprovedAlternative.at } }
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
            @($record['attempts'] | Where-Object {
                $reportReceipt = $_['report']
                !$_['closedAt'] -or !$_['commentId'] -or ($reportReceipt -and $reportReceipt['state'] -cne 'confirmed')
            }).Count -or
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

function Test-OnyxLifecycleRecord {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record)

    if ($Record['schemaVersion'] -ne 1 -or -not ($Record['revision'] -is [int] -or $Record['revision'] -is [long]) -or $Record['revision'] -lt 0 -or
        $Record['lifecycleId'] -cnotmatch '^[a-f0-9]{32}$' -or
        $Record['issueKey'] -cnotmatch '^[A-Z][A-Z0-9]+-\d+$' -or
        $Record['repository'] -isnot [string] -or [string]::IsNullOrWhiteSpace($Record['repository']) -or
        $Record['branch'] -isnot [string] -or $Record['baseSha'] -cnotmatch '^(?:[a-f0-9]{40}|[a-f0-9]{64})$' -or
        $Record['mode'] -cnotin @('manual','semi','auto') -or
        !(Test-OnyxDateEvidence $Record['createdAt'] -RequireTime) -or
        ($Record['completedAt'] -and !(Test-OnyxDateEvidence $Record['completedAt'] -RequireTime)) -or
        $Record['stage'] -cnotin $script:phaseOrder -or
        $Record['nextAction'] -isnot [string] -or [string]::IsNullOrWhiteSpace($Record['nextAction']) -or
        ($null -ne $Record['pendingGate'] -and $Record['pendingGate'] -isnot [string]) -or
        -not ($Record['correctionCount'] -is [int] -or $Record['correctionCount'] -is [long]) -or
        $Record['correctionCount'] -lt 0 -or $Record['backlog'] -isnot [array] -or $Record['modeChanges'] -isnot [array] -or
        $Record['attempts'] -isnot [array] -or $Record['receipts'] -isnot [System.Collections.IDictionary]) {
        throw 'Lifecycle record shape or required fields are invalid. Preserve it for recovery.'
    }
    $attemptIds = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($attempt in $Record['attempts']) {
        if ($attempt -isnot [System.Collections.IDictionary] -or $attempt['id'] -cnotmatch '^[a-f0-9]{32}$' -or
            !$attemptIds.Add($attempt['id']) -or $attempt['phase'] -cnotin $script:phaseOrder -or
            -not ($attempt['number'] -is [int] -or $attempt['number'] -is [long]) -or $attempt['number'] -lt 1 -or
            !(Test-OnyxDateEvidence $attempt['startedAt'] -RequireTime) -or
            ($attempt['closedAt'] -and !(Test-OnyxDateEvidence $attempt['closedAt'] -RequireTime))) {
            throw 'Lifecycle attempt shape is invalid. Preserve it for recovery.'
        }
        if ($attempt['report']) {
            $report = $attempt['report']
            if ($report['state'] -cnotin @('pending','confirmed') -or
                ($report['marker'] -and $attempt['marker'] -and $report['marker'] -cne $attempt['marker']) -or
                ($report['state'] -ceq 'confirmed' -and (!$report['commentId'] -or
                    !(Test-OnyxDateEvidence $report['confirmedAt'] -RequireTime)))) {
                throw 'Lifecycle report receipt shape is invalid. Preserve it for recovery.'
            }
        }
    }
    return $true
}

function Read-OnyxLifecycle {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$IssueKey,
        [Parameter(Mandatory)][string]$Repository, [Parameter(Mandatory)][string]$Branch,
        [string]$IssueUrl, [string]$BaseSha)

    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    try { $record = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json -AsHashtable -ErrorAction Stop }
    catch { throw 'Lifecycle JSON is malformed. Preserve it for operator recovery.' }
    if ($record['schemaVersion'] -ne 1) {
        throw 'Lifecycle version is unsupported. Preserve it for operator recovery.'
    }
    # These are unambiguous additive v1 fields; default them in memory only.
    if (!$record.Contains('attempts')) { $record['attempts'] = @() }
    if (!$record.Contains('receipts')) { $record['receipts'] = @{} }
    if (!$record.Contains('reviews')) { $record['reviews'] = @() }
    if (!$record.Contains('artefacts')) { $record['artefacts'] = @{} }
    if (!$record.Contains('usage')) { $record['usage'] = @() }
    if (!$record.Contains('modeChanges')) { $record['modeChanges'] = @() }
    if (!$record.Contains('completedAt')) { $record['completedAt'] = $null }
    if (!$record.Contains('correctionCount')) { $record['correctionCount'] = 0 }
    if (!$record.Contains('backlog')) { $record['backlog'] = @() }
    $null = Test-OnyxLifecycleRecord $record
    $savedIssue = ConvertTo-OnyxIssue $record['issueUrl']
    $verifiedIssue = if ($IssueUrl) { ConvertTo-OnyxIssue $IssueUrl } else { $savedIssue }
    if ($record.schemaVersion -ne 1 -or $record.revision -lt 1 -or $record.lifecycleId -cnotmatch '^[a-f0-9]{32}$' -or
        $record.issueKey -cne $IssueKey -or $record.repository -cne $Repository -or $record.branch -cne $Branch -or
        !$savedIssue.site -or $savedIssue.key -cne $IssueKey -or $savedIssue.url -cne $verifiedIssue.url -or
        ($BaseSha -and $record.baseSha -cne $BaseSha)) {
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
            ($current -and ($current.revision -ne $revision -or $current.lifecycleId -cne $Record.lifecycleId -or
                $current.baseSha -cne $Record.baseSha))) {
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
        $null = Test-OnyxLifecycleRecord $Record
        $json = ConvertTo-Json -InputObject $Record -Depth 40 -WarningAction Stop
        $stream = [IO.File]::Open($temporaryPath, 'CreateNew', 'Write', 'None')
        try {
            $bytes = [Text.UTF8Encoding]::new($false).GetBytes($json)
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Flush($true)
        }
        finally { $stream.Dispose() }
        [IO.File]::Move($temporaryPath, $Path, $true)
        $saved = Read-OnyxLifecycle $Path $Record.issueKey $Record.repository $Record.branch -IssueUrl $Record.issueUrl
        if ($saved.revision -ne $revision + 1 -or $saved.lifecycleId -cne $Record.lifecycleId) {
            throw 'Lifecycle atomic replacement could not be verified. Reread and reconcile before continuing.'
        }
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
        if (!$previous.closedAt -or !$previous.report -or $previous.report.state -cne 'confirmed' -or
            !$previous.report.commentId -or ($previous.commentId -and $previous.commentId -cne $previous.report.commentId)) {
            throw 'Reconcile the unfinished phase or its report before starting another attempt.'
        }
    }
    $attempt = @{
        id = [guid]::NewGuid().ToString('N'); phase = $Phase
        number = @($Record.attempts | Where-Object phase -CEQ $Phase).Count + 1
        startedAt = [DateTimeOffset]::UtcNow.ToString('o'); closedAt = $null
        requestedModel = if ($Route['requestedModel']) { $Route['requestedModel'] } else { $Route['model'] }
        requestedEffort = if ($Route['requestedEffort']) { $Route['requestedEffort'] } else { $Route['effort'] }
        approvedRoute = $Route['approvedRoute']
        result = $null; commentId = $null; actualModel = $null; actualEffort = $null
        report = $null; artefacts = @(); evidence = @(); blocker = $null; nextAction = $null; usageReference = $null
    }
    $attempt.marker = "OnyxKit/$($Record.lifecycleId)/$($attempt.id)"
    $Record.attempts += $attempt
    $Record.stage = $Phase
    return $attempt
}

function New-OnyxPhaseHandover {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$PassCriteria,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Prerequisites,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$NextAllowedActions)

    if (!$Record.lifecycleId -or !$Attempt.id -or $Attempt.closedAt -or
        @($Record.attempts | Where-Object { $_.id -ceq $Attempt.id -and !$_.closedAt }).Count -ne 1) {
        throw 'Handover requires a verified open attempt belonging to the lifecycle.'
    }
    $safeArtefacts = @(
        foreach ($entry in $Record.artefacts.GetEnumerator()) {
            $role = [string]$entry.Key
            if ($role.EndsWith('Sha', [StringComparison]::Ordinal)) { continue }
            $path = if ($entry.Value -is [string]) { $entry.Value } else { $entry.Value.path }
            $digest = if ($entry.Value -is [string]) { $Record.artefacts["${role}Sha"] } else { $entry.Value.fingerprint }
            if ($path -is [string] -and $path -notmatch '^(?:[A-Za-z]:|/|\\)' -and
                $path -notmatch '(^|[\\/])\.\.?([\\/]|$)' -and
                $digest -match '^(?:[a-f0-9]{40}|[a-f0-9]{64})$') {
                @{ role = $role; path = $path; fingerprint = $digest; producer = if ($entry.Value -is [string]) { $null } else { $entry.Value.producer } }
            }
        }
    )
    $currentFingerprints = @{}
    foreach ($entry in $Record.artefacts.GetEnumerator()) {
        if ($entry.Value -is [System.Collections.IDictionary] -and $entry.Value.fingerprint) {
            $currentFingerprints[[string]$entry.Key] = $entry.Value.fingerprint
        }
        elseif ($entry.Value -is [string] -and $Record.artefacts["$($entry.Key)Sha"]) {
            $currentFingerprints[[string]$entry.Key] = $Record.artefacts["$($entry.Key)Sha"]
        }
    }
    $evidenceIndex = @{}
    foreach ($review in @($Record.reviews)) { if ($review.id) { $evidenceIndex[$review.id] = $review } }
    $approvedDecisions = @(
        foreach ($review in @($Record.reviews)) {
            if ($review.decision -ceq 'approved' -and $review.gate -and
                (Test-OnyxReviewEvidence $review $review.gate ([string]$review['revision']) `
                    -CurrentFingerprints $currentFingerprints -EvidenceById $evidenceIndex)) {
                Get-OnyxReviewEvidenceProjection $review
            }
        }
    )
    return @{
        contractVersion = 1; lifecycleId = $Record.lifecycleId; attemptId = $Attempt.id
        attemptNumber = $Attempt.number; correlationMarker = $Attempt.marker; phase = $Attempt.phase
        issueKey = $Record.issueKey; issueUrl = $Record.issueUrl; repository = $Record.repository
        branch = $Record.branch; baseSha = $Record.baseSha; executionMode = $Record.mode
        requestedRoute = @{ model = $Attempt.requestedModel; effort = $Attempt.requestedEffort }
        approvedRoute = $Attempt.approvedRoute
        artefacts = $safeArtefacts; approvedDecisions = $approvedDecisions
        constraints = @('No lifecycle writes', 'No external writes without parent authorization')
        passCriteria = @($PassCriteria | ForEach-Object { @{ id = $_.id } })
        prerequisites = @($Prerequisites | ForEach-Object { @{ id = $_.id; required = [bool]$_.required } })
        nextAllowedActions = @($NextAllowedActions | Where-Object { $_ -is [string] })
    }
}

function Test-OnyxPhaseOutcome {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Outcome,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [switch]$AllowSkipped, [switch]$ApprovedAlternateRoute,
        [string[]]$RequiredHooks = @(), [string[]]$RequiredCriteria = @(),
        [System.Collections.IDictionary]$CurrentFingerprints = @{})

    if ($Outcome.contractVersion -ne 1 -or $Outcome.lifecycleId -cne $Record.lifecycleId -or
        $Outcome.attemptId -cne $Attempt.id -or $Outcome.correlationMarker -cne $Attempt.marker -or
        $Outcome.phase -cne $Attempt.phase -or
        $Outcome.result -cnotin @('PASSED','FAILED','BLOCKED','NEEDS_REVIEW','SKIPPED')) { return $false }
    if ($Outcome.requestedRoute.model -cne $Attempt.requestedModel -or
        $Outcome.requestedRoute.effort -cne $Attempt.requestedEffort) { return $false }
    if (!$Outcome.actualRoute -or [string]::IsNullOrWhiteSpace($Outcome.actualRoute.model) -or
        [string]::IsNullOrWhiteSpace($Outcome.actualRoute.effort)) { return $false }
    $sameRoute = $Outcome.actualRoute.model -ceq $Attempt.requestedModel -and
        $Outcome.actualRoute.effort -ceq $Attempt.requestedEffort
    if (!$sameRoute -and (!$ApprovedAlternateRoute -or !$Attempt.approvedRoute -or
        $Attempt.approvedRoute.model -cne $Outcome.actualRoute.model -or
        $Attempt.approvedRoute.effort -cne $Outcome.actualRoute.effort)) { return $false }
    if ($Outcome.result -ceq 'SKIPPED' -and !$AllowSkipped) { return $false }
    if ($Outcome.result -ceq 'PASSED') {
        if (@($Outcome.evidence).Count -eq 0) { return $false }
        foreach ($criterion in @($Outcome.evidence)) {
            if (!$criterion.check -or $criterion.result -cne 'PASSED' -or !$criterion.fingerprints) { return $false }
            foreach ($fingerprint in $criterion.fingerprints.GetEnumerator()) {
                if ($fingerprint.Value -notmatch '^(?:[a-f0-9]{40}|[a-f0-9]{64})$' -or
                    ($CurrentFingerprints.Contains($fingerprint.Key) -and
                        $CurrentFingerprints[$fingerprint.Key] -cne $fingerprint.Value)) { return $false }
            }
        }
        foreach ($criterion in $RequiredCriteria) {
            if (@($Outcome.evidence | Where-Object { $_.check -ceq $criterion -and $_.result -ceq 'PASSED' -and $_.fingerprints }).Count -ne 1) {
                return $false
            }
        }
        $previousOrder = 0
        foreach ($hook in $RequiredHooks) {
            $matching = @($Outcome.hooks | Where-Object { $_.name -ceq $hook -and $_.result -ceq 'PASSED' })
            if ($matching.Count -ne 1 -or $matching[0].order -le $previousOrder) {
                return $false
            }
            $previousOrder = $matching[0].order
        }
        if (@($Outcome.hooks | Where-Object { $_.result -cne 'PASSED' }).Count) { return $false }
    }
    return $true
}

function Get-OnyxPublicPhaseEvidence {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attempt)

    return @{ lifecycleId = $Record.lifecycleId; issueKey = $Record.issueKey; phase = $Attempt.phase
        attemptId = $Attempt.id; result = $Attempt.result; artefacts = @($Attempt.artefacts | ForEach-Object {
            @{ role = $_.role; path = $_.path; fingerprint = $_.fingerprint }
        }); evidence = @($Attempt.evidence | ForEach-Object {
            @{ check = $_.check; result = $_.result }
        }) }
}

function Complete-OnyxPhaseAttempt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Outcome,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$ParentNextAction,
        [string]$ParentBlocker, [switch]$AllowSkipped, [switch]$ApprovedAlternateRoute,
        [string[]]$RequiredHooks = @(), [string[]]$RequiredCriteria = @(),
        [System.Collections.IDictionary]$CurrentFingerprints = @{})

    if (@($Record.attempts | Where-Object { $_.id -ceq $Attempt.id -and !$_.closedAt }).Count -ne 1 -or
        !(Test-OnyxPhaseOutcome $Outcome $Record $Attempt -AllowSkipped:$AllowSkipped `
            -ApprovedAlternateRoute:$ApprovedAlternateRoute -RequiredHooks $RequiredHooks `
            -RequiredCriteria $RequiredCriteria -CurrentFingerprints $CurrentFingerprints)) {
        throw 'Phase outcome is incomplete, stale, or does not match the open attempt.'
    }
    foreach ($artefact in @($Outcome.artefacts)) {
        if (!$artefact.path -or $artefact.path -match '^(?:[A-Za-z]:|/|\\)' -or
            $artefact.path -match '(^|[\\/])\.\.?([\\/]|$)' -or
            $artefact.fingerprint -notmatch '^(?:[a-f0-9]{40}|[a-f0-9]{64})$') {
            throw 'Phase outcome contains an unsafe artefact path or fingerprint.'
        }
    }
    $Attempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
    $Attempt.result = $Outcome.result
    $Attempt.artefacts = @($Outcome.artefacts)
    $Attempt.evidence = @($Outcome.evidence)
    $Attempt.blocker = $ParentBlocker
    $Attempt.nextAction = $ParentNextAction
    $Attempt.actualModel = $Outcome.actualRoute.model
    $Attempt.actualEffort = $Outcome.actualRoute.effort
    $Attempt.usageReference = $Outcome.usageReference
    return $Attempt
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
        [Parameter(Mandatory)][AllowEmptyString()][string]$CurrentRevision,
        [System.Collections.IDictionary]$CurrentFingerprints,
        [System.Collections.IDictionary]$EvidenceById = @{})

    $revisionCurrent = $Evidence -and $Evidence['revision'] -ceq $CurrentRevision
    $fingerprintBound = $Evidence -and $Evidence['inputFingerprints'] -and $CurrentFingerprints
    $valid = [bool]($Evidence -and $Evidence['gate'] -ceq $Gate -and $Evidence['decision'] -ceq 'approved' -and
        ($revisionCurrent -or $fingerprintBound) -and $Evidence['actor'] -is [string] -and
        ![string]::IsNullOrWhiteSpace($Evidence['actor']) -and $Evidence['reference'] -is [string] -and
        ![string]::IsNullOrWhiteSpace($Evidence['reference']) -and
        (Test-OnyxDateEvidence $Evidence['at'] -RequireTime))
    if (!$valid) { return $false }
    if ($Evidence['inputFingerprints'] -or $Evidence['dependsOn']) {
        if (!$CurrentFingerprints -or !(Test-OnyxEvidenceCurrent $Evidence $CurrentFingerprints $EvidenceById)) { return $false }
    }
    return $true
}

function Test-OnyxEvidenceCurrent {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Evidence,
        [Parameter(Mandatory)][System.Collections.IDictionary]$CurrentFingerprints,
        [System.Collections.IDictionary]$EvidenceById = @{},
        [string[]]$Visited = @())

    $id = $Evidence['id']
    if ($id -and $id -cin $Visited) { return $false }
    if ($id) { $Visited += $id }
    $inputs = $Evidence['inputFingerprints']
    if ($inputs -isnot [System.Collections.IDictionary] -or !$inputs.Count) { return $false }
    foreach ($entry in $inputs.GetEnumerator()) {
        if (!$CurrentFingerprints.Contains($entry.Key) -or $CurrentFingerprints[$entry.Key] -cne $entry.Value) { return $false }
    }
    $dependencies = $Evidence['dependsOn']
    if ($null -eq $dependencies) { $dependencies = @() }
    if ($dependencies -isnot [array] -and $dependencies -isnot [System.Collections.IList]) { return $false }
    foreach ($dependencyId in $dependencies) {
        if ($dependencyId -isnot [string] -or [string]::IsNullOrWhiteSpace($dependencyId)) { return $false }
        if (!$EvidenceById.Contains($dependencyId) -or
            !(Test-OnyxEvidenceCurrent $EvidenceById[$dependencyId] $CurrentFingerprints $EvidenceById $Visited)) {
            return $false
        }
    }
    return $true
}

function Get-OnyxReviewEvidenceProjection {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Evidence)

    $fingerprints = @{}
    if ($Evidence['inputFingerprints'] -is [System.Collections.IDictionary]) {
        foreach ($entry in $Evidence['inputFingerprints'].GetEnumerator()) { $fingerprints[[string]$entry.Key] = [string]$entry.Value }
    }
    return @{ gate = $Evidence['gate']; decision = $Evidence['decision']; result = $Evidence['result']
        actor = $Evidence['actor']; reference = $Evidence['reference']; at = $Evidence['at']; attemptId = $Evidence['attemptId']
        inputFingerprints = $fingerprints }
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

function New-OnyxJiraReportReceipt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][string]$IssueId, [Parameter(Mandatory)][string]$Body,
        [Parameter(Mandatory)][ValidateSet('adf','html','markdown','plain')][string]$ContentFormat,
        [Parameter(Mandatory)][string]$PublisherId, [string]$MentionAccountId,
        [string]$ExpectedJiraStatus, [ValidateSet('PASSED','FAILED','BLOCKED','NEEDS_REVIEW','SKIPPED')][string]$ExpectedOutcome)

    if (!$Attempt.id -or !$Attempt.marker -or !$IssueId -or !$PublisherId -or !$Body) {
        throw 'A phase report receipt requires verified attempt, issue, body and publisher identity.'
    }
    if ($Attempt['report']) {
        $receipt = $Attempt['report']
        if ($receipt.marker -cne $Attempt.marker -or $receipt.issueId -cne $IssueId -or
            $receipt.publisherId -cne $PublisherId -or $receipt.body -cne $Body -or
            $receipt.contentFormat -cne $ContentFormat -or
            ($ExpectedJiraStatus -and $receipt['expectedJiraStatus'] -and $receipt['expectedJiraStatus'] -cne $ExpectedJiraStatus) -or
            ($ExpectedOutcome -and $receipt['expectedOutcome'] -and $receipt['expectedOutcome'] -cne $ExpectedOutcome) -or
            ($MentionAccountId -and $receipt['mentionAccountId'] -and $receipt['mentionAccountId'] -cne $MentionAccountId)) {
            throw 'The saved report intent differs from the current request. Reconcile it before changing the report.'
        }
        if (!$receipt['preparedAt']) { $receipt['preparedAt'] = [DateTimeOffset]::UtcNow.ToString('o') }
        if (!$receipt.Contains('writeRequestedAt')) { $receipt.writeRequestedAt = $null }
        if (!$receipt.Contains('writeOutcomeUnknown')) { $receipt.writeOutcomeUnknown = [bool]$Attempt.commentId }
        return $receipt
    }
    $legacyPending = [bool]$Attempt.commentId
    $receipt = @{ state = 'pending'; issueId = $IssueId; marker = $Attempt.marker; body = $Body
        contentFormat = $ContentFormat; publisherId = $PublisherId; mentionAccountId = $MentionAccountId
        expectedJiraStatus = $ExpectedJiraStatus; expectedOutcome = $ExpectedOutcome
        preparedAt = [DateTimeOffset]::UtcNow.ToString('o')
        writeRequestedAt = $null; writeOutcomeUnknown = $legacyPending
        verifiedIncompleteAt = $null; verifiedIncompleteReference = $null
        commentId = $Attempt.commentId; confirmedAt = $null; observedJiraStatus = $null
        observedOutcome = $null; verifiedMentionAccountId = $null }
    $Attempt.report = $receipt
    return $receipt
}

function Set-OnyxJiraReportWriteRequested {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Attempt)

    $receipt = $Attempt.report
    if (!$receipt -or $receipt.state -cne 'pending') { throw 'Persist a pending report receipt before requesting a Jira write.' }
    if ($receipt.writeRequestedAt -or $receipt.writeOutcomeUnknown) { throw 'The Jira write outcome is unresolved; read back before another request.' }
    $receipt.writeRequestedAt = [DateTimeOffset]::UtcNow.ToString('o')
    return $receipt
}

function Set-OnyxJiraReportVerifiedIncomplete {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][ValidateSet('verified-no-match')][string]$ReadbackResult,
        [Parameter(Mandatory)][string]$ReadbackReference,
        [Parameter(Mandatory)][string]$VerifiedAt)

    $receipt = $Attempt.report
    if (!$receipt -or $receipt.state -cne 'pending' -or !$receipt.writeRequestedAt -and !$receipt.writeOutcomeUnknown -or
        !(Test-OnyxDateEvidence $VerifiedAt -RequireTime) -or [string]::IsNullOrWhiteSpace($ReadbackReference)) {
        throw 'A pending report needs authoritative evidence of no effect before retry is allowed.'
    }
    if ($receipt.writeRequestedAt -and [DateTimeOffset]$VerifiedAt -lt [DateTimeOffset]$receipt.writeRequestedAt) {
        throw 'No-effect evidence predates the saved Jira write intent.'
    }
    $receipt.verifiedIncompleteAt = $VerifiedAt
    $receipt.verifiedIncompleteReference = $ReadbackReference
    $receipt.writeRequestedAt = $null
    $receipt.writeOutcomeUnknown = $false
    return $receipt
}

function New-OnyxExternalReceipt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][ValidateSet('jira-status','jira-comment','git-branch','git-commit','pull-request','merge','closure')][string]$Type,
        [Parameter(Mandatory)][string]$Target, [Parameter(Mandatory)][string]$DesiredOperation,
        [string]$OperationId = [guid]::NewGuid().ToString('N'))

    if ($OperationId -cnotmatch '^[a-f0-9]{32}$' -or !$Target.Trim() -or !$DesiredOperation.Trim()) {
        throw 'External operation identity, target and desired operation are required.'
    }
    if ($Record.receipts.Contains($OperationId)) {
        $saved = $Record.receipts[$OperationId]
        if ($saved.type -cne $Type -or $saved.target -cne $Target -or $saved.desiredOperation -cne $DesiredOperation) {
            throw 'Operation identity was reused for a different external effect.'
        }
        return $saved
    }
    $receipt = @{ operationId = $OperationId; marker = "OnyxKit/$($Record.lifecycleId)/$OperationId"
        type = $Type; target = $Target; desiredOperation = $DesiredOperation
        preparedAt = [DateTimeOffset]::UtcNow.ToString('o'); writeRequestedAt = $null
        writeOutcomeUnknown = $false; state = 'pending'; outcome = $null; reference = $null
        verifiedIncompleteAt = $null; verifiedIncompleteReference = $null }
    $Record.receipts[$OperationId] = $receipt
    return $receipt
}

function Set-OnyxExternalWriteRequested {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Receipt)

    if ($Receipt.state -cne 'pending' -or $Receipt.writeRequestedAt -or $Receipt.writeOutcomeUnknown) {
        throw 'Resolve the pending external operation before requesting another write.'
    }
    $Receipt.writeRequestedAt = [DateTimeOffset]::UtcNow.ToString('o')
    return $Receipt
}

function Resolve-OnyxExternalReceipt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Receipt,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$AuthoritativeReadback)

    if ($Receipt.state -ceq 'confirmed') { return @{ action = 'reuse'; reference = $Receipt.reference } }
    $matches = @($AuthoritativeReadback | Where-Object {
        $_.operationId -ceq $Receipt.operationId -and $_.marker -ceq $Receipt.marker -and
        $_.target -ceq $Receipt.target -and $_.desiredOperation -ceq $Receipt.desiredOperation
    })
    if ($matches.Count -gt 1) { throw 'Multiple external effects match this operation. Reconcile manually.' }
    if ($matches.Count -eq 1) {
        if (!$matches[0].outcome -or !$matches[0].reference) { throw 'Authoritative readback is incomplete.' }
        $Receipt.state = 'confirmed'; $Receipt.outcome = $matches[0].outcome; $Receipt.reference = $matches[0].reference
        $Receipt.writeOutcomeUnknown = $false
        return @{ action = 'reuse'; reference = $Receipt.reference }
    }
    if ($Receipt.writeRequestedAt -or $Receipt.writeOutcomeUnknown) {
        throw 'External operation outcome is unresolved; obtain authoritative no-effect evidence before retry.'
    }
    if ($Receipt.verifiedIncompleteReference) { return @{ action = 'retry'; reference = $Receipt.verifiedIncompleteReference } }
    return @{ action = 'create'; reference = $null }
}

function Set-OnyxExternalVerifiedIncomplete {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Receipt,
        [Parameter(Mandatory)][ValidateSet('verified-no-match')][string]$ReadbackResult,
        [Parameter(Mandatory)][string]$Reference, [Parameter(Mandatory)][string]$VerifiedAt)

    if ($Receipt.state -cne 'pending' -or (!$Receipt.writeRequestedAt -and !$Receipt.writeOutcomeUnknown) -or
        !$Reference.Trim() -or !(Test-OnyxDateEvidence $VerifiedAt -RequireTime)) {
        throw 'A pending external operation needs authoritative evidence of no effect before retry.'
    }
    if ($Receipt.writeRequestedAt -and [DateTimeOffset]$VerifiedAt -lt [DateTimeOffset]$Receipt.writeRequestedAt) {
        throw 'No-effect evidence predates the saved external write intent.'
    }
    $Receipt.writeRequestedAt = $null; $Receipt.writeOutcomeUnknown = $false
    $Receipt.verifiedIncompleteAt = $VerifiedAt; $Receipt.verifiedIncompleteReference = $Reference
    return $Receipt
}

function Resolve-OnyxJiraReportReceipt {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][string]$ObservedIssueId,
        [Parameter(Mandatory)][string]$PublisherId,
        [string]$MentionAccountId, [string]$ObservedJiraStatus, [string]$ObservedOutcome,
        [object[]]$ObservedComments = @())

    $receipt = $Attempt.report
    if (!$receipt -or $receipt.issueId -cne $ObservedIssueId -or $receipt.publisherId -cne $PublisherId -or
        $receipt.marker -cne $Attempt.marker -or $receipt.state -cnotin @('pending','confirmed')) {
        throw 'Jira report receipt identity or state is invalid.'
    }
    if ($MentionAccountId -and $receipt['mentionAccountId'] -and $MentionAccountId -cne $receipt['mentionAccountId']) {
        throw 'The requested native mention differs from the saved report intent.'
    }
    $expectedMention = $receipt['mentionAccountId']
    $resolution = Resolve-OnyxJiraReport -Marker $receipt.marker -PublisherId $PublisherId `
        -MentionAccountId $expectedMention -RecordedCommentId $receipt.commentId `
        -Uncertain:([bool]($receipt.writeRequestedAt -or $receipt.writeOutcomeUnknown)) -ObservedComments $ObservedComments
    if ($resolution.action -ceq 'reuse') {
        if ($receipt.commentId -and $receipt.commentId -cne $resolution.commentId) {
            throw 'Jira report readback conflicts with the saved comment identity.'
        }
        if ($ObservedJiraStatus) {
            if (!$receipt['expectedJiraStatus'] -or $receipt['expectedJiraStatus'] -cne $ObservedJiraStatus) {
                throw 'Observed Jira status does not match the saved redacted report.'
            }
            if ($receipt.observedJiraStatus -and $receipt.observedJiraStatus -cne $ObservedJiraStatus) {
                throw 'Observed Jira status conflicts with the saved report receipt.'
            }
            $receipt.observedJiraStatus = $ObservedJiraStatus
        }
        if ($ObservedOutcome) {
            if (!$receipt['expectedOutcome'] -or $receipt['expectedOutcome'] -cne $ObservedOutcome) {
                throw 'Observed outcome does not match the saved redacted report.'
            }
            if ($receipt.observedOutcome -and $receipt.observedOutcome -cne $ObservedOutcome) {
                throw 'Observed outcome conflicts with the saved report receipt.'
            }
            $receipt.observedOutcome = $ObservedOutcome
        }
        $receipt.state = 'confirmed'
        $receipt.commentId = $resolution.commentId
        if (!$receipt.confirmedAt) { $receipt.confirmedAt = [DateTimeOffset]::UtcNow.ToString('o') }
        $receipt.verifiedMentionAccountId = if ($expectedMention) { $expectedMention } else { $null }
        $receipt.writeOutcomeUnknown = $false
        $Attempt.commentId = $resolution.commentId
    }
    return $resolution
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
        totalTokens = $null; nativeCost = $null; estimatedAud = $null; priceSource = $null; priceDate = $null
        fxSource = $null; fxDate = $null; fxDirection = $null; fxTransform = $null; audPerNative = $null
    }
    if ($Usage['semantics'] -cne 'inclusive' -or $null -eq $Usage['input'] -or $null -eq $Usage['output']) {
        return $result
    }
    $result.totalTokens = [decimal]$Usage.input + [decimal]$Usage.output
    if ($null -eq $Usage['cached'] -or !$Price -or !$Usage['model'] -or !$Usage['tier'] -or
        $Price['model'] -cne $Usage['model'] -or $Price['tier'] -cne $Usage['tier'] -or
        $Price['source'] -isnot [string] -or [string]::IsNullOrWhiteSpace($Price['source']) -or
        !(Test-OnyxDateEvidence $Price['asOf']) -or $Price['currency'] -cnotmatch '^[A-Z]{3}$' -or
        ($Price.Contains('qualifiers') -and @($Price.qualifiers).Count -gt 0)) {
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
        if ($Exchange.direction -ceq 'native-to-AUD') { $result.fxTransform = 'none' }
        elseif ($Exchange.direction -ceq 'native-per-AUD' -and $Exchange.transform -ceq 'reciprocal') {
            $factor = [decimal]1 / $factor
            $result.fxTransform = 'reciprocal'
        }
        else { return $result }
        $result.fxDirection = $Exchange.direction
        $result.fxSource = $Exchange.source
        $result.fxDate = $Exchange.asOf
    }

    $uncached = [decimal]$Usage.input - [decimal]$Usage.cached
    $native = ($uncached * $rates.inputRate + [decimal]$Usage.cached * $rates.cachedRate +
        [decimal]$Usage.output * $rates.outputRate) / 1000000
    $result.nativeCost = $native
    $result.estimatedAud = $native * $factor
    $result.priceSource = $Price.source
    $result.priceDate = $Price.asOf
    $result.audPerNative = $factor
    return $result
}

function ConvertTo-OnyxUsageComparableValue {
    param([AllowNull()][object]$Value, [string]$Name)

    if ($null -eq $Value) { return $null }
    if ($Value -is [System.Collections.IDictionary]) {
        $normalized = [ordered]@{}
        foreach ($key in @($Value.Keys | ForEach-Object { [string]$_ } | Sort-Object -CaseSensitive)) {
            $normalized[$key] = ConvertTo-OnyxUsageComparableValue $Value[$key] $key
        }
        return $normalized
    }
    if ($Value -is [array]) {
        $normalizedItems = @()
        foreach ($item in $Value) { $normalizedItems += ,(ConvertTo-OnyxUsageComparableValue $item $Name) }
        return ,$normalizedItems
    }
    if ($Name -cin @('startedAt','finishedAt','cutoff','timestamp') -and
        ($Value -is [DateTimeOffset] -or $Value -is [DateTime])) {
        return [string]([DateTimeOffset]$Value).UtcTicks
    }
    if ($Name -cin @('startedAt','finishedAt','cutoff','timestamp') -and $Value -is [string]) {
        $parsed = [DateTimeOffset]::MinValue
        if ([DateTimeOffset]::TryParse($Value, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsed)) {
            return [string]$parsed.UtcTicks
        }
    }
    return $Value
}

function Test-OnyxUsageEquivalent {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Left,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Right)

    $leftJson = ConvertTo-Json -InputObject (ConvertTo-OnyxUsageComparableValue $Left '') -Depth 30 -Compress
    $rightJson = ConvertTo-Json -InputObject (ConvertTo-OnyxUsageComparableValue $Right '') -Depth 30 -Compress
    return $leftJson -ceq $rightJson
}

function Set-OnyxPhaseAttemptUsage {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attempt,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Observation,
        [System.Collections.IDictionary]$Price, [System.Collections.IDictionary]$Exchange)

    if (@($Record.attempts | Where-Object { $_.id -ceq $Attempt.id }).Count -ne 1 -or
        $Attempt.phase -cnotin $script:phaseOrder) { throw 'Usage must match one retained lifecycle phase attempt.' }
    # Work on a copy; snapshot selection must not rewrite caller-owned evidence.
    $Observation = @{} + $Observation
    if ($Observation['snapshots'] -is [array]) {
        $sourceSemantics = $Observation['semantics']
        $eligible = @($Observation['snapshots'] | Where-Object {
            $_.timestamp -and (Test-OnyxDateEvidence $_.timestamp -RequireTime) -and
            [DateTimeOffset]$_.timestamp -le [DateTimeOffset]$Observation['cutoff']
        } | Sort-Object { [DateTimeOffset]$_.timestamp })
        if ($eligible.Count) {
            $snapshot = $eligible[-1]
            $sameTime = @($eligible | Where-Object { [DateTimeOffset]$_.timestamp -eq [DateTimeOffset]$snapshot.timestamp })
            foreach ($other in $sameTime) {
                if (!(Test-OnyxUsageEquivalent $snapshot $other)) {
                    throw 'Conflicting cumulative snapshots share the same timestamp.'
                }
            }
            foreach ($name in @('input','cached','output','reasoning','semantics')) { $Observation[$name] = $null }
            $Observation['semantics'] = $sourceSemantics
            foreach ($name in @('input','cached','output','reasoning','semantics')) {
                if ($snapshot.Contains($name)) { $Observation[$name] = $snapshot[$name] }
            }
        }
        else { foreach ($name in @('input','cached','output','reasoning')) { $Observation[$name] = $null } }
    }
    foreach ($field in @('startedAt','finishedAt','cutoff')) {
        if ($Observation[$field] -and !(Test-OnyxDateEvidence $Observation[$field] -RequireTime)) {
            throw "Usage $field must be a UTC timestamp."
        }
    }
    if ($Observation['startedAt'] -and $Observation['finishedAt'] -and
        [DateTimeOffset]$Observation['finishedAt'] -lt [DateTimeOffset]$Observation['startedAt']) {
        throw 'Usage finish precedes its start.'
    }
    $estimate = Get-OnyxUsageEstimate @{
        semantics = $Observation['semantics']; input = $Observation['input']; cached = $Observation['cached']
        output = $Observation['output']; reasoning = $Observation['reasoning']
        model = $Observation['actualModel']; tier = $Observation['serviceTier']
    } $Price $Exchange
    $known = @(@('input','cached','output','reasoning') | Where-Object { $null -ne $Observation[$_] })
    $usageCoverage = if ($known.Count -eq 4 -and $Observation['semantics'] -ceq 'inclusive') { 'Measured' }
        elseif ($known.Count) { 'Partial' } else { 'Unavailable' }
    $costCoverage = if ($null -ne $estimate.estimatedAud) { 'Estimated' }
        elseif ($null -ne $estimate.totalTokens) { 'Unavailable' } else { 'Unavailable' }
    $candidate = @{
        scope = $Attempt.id; phaseAttemptId = $Attempt.id; phase = $Attempt.phase; attempt = $Attempt.number
        status = $(if ($Attempt.result) { $Attempt.result } else { 'Unknown' })
        requestedModel = $Attempt.requestedModel; actualModel = $Observation['actualModel']
        serviceTier = $Observation['serviceTier']; reasoningEffort = $Attempt.actualEffort
        startedAt = $Observation['startedAt']; finishedAt = $Observation['finishedAt']; cutoff = $Observation['cutoff']
        source = $Observation['source']; sourceReference = $Observation['sourceReference']
        semantics = $Observation['semantics']; inputTokens = $Observation['input']; cachedInputTokens = $Observation['cached']
        outputTokens = $Observation['output']; reasoningTokens = $Observation['reasoning']
        totalTokens = $estimate.totalTokens; usageCoverage = $usageCoverage; costCoverage = $costCoverage
        price = $Price; exchange = $Exchange; nativeCost = $estimate.nativeCost; estimatedAud = $estimate.estimatedAud
        overlaps = [bool]$Observation['overlaps']; exclusions = @($Observation['exclusions'])
        priceSource = $estimate.priceSource; priceDate = $estimate.priceDate
        fxSource = $estimate.fxSource; fxDate = $estimate.fxDate; fxDirection = $estimate.fxDirection
        fxTransform = $estimate.fxTransform; audPerNative = $estimate.audPerNative
    }
    $existing = @($Record.usage | Where-Object { $_.scope -ceq $candidate.scope })
    if ($existing.Count -gt 1) { throw 'Conflicting usage records exist for one phase attempt.' }
    if ($existing.Count -eq 1) {
        if (!(Test-OnyxUsageEquivalent $existing[0] $candidate)) {
            throw 'Conflicting usage for the same phase attempt requires reconciliation.'
        }
        return $existing[0]
    }
    $Record.usage = @($Record.usage) + @($candidate)
    return $candidate
}

function Get-OnyxPublicUsageReport {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Usage, [switch]$ReportRetry)

    $sourceLabel = switch -CaseSensitive ($Usage.source) {
        'runtime' { 'Runtime telemetry' } 'api-response' { 'API response' }
        'session-log' { 'Verified session log' } 'retained' { 'Retained verified record' }
        default { 'Verified usage source' }
    }
    $safeModel = if ($Usage.actualModel -match '^[A-Za-z0-9._:-]{1,128}$') { $Usage.actualModel } else { 'Unavailable' }
    $safeTier = if ($Usage.serviceTier -match '^[A-Za-z0-9._:-]{1,64}$') { $Usage.serviceTier } else { $null }
    $cost = if ($null -ne $Usage.estimatedAud) { ([decimal]$Usage.estimatedAud).ToString('F4',[Globalization.CultureInfo]::InvariantCulture) } else { $null }
    $safeExclusions = @($Usage.exclusions | Where-Object {
        $_ -cin @('missing-usage','missing-price','missing-fx','unsupported-qualifier','overlap',
            'out-of-cutoff','source-conflict','partial-counters')
    })
    return @{
        issueKey = $Record.issueKey; lifecycleId = $Record.lifecycleId; phase = $Usage.phase
        attempt = $Usage.attempt; usageScope = 'Phase attempt'; reportRetry = [bool]$ReportRetry
        result = $Usage.status; actualModel = $safeModel; serviceTier = $safeTier
        startedAt = $Usage.startedAt; finishedAt = $Usage.finishedAt; cutoff = $Usage.cutoff
        inputTokens = $Usage.inputTokens; cachedInputTokens = $Usage.cachedInputTokens
        outputTokens = $Usage.outputTokens; reasoningTokens = $Usage.reasoningTokens; totalTokens = $Usage.totalTokens
        usageCoverage = $Usage.usageCoverage; costCoverage = $Usage.costCoverage
        estimatedCostLabel = 'Estimated API-equivalent cost (AUD)'; estimatedAud = $cost
        priceProvenance = if ($Usage.priceSource) { @{ source = 'Verified model pricing'; date = $Usage.priceDate } } else { $null }
        fxProvenance = if ($Usage.fxSource) { @{ source = 'Verified dated exchange rate'; date = $Usage.fxDate
            direction = $Usage.fxDirection; transform = $Usage.fxTransform } } else { $null }
        source = $sourceLabel; exclusions = $safeExclusions
        subsetAccounting = 'Cached input and reasoning subsets are not added twice.'
        publicationActivityExcluded = $true
    }
}

function Get-OnyxPublicLifecycleUsageReport {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Record,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Summary)

    return @{
        issueKey = $Record.issueKey; lifecycleId = $Record.lifecycleId; cutoff = $Summary.cutoff
        expectedScopes = $Summary.expected; countedScopes = $Summary.tokenCoverage
        pricedScopes = $Summary.costCoverage; tokenCoverage = $Summary.tokenCoverageLabel
        costCoverage = $Summary.costCoverageLabel; tokenCompleteness = $Summary.tokenCompleteness
        costCompleteness = $Summary.costCompleteness; tokenSubtotal = $Summary.tokenSubtotal
        estimatedAud = if ($null -ne $Summary.audSubtotal) {
            ([decimal]$Summary.audSubtotal).ToString('F4',[Globalization.CultureInfo]::InvariantCulture)
        } else { $null }
        estimatedCostLabel = 'Estimated API-equivalent cost (AUD)'
        missingUsage = $Summary.missingUsage; unpriced = $Summary.unpriced
        pricedWithoutTokens = $Summary.pricedWithoutTokens
        overlapping = $Summary.overlapping; outOfCutoff = $Summary.outOfCutoff
        closureBlockedByMissingTelemetry = $false
    }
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
    $overlapScopes = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $lateScopes = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($measurement in $Measurements) {
        $scope = $measurement['scope']
        if (!$expected.Contains($scope)) { continue }
        if ($measurement['overlaps']) { $null = $overlapScopes.Add($scope); continue }
        if (!$measurement['cutoff'] -or !(Test-OnyxDateEvidence $measurement['cutoff'] -RequireTime) -or
            [DateTimeOffset]$measurement['cutoff'] -gt $Cutoff) { $null = $lateScopes.Add($scope); continue }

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
    $unpricedScopes = 0
    foreach ($scope in $tokenScopes.Keys) { if (!$pricedScopes.ContainsKey($scope)) { $unpricedScopes++ } }
    $pricedWithoutTokens = 0
    foreach ($scope in $pricedScopes.Keys) { if (!$tokenScopes.ContainsKey($scope)) { $pricedWithoutTokens++ } }
    return @{
        expected = $expected.Count; tokenCoverage = $tokenScopes.Count; costCoverage = $pricedScopes.Count
        missingUsage = $expected.Count - $tokenScopes.Count; unpriced = $unpricedScopes
        pricedWithoutTokens = $pricedWithoutTokens
        overlapping = $overlapScopes.Count; outOfCutoff = $lateScopes.Count
        tokenCoverageLabel = if ($tokenScopes.Count -eq $expected.Count) { 'Measured' } elseif ($tokenScopes.Count) { 'Partial' } else { 'Unavailable' }
        costCoverageLabel = if ($pricedScopes.Count -eq $expected.Count) { 'Estimated' } elseif ($pricedScopes.Count) { 'Partial' } else { 'Unavailable' }
        tokenCompleteness = if ($tokenScopes.Count -eq $expected.Count) { 'Complete' } else { 'Attributable partial subtotal' }
        costCompleteness = if ($pricedScopes.Count -eq $expected.Count) { 'Complete' } else { 'Attributable partial subtotal' }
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
    Get-OnyxUsageEstimate, Set-OnyxPhaseAttemptUsage, Get-OnyxPublicUsageReport, Measure-OnyxLifecycleUsage,
    New-OnyxPhaseHandover, Test-OnyxPhaseOutcome,
    Get-OnyxPublicPhaseEvidence, Get-OnyxPublicLifecycleUsageReport,
    New-OnyxJiraReportReceipt, Set-OnyxJiraReportWriteRequested,
    Resolve-OnyxJiraReportReceipt, Set-OnyxJiraReportVerifiedIncomplete,
    New-OnyxExternalReceipt, Set-OnyxExternalWriteRequested, Resolve-OnyxExternalReceipt,
    Set-OnyxExternalVerifiedIncomplete, Test-OnyxEvidenceCurrent, Get-OnyxReviewEvidenceProjection,
    Complete-OnyxPhaseAttempt
