# Data Model: Clean Code Standard

This feature publishes guidance and introduces no persisted data, runtime entities, state transitions, or schema changes.

## Documentation units

| Unit | Role | Relationships and constraints |
| --- | --- | --- |
| Coding topic | `docs/standards/coding.md`, the user-facing standard | Indexed by `docs/standards/README.md` and selected by `.agents/skills/onyx-standards/SKILL.md`; links to existing specialist topics |
| Standards index | Existing entry point and authority/adoption explanation | Its Coding entry must continue to resolve to `coding.md` |
| Onyx standards skill | Existing workflow entry point for agents and contributors | Its coding/refactoring mapping must continue to resolve to `coding.md` |
| Specialist topics | Existing detail on architecture, testing, errors, logging, security/configuration, and compatibility | Coding topic links to these local pages without restating their full rules |
| Spec Kit feature artifacts | `spec.md`, `plan.md`, and `tasks.md` | The standard describes their respective roles as requirements, design boundaries/standards decisions, and implementation/verification work |

## Content validation rules

- Shared requirements must be separated from recommended practices.
- Any language-specific example must identify its language and applicable stack.
- Local links must resolve within the repository.
- Guidance must cover each functional requirement in `spec.md` and preserve the existing index/skill entry points.
