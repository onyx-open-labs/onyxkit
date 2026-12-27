# Behaviour-Focused Testing

Follow [the Onyx Base Constitution](../constitution/constitution.md#iii-behaviour-focused-testing) and use the project's supported test tools.

## Requirements

- Behaviour changes require appropriate automated tests. When automation is impractical, record the reason and provide alternative evidence.
- Test observable behaviour and keep tests deterministic, independent and repeatable. Cover successful and failing paths through critical workflows.
- Assess test quality and relevant coverage. A coverage percentage alone is insufficient evidence.

## Recommended practice

Start a behavioural fix with a failing reproduction where practical. After the fix, run the reproduction and the related regression checks using the entry points callers use. For changes limited to documentation, verify the affected links, examples and instructions as applicable.

Derive verification from the project's risk and measurable acceptance criteria. Report what ran, what passed or failed, and any checks that were blocked or omitted.
