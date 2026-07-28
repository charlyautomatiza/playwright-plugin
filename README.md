# playwright-plugin

Multi-skill plugin for Claude Code focused on frontend testing workflows with Playwright.

This repository is self-contained: each skill includes its own operational instructions and local evidence inside its own references folder.

## Current project structure

| Skill folder | Purpose |
|--------------|---------|
| skills/playwright-master/ | Main gateway for cross-capability Playwright workflows (exploration, test generation, debugging, and best-practice audits). |
| skills/exploratory-testgen/ | Non-invasive exploratory testing and critical flow discovery. |
| skills/frontend-orchestrator/ | Layered suite orchestration across UI, API/mock, accessibility, and visual coverage. |
| skills/dynamic-mocker/ | Deterministic API and network mocking patterns using route interception and fulfill strategies. |
| skills/a11y-sentinel/ | Accessibility coverage with axe-core and semantic validation checks. |
| skills/visual-guard/ | Visual regression strategy using screenshot assertions and deterministic setup. |

## Plugin conventions

- Each skill is fully self-contained.
- The name field in every SKILL.md matches its folder name (kebab-case).
- Each skill references only files within its own references folder.
- Practices are bundled per skill for autonomous usage.

## Quick usage

Example prompts:
- Explore this web app and propose critical user-flow test cases -> exploratory-testgen.
- Mock /api/users with both 200 and 500 responses -> dynamic-mocker.
- Build a full suite with UI + API/mock + accessibility + visual checks -> frontend-orchestrator.
- Audit visual regressions for the dashboard -> visual-guard.
- Add accessibility checks for checkout -> a11y-sentinel.

Use playwright-master as the default entry point when a request spans multiple capabilities.

## Status

Organized as a modular, production-oriented skillset for Claude Code.