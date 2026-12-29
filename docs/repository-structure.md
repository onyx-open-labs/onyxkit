# Standard .NET repository structure

The common folders keep source, tests, documentation, automation, and delivery assets in predictable places.

## Common folders

- `.github/` holds GitHub-specific repository automation.
- `.github/workflows/` holds workflow definitions for build, test, and release automation.
- `docs/` holds technical documentation and handover material.
- `docs/architecture/` holds system views, integration diagrams, and architecture overviews.
- `docs/design/` holds detailed technical designs.
- `docs/decisions/` holds architecture decision records.
- `docs/operations/` holds support, deployment, recovery, and handover guidance.
- `docs/api/` holds API and interface documentation.
- `docs/standards/` holds applicable engineering standards.
- `docs/standards/onyxkit/` holds the standards shipped by OnyxKit.
- `src/` holds production projects. Give each project a folder named for its project and assembly.
- `tests/` holds automated test projects. Mirror production project names where practical.
- `build/` holds shared local and CI scripts for building, testing, packaging, and publishing.
- `deploy/` holds deployment definitions, release assets, and environment configuration without secrets.

## Optional folders

- `.github/actions/` holds reusable composite actions where needed.
- `deploy/docker/`, `deploy/bicep/`, `deploy/scripts/`, and `deploy/environments/` hold container definitions, infrastructure templates, deployment commands, and environment settings. Use `deploy/installers/` for applicable desktop packaging.
- `.agents/skills/` and `.codex/` hold optional repository-scoped skills and Codex configuration.
- `.specify/` and `specs/` hold optional Spec Kit configuration and feature artifacts. Retain the structure produced by the installed tooling.

A simple solution can start with one production project and one test project. Add separate domain, application, infrastructure, or host projects when their responsibilities justify separate boundaries. Choose project subfolders once the application type and architecture are known.

Source standard: [Standard .NET Repository Structure](https://onyxdigital.atlassian.net/wiki/x/C4C6m).
