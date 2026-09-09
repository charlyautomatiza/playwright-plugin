# playwright-plugin

Multi-skill plugin for Claude Code or any other Coding Agent focused on frontend testing workflows with Playwright.

This repository is self-contained: each skill includes its own operational instructions and local evidence inside its own references folder.

## Installation

Add the plugin with:

```bash
npx skills add charlyautomatiza/playwright-plugin
```

## Current project structure

| Skill folder | Purpose |
|--------------|---------|
| skills/exploratory-testgen/ | Non-invasive exploratory testing and critical flow discovery. |
| skills/test-suite-builder/ | Layered suite orchestration across UI, API/mock, accessibility, and visual coverage. |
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
- /exploratory-testgen Explore this web app and propose critical user-flow test cases.
- /dynamic-mocker Mock /api/users with both 200 and 500 responses.
- /dynamic-mocker Run autonomously without human approval, using a new plan.
- /dynamic-mocker Run autonomously using plan docs/mocking/plans/<id>/plan.json.
- /test-suite-builder Build a full suite with UI + API/mock + accessibility + visual checks.
- /visual-guard Audit visual regressions for the dashboard.
- /a11y-sentinel Add accessibility checks for checkout.

Autonomous execution is opt-in and currently limited to `dynamic-mocker`.
Without an explicit autonomous request, mocking remains manual and waits for
plan approval. The other skills remain manual in this version.

## Status

Organized as a modular, production-oriented skillset for Claude Code or any other Coding Agent.