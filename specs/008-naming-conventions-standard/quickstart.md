# Quickstart: Validate the Naming Conventions Standard

## Prerequisites

- Check out the feature branch and open the repository root in PowerShell 7 or later.
- Review the active feature specification and plan before judging content.

## Validation scenarios

1. Confirm `docs/standards/naming-conventions.md` exists and has the intended exact casing.
2. Open `docs/standards/README.md` and `docs/standards/coding.md`. Follow each direct relative link to `naming-conventions.md`; both must resolve to the same file.
3. Review the new page against the OK-7 acceptance criteria: domain vocabulary and intent, side effects, casing and paths, test names and conditions, ecosystem/local conventions, .NET-scoped examples, public-name compatibility, and Spec Kit artifact alignment.
4. Search the new page for language-specific conventions. Confirm each .NET project, namespace, identifier, and test convention is clearly scoped to .NET.
5. Review changed links and references for case-sensitive path mismatches.

## PowerShell link target check

Run from the repository root:

```powershell
$targets = @(
    [pscustomobject]@{ File = 'docs/standards/README.md'; Link = './naming-conventions.md' },
    [pscustomobject]@{ File = 'docs/standards/coding.md'; Link = './naming-conventions.md' }
)

foreach ($entry in $targets) {
    $sourcePath = Join-Path (Get-Location) $entry.File
    $targetPath = [System.IO.Path]::GetFullPath((Join-Path (Split-Path $sourcePath) $entry.Link))
    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        throw "Missing link source: $($entry.File)"
    }
    if (-not (Test-Path -LiteralPath $targetPath -PathType Leaf)) {
        throw "Broken link from $($entry.File): $($entry.Link)"
    }
    Write-Output "$($entry.File) -> $($entry.Link): OK"
}
```

Expected outcome: each source points to the existing `docs/standards/naming-conventions.md`. The path existence check does not establish semantic correctness; complete the content and casing review above as well.

## Scope of verification

No build or runtime test is expected because the feature adds documentation only. Report any unavailable Markdown lint or link checker accurately rather than implying it ran.
