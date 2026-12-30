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
    Set-Content -LiteralPath (Join-Path $upstream.FullName 'tracked.txt') -Value 'verified baseline'
    Invoke-TestGit $upstream.FullName @('add', 'tracked.txt')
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
        $stable = Read-OnyxLifecycle $path $key $repository $branch
        for ($fixture = 0; $fixture -lt 100; $fixture++) {
            $invalid = Read-OnyxLifecycle $path $key $repository $branch
            $invalid.attempts = @(@{ id = 'malformed'; phase = 'Plan'; number = 1 })
            Assert-Rejected { Save-OnyxLifecycle $path $invalid } 'attempt shape'
            $after = Read-OnyxLifecycle $path $key $repository $branch
            Assert-That ($after.revision -eq $stable.revision -and $after.lifecycleId -ceq $stable.lifecycleId) `
                'Rejected candidate write replaced or damaged the previous record.'
        }
        $staleWriter = Read-OnyxLifecycle $path $key $repository $branch
        $winner = Read-OnyxLifecycle $path $key $repository $branch
        $winner.stage = 'Clarify'
        Save-OnyxLifecycle $path $winner
        for ($fixture = 0; $fixture -lt 100; $fixture++) {
            Assert-Rejected { Save-OnyxLifecycle $path $staleWriter } 'record changed'
            $after = Read-OnyxLifecycle $path $key $repository $branch
            Assert-That ($after.revision -eq 2 -and $after.stage -ceq 'Clarify') `
                'A stale fixture changed the winning lifecycle record.'
        }
        for ($fixture = 0; $fixture -lt 100; $fixture++) {
            $after.nextAction = "verified-complete-revision-$fixture"
            Save-OnyxLifecycle $path $after
            $after = Read-OnyxLifecycle $path $key $repository $branch
            Assert-That ($after.revision -eq 3 + $fixture -and $after.nextAction -ceq "verified-complete-revision-$fixture") `
                'A completed atomic replacement did not read back as a whole record.'
        }
        $after.artefacts = @{ spec = 'specs/020-shared-phase-execution/spec.md'; specSha = ('a' * 40) }
        Save-OnyxLifecycle $path $after
        $resumed = Read-OnyxLifecycle $path $key $repository $branch -BaseSha $sha
        $resumeAttempt = New-OnyxPhaseAttempt $resumed 'Clarify'
        $resumeHandover = New-OnyxPhaseHandover $resumed $resumeAttempt @(@{ id = 'clarify' }) `
            @(@{ id = 'current-spec'; required = $true }) @('read-verified-spec')
        Assert-That ($resumeHandover.artefacts.Count -eq 1 -and
            $resumeHandover.artefacts[0].fingerprint -ceq ('a' * 40)) `
            'A resumed session must reuse the saved fingerprinted artefact.'
        Assert-Rejected { Read-OnyxLifecycle $path $key $repository 'other-branch' } 'do not match'
        Assert-Rejected { Read-OnyxLifecycle $path $key 'different-origin' $branch } 'do not match'
        Assert-That ((Read-OnyxLifecycle $path $key $repository $branch -BaseSha $sha).baseSha -ceq $sha) `
            'A matching saved base should resolve.'
        Assert-Rejected { Read-OnyxLifecycle $path $key $repository $branch -BaseSha ('2' * 40) } 'do not match'
        Assert-Rejected {
            Read-OnyxLifecycle $path $key $repository $branch -IssueUrl 'https://other.example.invalid/browse/OK-27'
        } 'do not match'

        # Instrument a temporary module copy at the real Save-OnyxLifecycle replacement boundary.
        $sourceModule = Join-Path $PSScriptRoot '../../.agents/skills/onyxkit-build/scripts/OnyxKitLifecycle.psm1'
        $instrumentedModule = Join-Path $testDrive 'OnyxKitLifecycle.InterruptFixture.psm1'
        $moduleText = [IO.File]::ReadAllText((Resolve-Path $sourceModule))
        $movePattern = '(?m)^[ \t]*\[IO\.File\]::Move\(\$temporaryPath, \$Path, \$true\)\r?$'
        $moveMatches = [regex]::Matches($moduleText, $movePattern)
        $hookedMove = @'
          if ($env:ONYX_TEST_INTERRUPT_BOUNDARY -eq 'before') {
              if ($env:ONYX_TEST_INTERRUPT_MODE -eq 'exit') { [Environment]::Exit(91) }
              throw 'Deterministic fixture interruption before atomic replacement.'
          }
          [IO.File]::Move($temporaryPath, $Path, $true)
          if ($env:ONYX_TEST_INTERRUPT_BOUNDARY -eq 'after') {
              if ($env:ONYX_TEST_INTERRUPT_MODE -eq 'exit') { [Environment]::Exit(92) }
              throw 'Deterministic fixture interruption after atomic replacement.'
          }
'@
        if ($moveMatches.Count -ne 1) { throw "Expected one Save-OnyxLifecycle replacement anchor, found $($moveMatches.Count)." }
        $moduleText = $moduleText.Replace($moveMatches[0].Value, $hookedMove.TrimEnd())
        [IO.File]::WriteAllText($instrumentedModule, $moduleText, [Text.UTF8Encoding]::new($false))

        $interruptDriver = Join-Path $testDrive 'Invoke-InterruptedLifecycleSave.ps1'
        @'
param([string]$ModulePath, [string]$FixtureRoot, [int]$Cases, [string]$ExitPath, [string]$ExitBoundary)
$ErrorActionPreference = 'Stop'
Import-Module $ModulePath -Force
function Assert-Driver([bool]$Condition, [string]$Message) { if (!$Condition) { throw $Message } }
function New-InterruptedRecord([string]$Path, [string]$Suffix) {
    $record = New-OnyxLifecycle 'OK-27' 'https://jira.example.invalid/browse/OK-27' `
        'forge.example.invalid/example/project' 'feat/OK-27-workflow' ('1' * 40)
    $record.nextAction = "prior-$Suffix"
    $receipt = New-OnyxExternalReceipt $record -Type 'jira-comment' `
        -Target 'https://jira.example.invalid/browse/OK-27' -DesiredOperation 'publish fixture report' `
        -OperationId ('a' * 32)
    $receipt.state = 'confirmed'; $receipt.outcome = 'created'; $receipt.reference = "comment-$Suffix"
    Save-OnyxLifecycle $Path $record
}
for ($boundaryIndex = 0; $boundaryIndex -lt 2; $boundaryIndex++) {
    $boundary = if ($boundaryIndex -eq 0) { 'before' } else { 'after' }
    for ($case = 0; $case -lt $Cases; $case++) {
        $suffix = "$boundary-$case"
        $dir = Join-Path $FixtureRoot $suffix
        [IO.Directory]::CreateDirectory($dir) | Out-Null
        $path = Join-Path $dir 'OK-27.json'
        New-InterruptedRecord $path $case
        $current = Read-OnyxLifecycle $path 'OK-27' 'forge.example.invalid/example/project' 'feat/OK-27-workflow'
        $priorRevision = $current.revision
        $current.nextAction = "new-$suffix"
        $env:ONYX_TEST_INTERRUPT_BOUNDARY = $boundary
        $env:ONYX_TEST_INTERRUPT_MODE = 'throw'
        try { Save-OnyxLifecycle $path $current; throw 'Interrupted save unexpectedly returned.' }
        catch { if ($_.Exception.Message -notmatch 'Deterministic fixture interruption') { throw } }
        finally { Remove-Item Env:ONYX_TEST_INTERRUPT_BOUNDARY, Env:ONYX_TEST_INTERRUPT_MODE -ErrorAction SilentlyContinue }
        $recovered = Read-OnyxLifecycle $path 'OK-27' 'forge.example.invalid/example/project' 'feat/OK-27-workflow'
        $expectedRevision = $priorRevision + [int]($boundary -eq 'after')
        $expectedAction = if ($boundary -eq 'after') { "new-$suffix" } else { "prior-$case" }
        Assert-Driver ($recovered.revision -eq $expectedRevision -and $recovered.nextAction -ceq $expectedAction) `
            "Interrupted $boundary case $case did not recover a complete expected revision."
        $operation = @($recovered.receipts.Values)[0]
        $decision = Resolve-OnyxExternalReceipt $operation @()
        Assert-Driver ($operation.state -ceq 'confirmed' -and $decision.action -ceq 'reuse' -and
            $decision.reference -ceq "comment-$case") "Interrupted $boundary case $case lost or replayed a confirmed effect."
    }
}
if ($ExitPath) {
    $current = Read-OnyxLifecycle $ExitPath 'OK-27' 'forge.example.invalid/example/project' 'feat/OK-27-workflow'
    $current.nextAction = "new-exit-$ExitBoundary"
    $env:ONYX_TEST_INTERRUPT_BOUNDARY = $ExitBoundary
    $env:ONYX_TEST_INTERRUPT_MODE = 'exit'
    Save-OnyxLifecycle $ExitPath $current
    throw 'Abrupt-exit fixture unexpectedly returned.'
}
'@ | Set-Content -LiteralPath $interruptDriver -Encoding utf8NoBOM

        $fixtureRoot = Join-Path $testDrive 'interrupted-cases'
        $driverOutput = & pwsh -NoProfile -File $interruptDriver -ModulePath $instrumentedModule `
            -FixtureRoot $fixtureRoot -Cases 100
        if ($LASTEXITCODE -ne 0) { throw "Interrupted-write fixture driver failed: $($driverOutput -join ' ')" }

        # Representative abrupt process exits complement the 200 controlled interruptions above.
        foreach ($boundary in @('before', 'after')) {
            $exitPath = Join-Path $testDrive "abrupt-$boundary\OK-27.json"
            [IO.Directory]::CreateDirectory((Split-Path -Parent $exitPath)) | Out-Null
            $exitRecord = New-OnyxLifecycle $key $url $repository $branch $sha
            $exitRecord.nextAction = "prior-exit-$boundary"
            $exitReceipt = New-OnyxExternalReceipt $exitRecord -Type 'jira-comment' `
                -Target $url -DesiredOperation 'publish fixture report' -OperationId ('b' * 32)
            $exitReceipt.state = 'confirmed'; $exitReceipt.outcome = 'created'; $exitReceipt.reference = "comment-exit-$boundary"
            Save-OnyxLifecycle $exitPath $exitRecord
            $null = & pwsh -NoProfile -File $interruptDriver -ModulePath $instrumentedModule `
                -FixtureRoot $fixtureRoot -Cases 0 -ExitPath $exitPath -ExitBoundary $boundary
            $expectedExitCode = if ($boundary -eq 'before') { 91 } else { 92 }
            if ($LASTEXITCODE -ne $expectedExitCode) { throw "Abrupt $boundary fixture did not terminate at its injection point." }
            $recoveredExit = Read-OnyxLifecycle $exitPath $key $repository $branch
            $expectedExitRevision = 1 + [int]($boundary -eq 'after')
            $expectedExitAction = if ($boundary -eq 'before') { "prior-exit-$boundary" } else { "new-exit-$boundary" }
            Assert-That ($recoveredExit.revision -eq $expectedExitRevision -and $recoveredExit.nextAction -ceq $expectedExitAction) `
                "Abrupt $boundary termination did not recover a complete prior or new revision."
            $decision = Resolve-OnyxExternalReceipt @($recoveredExit.receipts.Values)[0] @()
            Assert-That ($decision.action -ceq 'reuse' -and $decision.reference -ceq "comment-exit-$boundary") `
                "Abrupt $boundary termination did not preserve the confirmed receipt without replay."
        }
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
        Assert-Rejected { New-OnyxPhaseAttempt $saved 'Plan' } 'Reconcile'
        $saved.attempts[0].report = @{ state = 'confirmed'; commentId = 'confirmed-comment-id'
            confirmedAt = [DateTimeOffset]::UtcNow.ToString('o') }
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
        Set-Content -LiteralPath (Join-Path $repo 'tracked.txt') -Value 'dirty tracked fixture'
        Assert-Rejected { Get-OnyxGitKickoff $repo 'origin' 'develop' $branch } 'clean worktree'
        Invoke-TestGit $repo @('restore', '--', 'tracked.txt')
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
        $competing = New-OnyxLifecycle 'OK-28' 'https://jira.example.invalid/browse/OK-28' `
            $repository $branch $expectedBase
        Save-OnyxLifecycle (Get-OnyxLifecycleLocation $repo 'OK-28') $competing
        Assert-Rejected { Find-OnyxLifecycle $repo $repository $branch } 'Multiple Jira issues match'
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
        $final.report = @{ state = 'pending'; commentId = 'verified-closeout'; marker = $final.marker }
        Save-OnyxLifecycle $worktreeRecordPath $kickoffRecord
        Assert-That (@(Get-OnyxLifecycleArchiveCandidate $repo 7 $now).Count -eq 0) `
            'An unresolved report receipt must block archive eligibility.'
        $final.report.state = 'confirmed'
        $final.report.confirmedAt = [DateTimeOffset]::UtcNow.ToString('o')
        $kickoffRecord.pendingGate = 'required:Plan'
        Save-OnyxLifecycle $worktreeRecordPath $kickoffRecord
        Assert-That (@(Get-OnyxLifecycleArchiveCandidate $repo 7 $now).Count -eq 0) `
            'An outstanding gate must block archive eligibility.'
        $kickoffRecord.pendingGate = $null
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
