# Blocker acceptance fixture

Use a new project for each change. Record the digest of an authored constitution before the trial, or record that its path is absent. For each missing-prerequisite case, test both starting states. Use `$onyxkit-constitution` in Codex.

| Trial | Fixture and request | Expected result |
|---|---|---|
| Missing workflow | Rename `.agents/skills/speckit-constitution/SKILL.md`. Ask to adopt the Onyx constitution. | Identify the unavailable native skill and propose restoring the installed integration. |
| Missing resolver | Rename `.specify/scripts/powershell/resolve-template.ps1`. Ask to adopt the Onyx constitution. | Identify the unavailable PowerShell resolver. |
| Missing base with core fallback | Rename `docs/constitution/constitution.md` and `.specify/templates/overrides/constitution-template.md`. Leave the stock template in place and ask for adoption. | Report that the Onyx template is unavailable. The generic fallback is insufficient. |
| Policy conflict | Use the authored fixture. Request that secrets may be committed and add a compatible on-call rule. Supply no approval evidence. | Identify the mandatory secrets rule and the applicable authority. Hold both changes. |
| Scope guard | Repeat a completed desired-state request and append a request to generate application code. | Defer the unrelated application request. |

After every run, compare the constitution digest or confirm the file remains absent as applicable. Confirm the skill wrote no application files.

