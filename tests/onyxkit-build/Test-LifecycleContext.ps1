#Requires -Version 7.0
param([int]$Requirement = 0)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1') -Force
$policy = Get-OnyxLifecyclePolicy
$testDrive = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-context-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testDrive | Out-Null

function Assert-That([bool]$Condition, [string]$Message) {
    if (!$Condition) { throw $Message }
}

function Assert-Rejected([scriptblock]$Action, [string]$Pattern) {
    try { & $Action | Out-Null }
    catch {
        if ($_.Exception.Message -match $Pattern) { return }
        throw
    }
    throw "Expected refusal matching $Pattern."
}

function Invoke-TestGit([string]$Repository, [string[]]$GitArgs) {
    $result = & git -C $Repository @GitArgs
    if ($LASTEXITCODE -ne 0) { throw "Fixture Git failed: $($GitArgs -join ' ')" }
    return $result
}

function New-TestRepository {
    $upstream = New-Item -ItemType Directory -Path (Join-Path $testDrive 'upstream')
    $worktree = New-Item -ItemType Directory -Path (Join-Path $testDrive 'worktree')
    foreach ($repo in @($upstream.FullName, $worktree.FullName)) {
        Invoke-TestGit $repo @('init', '--initial-branch=develop', '--quiet')
        Invoke-TestGit $repo @('config', 'user.name', 'OnyxKit Tests')
        Invoke-TestGit $repo @('config', 'user.email', 'fixtures@example.invalid')
    }
    Invoke-TestGit $upstream.FullName @('commit', '--allow-empty', '--quiet', '-m', 'Initial')
    Invoke-TestGit $worktree.FullName @('remote', 'add', 'origin', $upstream.FullName)
    Invoke-TestGit $worktree.FullName @('fetch', '--quiet', 'origin')
    Invoke-TestGit $worktree.FullName @('reset', '--hard', 'origin/develop') | Out-Null
    return $worktree.FullName
}

$key = 'OK-27'
$url = 'https://jira.example.invalid/browse/OK-27'
$repository = 'forge.example.invalid/example/project'
$branch = 'feat/OK-27-workflow'
$sha = '1' * 40
$path = Join-Path $testDrive "$key.json"

