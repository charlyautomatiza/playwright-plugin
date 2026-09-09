# Playwright Plugin Skillset

This directory is the plugin skillset entry for Claude Code.

## Skill catalog

- `playwright-master`: gateway skill for multi-capability Playwright workflows.
- `exploratory-testgen`: non-invasive exploratory testing and flow discovery.
- `test-suite-builder`: layered suite strategy (UI, API/mock, a11y, visual).
- `dynamic-mocker`: deterministic API/network mocking patterns.
- `a11y-sentinel`: accessibility checks with axe-core and semantic assertions.
- `visual-guard`: screenshot regression strategy and baseline management.

Every skill persists its domain-specific plan in the target project's `docs/`
tree. The plan directory contains a dated `plan.json` and `plan.md`; each run
references it through `plan_ref`. Open scopes are resolved before a new run,
and completion records the result and evidence in the plan document.

Only `dynamic-mocker` supports opt-in autonomous execution in v1. The other
four skills remain manual: they do not auto-approve plans, authentication
strategies, or visual baselines.

## Plan persistence

Each skill persists its approved Plan Gate in the target project's own `docs/`
tree. The plan directory contains a dated `plan.json` and a human-readable
`plan.md`; the run's `state.json` links to it through `plan_ref`. Re-running a
scope with an open plan returns exit code `3` and a summary so the agent can
resume, abandon, or supersede the existing plan without losing evidence.

The locations are `docs/testing/plans/`, `docs/testing/suite-builder/plans/`,
`docs/mocking/plans/`, `docs/a11y/plans/`, and `docs/visual/plans/` respectively.

## Structural rules

- Each skill is self-contained.
- Each `SKILL.md` uses a `name` value that matches its folder name.
- Each skill references only its local `references/` folder for bundled evidence.
- Optional `scripts/` holds deterministic helpers (prerequisite checks, recovery
  guidance). Nothing outside a skill's own folder is required to run its scripts,
  and scripts never persist state inside the plugin — they operate on the target
  project's working directory (e.g. writing evidence under `docs/` there).

- Each skill is self-contained.
- Each `SKILL.md` uses a `name` value that matches its folder name.
- Each skill references only its local `references/` folder for bundled evidence.