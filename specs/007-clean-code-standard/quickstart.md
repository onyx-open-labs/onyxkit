# Quickstart: Validate the Clean Code Standard

## Prerequisites

- A checkout of this repository with Python 3 available for the local-link check below.
- Read [the feature requirements](./spec.md) and [the proposed coding topic](../../docs/standards/coding.md).

## Check local Markdown links

From the repository root in PowerShell, run this Python standard-library check over the coding topic and its two discovery entry points. It reports missing local link targets; web links are outside this check.

```powershell
@'
from pathlib import Path
import re

files = [
    Path("docs/standards/coding.md"),
    Path("docs/standards/README.md"),
    Path(".agents/skills/onyx-standards/SKILL.md"),
]
missing = []
for source in files:
    content = source.read_text(encoding="utf-8")
    for match in re.finditer(r"(?<!!)\[[^\]]+\]\(([^)]+)\)", content):
        target = match.group(1).split("#", 1)[0]
        if not target or "://" in target or target.startswith("mailto:"):
            continue
        path = (source.parent / target).resolve()
        if not path.exists():
            missing.append(f"{source}: {target}")
if missing:
    print("Missing local links:")
    print("\n".join(missing))
    raise SystemExit(1)
print(f"Local Markdown links resolve in {len(files)} files.")
'@ | python -
```

Expected result: `Local Markdown links resolve in 3 files.`

## Walk through the acceptance scenarios

1. **Focused refactor**: In a consuming repository, identify the current observable behaviour and relevant tests. Confirm the standard says to keep the change focused, preserve behaviour, and use deterministic behaviour-focused checks. Record a blocked or omitted check and alternative evidence if needed.
2. **Intended contract change**: Identify affected consumers and compatibility or persisted-data impact. Confirm the standard directs contributors to update affected tests and documentation and migration guidance as applicable, then consult the contracts/compatibility topic.
3. **Spec Kit change**: Follow the topic’s guidance and confirm `spec.md` owns intended behaviour and acceptance criteria, `plan.md` owns design boundaries and standards decisions, and `tasks.md` owns implementation and verification work.
4. **Stack applicability**: Check that the C# example says it applies to .NET and that shared guidance remains usable by projects in other stacks.

Expected result: each walkthrough reaches the applicable guidance without depending on a particular product implementation, and a reader can distinguish requirements from recommendations and stack-specific examples.
