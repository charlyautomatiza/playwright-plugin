# AGENTS.md

## 1. Purpose & Scope
This file is the operating manual for AI coding agents working in this repository.
Use it to make consistent, safe, and testable changes to the skills library.
Primary repo goal: build and evolve reusable AI skills for Playwright frontend testing workflows (exploratory testing, layered test suite building, dynamic API mocking, accessibility audits, and visual regression).
Primary audience: coding agents (Claude, Cursor, Copilot, Grok, and similar).

## 2. Repository Snapshot
Core folders:
- `skills/exploratory-testgen/`: non-invasive exploratory testing and critical UI flow discovery.
- `skills/test-suite-builder/`: layered suite orchestration across UI, API/mock, accessibility, and visual coverage.
- `skills/dynamic-mocker/`: deterministic API and network mocking patterns using route interception.
- `skills/a11y-sentinel/`: accessibility coverage with axe-core and semantic validation checks.
- `skills/visual-guard/`: visual regression strategy using screenshot assertions (`toHaveScreenshot`) and baseline management.
- `skills/<skill-name>/scripts/`: local deterministic bash helper scripts per skill (run state, readiness, evidence validation).
- `skills/<skill-name>/references/`: bundled domain guidance and evidence patterns per skill.

Operating model:
- Each skill is fully self-contained in its own folder under `skills/`.
- Skills are instruction-driven via `SKILL.md` files with YAML frontmatter.
- `references/` subfolders provide deeper domain guidance per skill.
- Helper scripts in `scripts/` operate on the target project's working directory and write runtime evidence artifacts under `docs/` in the target project.
- Scripts inside `skills/<skill-name>/scripts/` never persist state inside the plugin repository itself.

## 3. Operating Principles
### Think Before Coding
- State assumptions explicitly before implementing.
- If multiple interpretations exist, surface them instead of silently choosing one.
- Prefer a simpler approach when it solves the request.
- Stop and ask when ambiguity blocks correctness.

### Simplicity First
- Implement the minimum solution that satisfies the request.
- Do not add speculative flexibility, config, or abstractions.
- Avoid overengineering; simplify aggressively when possible.

### Surgical Changes
- Touch only the files and lines needed for the request.
- Match existing style and conventions.
- Do not refactor unrelated code.
- Remove only the unused code created by your own changes.

### Goal-Driven Execution
- Translate requests into verifiable success criteria.
- For multi-step work, define steps and a validation check per step.
- Iterate until checks pass or blockers are explicit.

## 4. Skill Architecture Standard
Each skill must be self-contained and predictable.

Required structure:
- `skills/<skill-name>/SKILL.md`
- `skills/<skill-name>/references/` with focused support docs and evidence patterns
- `skills/<skill-name>/scripts/` with deterministic helper scripts (`lib/env-setup.sh`, `lib/runtime.sh`, etc.)

`SKILL.md` baseline:
- YAML frontmatter with `name` (matching the folder name in kebab-case), `description` (using trigger language like "Use this skill whenever..."), and `allowed-tools` if required.
- Clear trigger language in `description`.
- Deterministic workflow instructions and explicit output/evidence contract.
- Code Modification Guardrail (never modify application code under test; allowed edits limited to test files, POMs, configs, and testing evidence docs under `docs/`).
- Browser execution policy (Playwright CLI preferred in separate window; external Chrome preferred, external Chromium fallback; no embedded editor tools unless requested).

## 5. Skill Lifecycle Workflow
Default testing lifecycle in this plugin skillset:
1. Discover critical user flows with `exploratory-testgen`.
2. Intercept and stub backend endpoints with `dynamic-mocker`.
3. Orchestrate layered test suites with `test-suite-builder`.
4. Enforce WCAG accessibility standards with `a11y-sentinel`.
5. Guard UI visual layout and prevent regression with `visual-guard`.

Lifecycle rules:
- Preserve Code Modification Guardrails across all skills (never modify target application source code).
- Scripts operate on the target project's working directory and write local evidence artifacts under the target's `docs/` directory (e.g. `docs/testing`, `docs/mocking`, `docs/a11y`, `docs/visual`).
- Standard exit codes across script gates: `0` continue/verified, `1` verification/domain failure, `2` missing readiness/input, `3` stale state, `4` cleanup failure, `5` invalid state/usage.
- Scripts in `skills/*/scripts/` must never persist state inside the plugin repository itself.

## 6. How to Create a New Skill
Use this checklist:
1. Define a narrow, high-value Playwright testing capability.
2. Create a folder under `skills/<skill-name>/` using kebab-case.
3. Write `skills/<skill-name>/SKILL.md` with YAML frontmatter where `name` matches the directory name.
4. Add clear trigger language in `description` ("Use this skill whenever...").
5. Include Code Modification Guardrails and Browser Execution Policy.
6. Add a local `references/` subfolder with focused support docs and evidence patterns.
7. Add a local `scripts/` subfolder with deterministic bash helper scripts (`lib/env-setup.sh`, `lib/runtime.sh`, etc.).
8. Ensure all script paths and reference links are relative to the skill's own directory.
9. Verify that the skill is completely self-contained and does not depend on or reference files from other skills.

## 7. How to Iterate Existing Skills
Iteration rules:
- Maintain self-containment; do not introduce cross-skill file references or dependencies.
- Ensure `name` in frontmatter matches the folder name.
- Update local `references/` or `scripts/` in tandem when modifying workflow steps.
- Preserve standard script exit codes (`0` to `5`) and evidence file path conventions.
- Change one concern at a time when possible.
- Prioritize deterministic behavior and evidence verification over stylistic rewrites.

## 8. Quality & Testing Standards
Minimum quality expectations:
- All bash scripts in `skills/*/scripts/` must use strict error handling (`set -euo pipefail`).
- Exit code discipline must be strictly enforced:
  - `0`: Success / continue
  - `1`: Verification / assertion failure
  - `2`: Missing readiness or input parameter
  - `3`: Stale run / state
  - `4`: Cleanup failure
  - `5`: Invalid usage or state transition
- Never modify application code under test (enforce Code Modification Guardrail).
- Output evidence artifacts must be written under the target project's `docs/` directory (`docs/testing`, `docs/mocking`, `docs/a11y`, `docs/visual`).

## 9. Hard Boundaries (Do Not Cross)
- Do not modify application code under test (frontend or backend source code).
- Do not create cross-skill dependencies (each skill must be self-contained).
- Do not reference files outside a skill's own folder in `SKILL.md` or `references/`.
- Do not make scripts write state inside the plugin repo — scripts operate on the target project's directory.
- Do not use embedded editor browser tools; use Playwright CLI in an external window.
- Do not silently invent missing requirements or hardcode sensitive values.
- Do not commit changes under `docs/` in this repository.

## 10. Commit Scope Rules
Commit policy for agent work:
- Keep commits scoped to the user request.
- Ensure every changed line is traceable to an explicit goal.
- Prefer one logical change set per commit.
- Include verification evidence in PR notes or commit message context.

Recommended branch naming:
- `docs/add-agents-md` for this change.
- `chore/<area>-<intent>` for maintenance.
- `feat/<skill-name>-<capability>` for skill additions or updates.

Before finalizing:
- Confirm file scope, line scope, and requirement coverage.
- Confirm output language is English.
- Confirm the document remains concise and actionable.
