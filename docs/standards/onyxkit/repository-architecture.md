# Repository and architecture

Use this guidance for changes to repository layout, architecture, module references, CI or Spec Kit assets.

## Constitution requirements

Principle I of the [Onyx Base Constitution](../../constitution/constitution.md) requires the simplest architecture that meets requirements. Give layers, abstractions and dependencies a clear purpose. Separate core rules from infrastructure and presentation where those concerns exist. Follow the documented dependency directions and exclude circular module dependencies and production references to test-only components.

## Recommended practice

- Inspect the current layout, build settings and architecture decisions before moving a boundary. Prefer the framework's supported conventions and keep related source and tests easy to locate.
- When a change crosses modules, show what each module owns and which references change. Run the repository's dependency checks when available.
- Preserve the installed Spec Kit layout and verify tool entry points when moving workflow assets. Use the [OnyxKit .NET layout](../../repository-structure.md) as an example for applicable .NET projects.
