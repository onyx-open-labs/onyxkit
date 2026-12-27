# Documentation Surface Model

This feature changes static documentation. It has no runtime entities, stored records, validation state, or state transitions.

| Surface | Role | Relationship | Acceptance checks |
| --- | --- | --- | --- |
| `docs/standards/testing.md` | Canonical cross-stack testing guidance | Referenced by the index and the standards skill | Covers FR-001–FR-009; retains explicit successful and failing paths through critical workflows |
| `docs/standards/README.md` | Standards discovery index | Links to the canonical testing topic | Link target resolves to `./testing.md` (FR-010, SC-001) |
| `.agents/skills/onyx-standards/SKILL.md` | Topic selection and application procedure | Links readers to the canonical testing topic | Testing entry resolves to `../../../docs/standards/testing.md` (FR-010, SC-001) |

Both navigation surfaces must reach the same canonical topic. The OK-12 additions to the topic must keep the existing critical-workflow success/failure bullet unchanged, leaving OK-11 free to add its error-handling cross-reference to that same bullet in a separate branch.
