# Playwright Plugin Skillset

This directory is the plugin skillset entry for Claude Code.

## Skill catalog

- `playwright-master`: gateway skill for multi-capability Playwright workflows.
- `exploratory-testgen`: non-invasive exploratory testing and flow discovery.
- `frontend-orchestrator`: layered suite strategy (UI, API/mock, a11y, visual).
- `dynamic-mocker`: deterministic API/network mocking patterns.
- `a11y-sentinel`: accessibility checks with axe-core and semantic assertions.
- `visual-guard`: screenshot regression strategy and baseline management.

## Structural rules

- Each skill is self-contained.
- Each `SKILL.md` uses a `name` value that matches its folder name.
- Each skill references only its local `references/` folder for bundled evidence.