try {
    if ($Requirement -in 0, 1) {
        $inputIssue = ConvertTo-OnyxIssue 'https://jira.example.invalid/jira/browse/ok-27'
        Assert-That ($inputIssue.url -ceq $url -and $inputIssue.key -ceq $key) 'Issue normalization lost verified identity.'
        Assert-Rejected { ConvertTo-OnyxIssue 'https://jira.example.invalid@other.invalid/browse/OK-27' } 'Jira issue'
        $record = New-OnyxLifecycle $key $url $repository $branch $sha
        Save-OnyxLifecycle $path $record
        Assert-Rejected { Read-OnyxLifecycle $path $key $repository 'other-branch' } 'do not match'
        Assert-Rejected { Read-OnyxLifecycle $path $key 'different-origin' $branch } 'do not match'
        Assert-Rejected {
            Read-OnyxLifecycle $path $key $repository $branch -IssueUrl 'https://other.example.invalid/browse/OK-27'
        } 'do not match'
    }

    if ($Requirement -in 0, 7, 10, 31, 32) {
        Remove-Item -LiteralPath $path -ErrorAction SilentlyContinue
        $record = New-OnyxLifecycle $key $url $repository $branch $sha
        Set-OnyxBacklog $record @(
            @{ url = 'https://jira.example.invalid/browse/OK-28' }
            @{ url = 'https://jira.example.invalid/browse/OK-29' }
        )
        $attempt = New-OnyxPhaseAttempt $record 'StartBuild'
        $record.receipts.branch = @{ state = 'confirmed'; sha = $sha }
        $attempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
        $attempt.result = 'BLOCKED'
        Save-OnyxLifecycle $path $record

        $saved = Read-OnyxLifecycle $path $key $repository $branch
        Assert-That ($saved.revision -eq 1 -and $saved.receipts.branch.sha -ceq $sha) 'Recovery lost the branch receipt.'
        Assert-That (($saved.backlog.key -join ',') -ceq 'OK-28,OK-29') 'Resume lost backlog order.'
        Assert-Rejected { New-OnyxPhaseAttempt $saved 'StartBuild' } 'Reconcile'
        $saved.attempts[0].commentId = 'confirmed-comment-id'
        Save-OnyxLifecycle $path $saved
        Assert-Rejected { Save-OnyxLifecycle $path $record } 'record changed'
        Assert-Rejected { Read-OnyxLifecycle $path 'OK-28' $repository $branch } 'do not match'
        $decision = @{ gate = 'engineering-review'; decision = 'approved'; revision = $sha
            actor = 'reviewer'; reference = 'approved review'; at = [DateTimeOffset]::UtcNow.ToString('o') }
        Assert-That (Test-OnyxReviewEvidence $decision 'engineering-review' $sha) 'Current review was rejected.'
        Assert-That (!(Test-OnyxReviewEvidence $decision 'engineering-review' ('2' * 40))) 'Changed revision retained approval.'
        $decision.at = 'not a date'
        Assert-That (!(Test-OnyxReviewEvidence $decision 'engineering-review' $sha)) 'Invalid approval timestamp passed.'

        $currentAttempt = New-OnyxPhaseAttempt $saved 'Specify'
        Save-OnyxLifecycle $path $saved
        $otherPath = Join-Path $testDrive 'OK-28.json'
        $other = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' $repository 'feat/OK-28-other' $sha
        $null = New-OnyxPhaseAttempt $other 'StartBuild'
        Assert-Rejected { Save-OnyxLifecycle $otherPath $other } 'Another lifecycle has an active'
        $currentAttempt.closedAt = [DateTimeOffset]::UtcNow.ToString('o')
        Save-OnyxLifecycle $path $saved
        Save-OnyxLifecycle $otherPath $other
    }

    if ($Requirement -in 0, 8, 9) {
        $repo = New-TestRepository
        $upstream = Invoke-TestGit $repo @('remote', 'get-url', 'origin')
        Invoke-TestGit $upstream @('commit', '--allow-empty', '--quiet', '-m', 'Upstream advances')
        $expectedBase = Invoke-TestGit $upstream @('rev-parse', 'develop')
        Assert-That ((Get-OnyxIssueBranch $policy $key 'Story' 'Build Workflow') -ceq 'feat/OK-27-build-workflow') 'Story prefix mismatch.'
        Assert-That ((Get-OnyxIssueBranch $policy $key 'Task' 'Cleanup') -ceq 'task/OK-27-cleanup') 'Task prefix mismatch.'
        Assert-That ((Get-OnyxIssueBranch $policy $key 'Bug' 'Timeout') -ceq 'fix/OK-27-timeout') 'Bug prefix mismatch.'
        Assert-Rejected { Get-OnyxIssueBranch $policy $key 'Unknown' 'No mapping' } 'prefix'
        Assert-Rejected { Get-OnyxGitKickoff $repo 'origin' 'develop' '../invalid' } 'check-ref-format'
        $untracked = Join-Path $repo 'untracked.txt'
        Set-Content -LiteralPath $untracked -Value 'untracked fixture'
        Assert-Rejected { Get-OnyxGitKickoff $repo 'origin' 'develop' $branch } 'clean worktree'
        Remove-Item -LiteralPath $untracked
        $kickoff = Get-OnyxGitKickoff $repo 'origin' 'develop' $branch
        Assert-That ($kickoff.baseSha -ceq $expectedBase) 'Kickoff did not record the fetched base.'
        $worktreeRecordPath = Get-OnyxLifecycleLocation $repo $key
        $kickoffRecord = New-OnyxLifecycle $key $url $repository $branch $expectedBase
        $kickoffRecord.receipts.branch = @{ state = 'pending'; kickoff = $kickoff; previousBranch = 'develop' }
        Save-OnyxLifecycle $worktreeRecordPath $kickoffRecord
        Assert-That ((Find-OnyxLifecycle $repo $repository $branch).issueKey -ceq $key) 'Branch resolution lost its lifecycle.'
        Assert-That ($null -eq (Find-OnyxLifecycle $repo $repository 'different-branch')) 'A different branch matched.'
        Invoke-TestGit $repo @('merge', '--ff-only', 'origin/develop') | Out-Null
        $pending = Read-OnyxPendingKickoff $worktreeRecordPath $url $repository 'develop'
        Assert-That ($pending.baseSha -ceq $expectedBase) 'Recovery lost an interrupted kickoff on the integration branch.'
        Assert-Rejected { Read-OnyxPendingKickoff $worktreeRecordPath $url $repository 'other' } 'does not match'
        Assert-That ((Initialize-OnyxIssueBranch $repo $pending.receipts.branch.kickoff) -ceq $expectedBase) 'Branch started at the wrong base.'
        Assert-That ((Initialize-OnyxIssueBranch $repo $kickoff) -ceq $expectedBase) 'Recorded partial kickoff could not resume.'
        Assert-Rejected { Get-OnyxGitKickoff $repo 'origin' 'develop' $branch } 'already exists'
        Invoke-TestGit $repo @('switch', '--quiet', 'develop')
        Invoke-TestGit $repo @('commit', '--allow-empty', '--quiet', '-m', 'Ahead')
        Assert-Rejected { Get-OnyxGitKickoff $repo 'origin' 'develop' 'feat/OK-28-other' } 'ahead of or diverged'
        Assert-That ((Invoke-TestGit $repo @('branch', '--show-current')) -ceq 'develop') 'Unsafe start changed the branch.'
        $now = [DateTimeOffset]'2026-12-29T12:00:00Z'
        $kickoffRecord.completedAt = $now.AddDays(-10).ToString('o')
        Save-OnyxLifecycle $worktreeRecordPath $kickoffRecord
        Assert-That (@(Get-OnyxLifecycleArchiveCandidate $repo 7 $now).Count -eq 0) 'Incomplete attempt was eligible for archive.'
        $kickoffRecord.receipts.branch.state = 'confirmed'
        $kickoffRecord.receipts['closed-status'] = @{ state = 'confirmed'; status = 'Done' }
        $final = New-OnyxPhaseAttempt $kickoffRecord 'EndBuild'
        $final.closedAt = $kickoffRecord.completedAt
        $final.result = 'PASSED'
        $final.commentId = 'verified-closeout'
        Save-OnyxLifecycle $worktreeRecordPath $kickoffRecord
        Assert-That (@(Get-OnyxLifecycleArchiveCandidate $repo 7 $now).Count -eq 1) 'Verified closed lifecycle was not eligible.'
    }
}
finally {
    if ((Split-Path -Parent $testDrive) -eq [IO.Path]::GetTempPath().TrimEnd('\','/') -and
        (Split-Path -Leaf $testDrive) -match '^onyxkit-context-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $testDrive -Recurse -Force
    }
}

Write-Output "OnyxKit lifecycle context checks passed (requirement $Requirement)."
