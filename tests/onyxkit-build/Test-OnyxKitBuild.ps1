#Requires -Version 7.0

param(
    [ValidateSet('All', 'Active', 'Pause', 'Handover')]
    [string]$Scenario = 'All'
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = Join-Path $PSScriptRoot '../..'
$skill = Get-Content -Raw -LiteralPath (Join-Path $repositoryRoot '.agents/skills/onyxkit-build/SKILL.md')
$failures = [System.Collections.Generic.List[string]]::new()

function Get-Section([string]$Heading) {
    $pattern = '(?ms)^## ' + [regex]::Escape($Heading) + '\r?$\n(.*?)(?=^## |\z)'
    return [regex]::Match($skill, $pattern).Groups[1].Value -replace '\s+', ' '
}

function Assert-WorkflowRule([string]$Text, [string]$Pattern, [string]$Message) {
    if ($Text -cnotmatch $Pattern) {
        $failures.Add($Message)
    }
}

$statusRules = Get-Section 'Jira Status Updates'
Assert-WorkflowRule $statusRules 'Read the current Jira issue status.*already matches the target, skip the transition.*resolve an available transition.*confirm.*status Jira returns' 'A Jira move must read current status, skip an exact match, resolve an available destination and confirm the returned status in that order.'

if ($Scenario -in 'All', 'Active') {
    $phaseNames = @('Specify', 'Plan', 'Tasks', 'Implement', 'Converge')
    $configuration = Get-Section 'Workflow Configuration'
    $configuredPhases = @([regex]::Matches($configuration, '\| (Specify|Plan|Tasks|Implement|Converge)\s+\|') | ForEach-Object { $_.Groups[1].Value })
    if (($configuredPhases -join ',') -cne ($phaseNames -join ',')) {
        $failures.Add('The configuration must retain all five active phases in order.')
    }
    for ($index = 0; $index -lt $phaseNames.Count; $index++) {
        $phase = $phaseNames[$index]
        $instructions = Get-Section "Phase $($index + 1): $phase"
        Assert-WorkflowRule $instructions 'Instructions: 1\. Confirm `In Progress` using \[Jira Status Updates\]\(#jira-status-updates\) before starting or resuming work' "$phase must confirm In Progress before work starts or resumes."
    }
}

if ($Scenario -in 'All', 'Pause') {
    $executionRules = Get-Section 'Execution Rules'
    $failureHandling = Get-Section 'Failure Handling'
    Assert-WorkflowRule $executionRules 'Pause when a phase fails, a blocker prevents progression, or a review gate or workflow action requires human approval\. Follow \[Failure Handling\]' 'Failed phases, blockers and required human approval must invoke the pause rules.'
    Assert-WorkflowRule $failureHandling 'review gate or a blocker.*Confirm `In Review` using \[Jira Status Updates\]' 'Review-gate and blocker pauses must confirm In Review through the shared rules.'
    Assert-WorkflowRule $failureHandling 'Before resuming.*confirm `In Progress` using \[Jira Status Updates\]' 'Resuming from either pause must confirm In Progress before work resumes.'
    Assert-WorkflowRule $statusRules 'preflight cannot verify either status, report the blocker before kickoff' 'Preflight must surface unavailable or unverified statuses as blockers.'
    Assert-WorkflowRule $statusRules 'current-status read or transition lookup fails.*destination is unavailable.*transition fails.*returned status does not match.*report a blocker.*actual Jira status.*Do not claim.*target was reached' 'Failed lookups and unavailable, failed or mismatched moves must report the actual Jira status and never claim success.'
    Assert-WorkflowRule $statusRules 'Stop work that requires the unconfirmed target' 'An unconfirmed Jira status must block dependent work.'
}

if ($Scenario -in 'All', 'Handover') {
    $closeout = Get-Section 'Phase 6: Manager Closeout'
    Assert-WorkflowRule $closeout 'After Manager Closeout verifies the change and confirms the pull request.*confirm[s]? `In Review` using \[Jira Status Updates\].*UAT and final approval' 'Closeout must confirm In Review through the shared rules after pull request verification and before final approval.'
    Assert-WorkflowRule $statusRules 'Never transition to `Done` as part of the build' 'Build completion must leave Done to a separate approval decision.'
}

if ($failures.Count -gt 0) {
    throw ($failures -join [Environment]::NewLine)
}

Write-Output "OnyxKit Build workflow instruction checks passed ($Scenario)."
