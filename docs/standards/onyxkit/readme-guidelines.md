# README Guidelines Standard

Use the root `README.md` to explain what the repository provides, help readers complete their first supported use, and point them to maintained guidance. Apply this standard when creating, updating, or reviewing a README in an Onyx repository. Choose sections that fit the audience and the project's capabilities. A small library or script can use a short overview, a first-use example, and links to any applicable guidance.

## Project overview

Use the project or repository name as the top-level heading. Explain what the project provides, who uses it, and the problem it solves. Summarise important system boundaries and integrations when they help readers get oriented. Link to maintained architecture or design documents for details.

## Getting started

List prerequisites and versions where compatibility matters. Show the shortest supported path to a successful first run or use. Include applicable clone or installation steps, dependencies, required services, commands, and the expected result. Include build, test, and run commands where the project supports them. If readers would expect a test command and no automated tests are available, say so.

## Configuration

Document the configuration keys readers need, what each key controls, whether it is required, and any relevant default. Show placeholders for secrets and link to the project's approved setup method. Keep credentials, tokens, private keys, and other sensitive configuration out of README prose, output samples, and copyable commands. Follow the [security and configuration guidance](./configuration-security.md).

## Repository navigation

Explain key repository paths when they help readers find their way. Link to maintained architecture, contribution, engineering standards, and release or compatibility guidance where available. If the repository configures an agent integration, link to the actual instruction file that integration uses. Keep summaries brief and direct readers to the maintained procedures for details.

## Deployment and support

For repositories with deployed components, link to applicable deployment and promotion instructions. Show readers where to find health checks, logs, dashboards, and runbooks when available. Identify the established owner and support channel, using team or role names where applicable. Summarise project-specific security considerations for setup or operation and link to the maintained guidance.

## Maintain and verify

- Check instructions against the current repository tree, dependency or tool manifests, supported scripts, and CI definitions where present. Prefer supported repository entry points. State the platform, shell, working directory, and permissions when they affect a command.
- Update affected README content and the maintained pages it links to when setup, usage, architecture, release, or support changes. Use descriptive headings, fenced command blocks, relative links for local files, and tables where they help readers scan structured information.
- Check changed paths and local links, including case. Run changed commands and examples when practical and confirm that the prerequisites and outputs match the instructions. Record verification limits and any missing maintainer inputs in the delivery summary.
- Assess README impact using this standard alongside the [Onyx Documentation Maintenance skill](../../../.agents/skills/onyxkit-docs-maintenance/SKILL.md).

## Spec Kit projects

Keep the README focused on current onboarding and supported usage. Link to the adopted project constitution, the local standards index, and relevant feature documentation when those links help contributors navigate. Keep requirements and acceptance criteria in the relevant specification or contracts, implementation details in the plan, and delivery work in tasks. Update the README when a change affects readers' setup, usage, or support workflow.
