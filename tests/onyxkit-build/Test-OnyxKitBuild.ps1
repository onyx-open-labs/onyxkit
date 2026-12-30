#Requires -Version 7.3

param(
    [ValidateSet('All', 'Active', 'Pause', 'Handover')]
    [string]$Scenario = 'All'
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = Join-Path $PSScriptRoot '../..'
$buildRoot = Join-Path $repositoryRoot '.agents/skills/onyxkit-build'
Import-Module (Join-Path $buildRoot 'scripts/OnyxKitLifecycle.psm1') -Force
$policy = Get-OnyxLifecyclePolicy
$build = Get-Content -Raw -LiteralPath (Join-Path $buildRoot 'SKILL.md')
$delivery = Get-Content -Raw -LiteralPath (Join-Path $buildRoot 'references/delivery.md')
$phaseExecution = Get-Content -Raw -LiteralPath (Join-Path $buildRoot 'references/phase-execution.md')
$specifyEntry = Get-Content -Raw -LiteralPath (Join-Path $repositoryRoot '.agents/skills/onyxkit-specify/SKILL.md')

function Assert-That([bool]$Condition, [string]$Message) {
    if (!$Condition) { throw $Message }
}

function Assert-Throws([scriptblock]$Command, [string]$Message) {
    try { & $Command | Out-Null }
    catch { return }
    throw $Message
}

# These checks exercise the PowerShell policy used by the host.
if ($Scenario -in 'All', 'Active') {
    $legacy = Resolve-OnyxBuildArguments -Tokens @('OK-27')
    Assert-That ($legacy.Mode -ceq 'auto' -and $legacy.Issues[0].key -ceq 'OK-27') 'FR-034 positional invocation defaults to auto.'
    $named = Resolve-OnyxBuildArguments -Tokens @('--issue', 'OK-27,OK-28', '--mode', 'SEMI')
    Assert-That ($named.Mode -ceq 'semi' -and ($named.Issues.key -join ',') -ceq 'OK-27,OK-28') 'FR-034 named ordered issues preserve order and normalize the mode.'
    $resume = Resolve-OnyxBuildArguments -Tokens @('--resume') -SavedMode 'manual'
    Assert-That ($resume.Resume -and $resume.Mode -ceq 'manual') 'FR-034 an omitted resume mode retains the saved mode.'
    $branchResume = Resolve-OnyxBuildArguments -Tokens @('OK-27', '--resume') -SavedMode 'manual' -ResumeBranch 'feat/OK-27-workflow'
    Assert-That ($branchResume.ResumeBranch -ceq 'feat/OK-27-workflow') 'FR-034 the explicit existing branch must be preserved.'
    Assert-Throws { Resolve-OnyxBuildArguments -Tokens @('OK-27') -ResumeBranch 'feat/OK-27-workflow' } 'FR-034 branch selection must require resume.'
    Assert-Throws { Resolve-OnyxBuildArguments -Tokens @('OK-27', '--mode', 'unknown') } 'FR-034 unknown modes must fail before dispatch.'
}

if ($Scenario -in 'All', 'Pause') {
    $activeStages = @('StartBuild', 'Specify', 'Clarify', 'Plan', 'Tasks', 'Analyse', 'Implement', 'Converge')
    foreach ($stage in $activeStages) {
        Assert-That ((Get-OnyxReviewGate $policy 'manual' $stage) -ceq "manual:$stage") "FR-035 manual must pause after $stage."
        Assert-That ($null -eq (Get-OnyxReviewGate $policy 'auto' $stage)) "FR-037 auto must avoid a routine gate after $stage."
    }
    Assert-That ((Get-OnyxReviewGate $policy 'manual' 'Gitflow') -ceq 'engineering-review') 'FR-035 manual Gitflow must hand over for review.'
    Assert-That ((Get-OnyxReviewGate $policy 'semi' 'Clarify') -ceq 'semi:Clarify') 'FR-036 semi must pause after clarification.'
    Assert-That ((Get-OnyxReviewGate $policy 'semi' 'Specify' -ClarifyWaived) -ceq 'semi:Specify') 'FR-036 an authorized clarification waiver must migrate the gate to Specify.'
    Assert-That ((Get-OnyxReviewGate $policy 'semi' 'Plan') -ceq 'semi:Plan') 'FR-036 semi must pause after planning.'
    Assert-That ($null -eq (Get-OnyxReviewGate $policy 'semi' 'Tasks')) 'FR-036 semi must allow eligible task generation to continue.'
    $policy.review.additionalAfter = @('Tasks')
    Assert-That ((Get-OnyxReviewGate $policy 'semi' 'Tasks') -ceq 'required:Tasks') 'FR-036 additional project gates take precedence.'
    Assert-That ((Get-OnyxReviewGate $policy 'auto' 'Implement' -Mandatory) -ceq 'required:Implement') 'FR-037 auto must honor mandatory decisions.'
    Assert-That ((Get-OnyxReviewGate $policy 'auto' 'EndBuild' -Mandatory) -ceq 'required:EndBuild') 'FR-037 a mandatory closure gate must survive orchestration.'
    $record = @{ mode = 'manual'; modeChanges = @(); pendingGate = 'manual:Plan' }
    Set-OnyxLifecycleMode $record 'auto'
    Assert-That ($record.mode -ceq 'auto' -and $record.modeChanges[0].previous -ceq 'manual' -and
        $record.pendingGate -ceq 'manual:Plan') 'FR-038 changing modes records the decision and retains pending gates.'
    $evidence = @{ gate = 'manual:Plan'; decision = 'approved'; revision = 'v1'; reference = 'review-1'; actor = 'reviewer'; at = '2026-12-29T00:00:00Z' }
    Assert-That (Test-OnyxReviewEvidence $evidence 'manual:Plan' 'v1') 'FR-038 approval applies to its reviewed evidence.'
    Assert-That (!(Test-OnyxReviewEvidence $evidence 'manual:Plan' 'v2')) 'FR-038 a changed revision invalidates the old approval.'
}

if ($Scenario -in 'All', 'Handover') {
    Assert-That ((Get-OnyxReviewGate $policy 'auto' 'Gitflow') -ceq 'engineering-review') 'FR-037 auto must require engineering review.'
    Assert-That (Test-OnyxDeliveryAuthorization 'pull-request' 'auto' -Orchestrated -RoutineAllowed -ProjectPermits) 'FR-019 eligible routine auto delivery must be authorized.'
    Assert-That (!(Test-OnyxDeliveryAuthorization 'pull-request' 'auto' -RoutineAllowed -ProjectPermits)) 'FR-019 standalone Gitflow must require an explicit selection.'
    Assert-That (!(Test-OnyxDeliveryAuthorization 'pull-request' 'manual' -Orchestrated -RoutineAllowed -ProjectPermits)) 'FR-019 manual Gitflow must require an explicit selection.'
    foreach ($protected in @('merge','delete-branch','release','close')) {
        Assert-That (!(Test-OnyxDeliveryAuthorization $protected 'auto' -Orchestrated -RoutineAllowed -ProjectPermits)) "FR-020 auto must not authorize $protected."
        Assert-That (!(Test-OnyxDeliveryAuthorization $protected 'auto' -ExplicitAuthorization)) "FR-020 project policy must still permit $protected."
    }
    Assert-That (Test-OnyxDeliveryAuthorization 'close' 'auto' -ProjectPermits -ExplicitAuthorization) 'FR-021 verified explicit closure authorization is eligible.'
    $mergeApproval = @{ gate = 'merge'; decision = 'approved'; revision = 'head-1'; reference = 'review-1'; actor = 'reviewer'; at = '2026-12-29T00:00:00Z' }
    Assert-That (!(Test-OnyxReviewEvidence $mergeApproval 'closure' 'head-1')) 'FR-021 a merge authorization cannot close the lifecycle.'
    Assert-That (!(Test-OnyxReviewEvidence $mergeApproval 'merge' 'head-2')) 'FR-020 stale approval cannot authorize a protected merge action.'
    Assert-That ($null -eq (Select-OnyxJiraTransition -Observed 'Done' -Target 'Done' -ClosedStatus 'Done')) 'FR-022 verified Done requires no further transition.'
    Assert-Throws { Select-OnyxJiraTransition -Observed 'Done' -Target 'In Progress' -ClosedStatus 'Done' } 'FR-022 a completed Jira issue cannot be reopened while recovering publication.'
}

# Conversational host contract checks. These assert installed instructions and
# do not execute delegated workers, Git hosting operations or Jira writes.
if ($Scenario -in 'All', 'Active') {
    $expected = @('start-build', 'specify', 'clarify', 'plan', 'tasks', 'analyse', 'implement', 'converge', 'gitflow', 'end-build')
    $actual = @([regex]::Matches($build, '(?m)^\d+\. \x60\$onyxkit-([a-z-]+)\x60') | ForEach-Object { $_.Groups[1].Value })
    Assert-That (($actual -join ',') -ceq ($expected -join ',')) 'FR-033 Build must route through the standalone lifecycle stages in order.'
    Assert-That ($build -match 'New-OnyxPhaseHandover' -and $build -match 'Test-OnyxPhaseOutcome' -and
        $build -match 'Complete-OnyxPhaseAttempt') 'Build must use the shared handover, outcome and finalization helpers.'
    Assert-That ($specifyEntry -match 'shared phase procedure' -and
        $phaseExecution -match 'Complete-OnyxPhaseAttempt') 'Standalone Specify and Build must share outcome finalization.'

    $python = Get-Command -Name 'python3','python' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($python) {
        $fixtureRoot = Join-Path ([IO.Path]::GetTempPath()) ('onyxkit-companion-' + [guid]::NewGuid().ToString('N'))
        $fixtureSpecify = Join-Path $fixtureRoot '.specify'
        $fixtureFeature = Join-Path $fixtureRoot 'specs/020-companion-fixture'
        $unrelatedFeature = Join-Path $fixtureRoot 'specs/021-unrelated'
        $companionScripts = Join-Path $fixtureSpecify 'extensions/companion/scripts'
        $installedScripts = Join-Path $repositoryRoot '.specify/extensions/companion/scripts'
        $previousSpecifyRoot = $env:SPECIFY_INIT_DIR
        try {
            $null = New-Item -ItemType Directory -Path (Join-Path $fixtureSpecify 'memory') -Force
            $null = New-Item -ItemType Directory -Path (Join-Path $fixtureSpecify 'extensions/companion') -Force
            $null = New-Item -ItemType Directory -Path $fixtureFeature -Force
            $null = New-Item -ItemType Directory -Path $unrelatedFeature -Force
            Copy-Item -LiteralPath $installedScripts -Destination (Join-Path $fixtureSpecify 'extensions/companion') -Recurse
            $unrelatedContext = '{"status":"unrelated","sentinel":"preserve"}'
            $unrelatedContextPath = Join-Path $unrelatedFeature '.spec-context.json'
            Set-Content -LiteralPath $unrelatedContextPath -Value $unrelatedContext -NoNewline
            $env:SPECIFY_INIT_DIR = $fixtureRoot
            $hook = Join-Path $companionScripts 'write-context.py'
            $stamp = [DateTimeOffset]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
            & $python.Source $hook --hook start --step specify --at $stamp | Out-Null
            Assert-That ($LASTEXITCODE -eq 0) 'The installed before-Specify hook failed in its isolated project.'
            & $python.Source $hook --hook finish --step specify --feature-dir $fixtureFeature | Out-Null
            Assert-That ($LASTEXITCODE -eq 0) 'The installed after-Specify hook failed in its isolated feature.'
            $activeContext = Get-Content -Raw -LiteralPath (Join-Path $fixtureFeature '.spec-context.json') | ConvertFrom-Json
            $specifyHistory = @($activeContext.history | Where-Object { $_.step -eq 'specify' })
            Assert-That ($specifyHistory.Count -ge 2 -and @($specifyHistory.kind) -contains 'start' -and
                @($specifyHistory.kind) -contains 'complete') 'Specify hook start/finish attribution was not retained.'
            $implementOutput = & $python.Source $hook --hook finish --step implement --feature-dir $fixtureFeature 2>&1 | Out-String
            Assert-That ($LASTEXITCODE -eq 0 -and $implementOutput -match 'no tasks.md') `
                'A failed mandatory Implement hook should record the failure without failing the host process.'
            Assert-That ((Get-Content -Raw -LiteralPath $unrelatedContextPath) -ceq $unrelatedContext) `
                'An isolated feature hook must not overwrite unrelated feature context.'
        }
        finally {
            if ($null -eq $previousSpecifyRoot) { Remove-Item Env:SPECIFY_INIT_DIR -ErrorAction SilentlyContinue }
            else { $env:SPECIFY_INIT_DIR = $previousSpecifyRoot }
            Remove-Item -LiteralPath $fixtureRoot -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    else { Write-Output 'Companion hook fixture skipped: no python3/python executable is available.' }
}

if ($Scenario -in 'All', 'Handover') {
    Assert-That ($delivery -match 'revalidate the selected action') 'FR-019 Gitflow must revalidate the action immediately before execution.'
    Assert-That ($delivery -match 'Reuse a matching open PR' -and $delivery -match 'separately authorized') 'FR-020 Gitflow must reuse matching PRs and require authorization for protected actions.'
    Assert-That ($delivery -match 'approved head' -and $delivery -match 'merge result' -and
        $delivery -match 'explicit closure authorization') 'FR-021 EndBuild requires matching review, integration and explicit closure evidence.'
    Assert-That ($delivery -match 'repair only publication') 'FR-022 a confirmed closure with pending publication must not be repeated.'
    Assert-That ($build -match 'independent issue' -and $build -match 'prerequisite merge') 'FR-038 automatic backlog advancement requires verified handover and dependency checks.'
}

Write-Output "OnyxKit Build policy behavior and conversational host contract checks passed ($Scenario)."
