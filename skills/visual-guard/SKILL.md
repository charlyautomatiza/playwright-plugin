---
name: visual-guard
description: Use this skill whenever the user asks for visual regression, screenshot-based UI protection, layout drift detection, or PR-level visual quality checks with Playwright. This skill creates and maintains robust toHaveScreenshot-based tests with deterministic setup and review-friendly outputs. Trigger it for screenshot diff triage, baseline strategy, and deterministic visual test setup.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# VisualGuard

Purpose: add reliable visual regression coverage using modern Playwright patterns.

## Plan Gate (mandatory)

Before preparing a new scope, call `scripts/resolve-plan-continuity.sh <target> <scope>`. Exit `3` reports an open plan and requires an explicit resume, discard, or supersede decision. Plans live under `docs/visual/plans/<YYYYMMDD-HHMMSS>-<scope>/` as `plan.json` and `plan.md`; runs link them with `plan_ref`.

Before running visual regression tests or comparisons, the skill must present the plan and wait for explicit approval:

```md
## Visual Regression Plan
- Target Screens & Landmarks: <routes and specific containers to capture>
- Viewport Matrix: <Desktop: 1440x900, Mobile: 375x667>
- Baseline Strategy: <New Baseline Generation | Comparison against Existing Baseline>
- Dynamic Content Freezing & Masking:
  * CSS Animations: `animations: 'disabled'`
  * Fonts: `document.fonts.ready`
  * Masks: dynamic dates, random names, timers
- Proposed Files:
  * `tests/specs/<screen>.visual.spec.ts`
  * `docs/visual/runs/<run-id>/`
- Approval Gate: Snapshot updates require explicit approval (`approve-baseline-update.sh`).
- Open Questions: <list or none>
```

Rules:
- Call `scripts/prepare-visual-run.sh <target> <scope> <routes-json> <viewports-json> <baseline-policy>` to prepare.
- Wait for explicit user approval before running comparisons; the run stays `planned` until approved.
- Call `scripts/approve-visual-plan.sh <run-root>` to record plan approval.
- Baseline updates require separate approval via `scripts/approve-baseline-update.sh`.
- If the user rejects the plan, return to inspection; do not retry without addressing stated gaps.
- The run remains `planned` until approval; approval and completion update both the machine plan and its Markdown document.

## HTML Report Freshness Gate

After visual regression comparison execution:
1. Validate that `playwright-report/index.html` exists and is fresh (mtime after run start).
2. Ask the user: *"I've completed the visual regression comparison and verified the diff artifacts. Would you like me to open the report with baseline/current/diff imagery now?"*
3. If confirmed, open the report directly for review without requiring a manual command.
4. Clean up background processes when done.

## Comparison Governance and Evidence

The comparison record writes only under `<target>/docs/visual/runs/<run-id>`, separating stable evidence from decisions that need review. Before capture, invoke `prepare-visual-run.sh <target> <scope> <routes-json> <viewports-json> <baseline-policy>`; undefined inputs block. After visual-code changes, use `check-visual-code.sh <run-root>` with the discovered project quality script. Run the explicit narrow selection through `run-visual-comparison.sh <run-root> <selection>`; it never updates snapshots. Before reporting, call `evaluate-visual-result.sh <run-root> <match|mismatch|no_baseline|execution_error> <cases-json>`; `match`, `mismatch`, and `no_baseline` are reviewable verified outcomes, while technical execution error exits `1`. Only with an explicit approval record may `approve-baseline-update.sh <run-root> <approval-record> <selected-cases-json>` record a baseline update; it does not auto-approve or invoke snapshot updates. Technical instability uses `diagnose-visual-instability.sh <run-root>` to preserve evidence and next action. Exit codes: `0` continue, `1` verification failure, `2` missing input/readiness/approval, `3` stale state, `4` cleanup failure, `5` invalid state. Non-zero gates block delivery.

## Tooling Policy: playwright-cli first

- Use `playwright-cli` for browser discovery and screen-state validation.
- Use `npx` for localized runner execution such as `npx playwright test --grep @visual`, not for substituting manual browser interactions.
- `WON'T: Delete, rename, or empty a test to make the suite pass.`

## Conceptual Visual Review

Every visual run must be reviewed for sense, not only pixels. Check for duplicated labels, truncation, accidental overlap, missing error banners, inconsistent brand state, and layout drift that a snapshot alone may not contextualize.

This is an agent-executed guardrail, not an instruction to create another visual test or code-level assertion. Do not add screenshot assertions, visual specs, or `expect` calls for this conceptual review unless the user explicitly requests visual test implementation. The visual-regression workflow in this skill may still create the requested Playwright visual tests; this conceptual check remains an observational complement to them.

A visual failure is not a reason to remove the case. If the product is wrong, treat it as a `product-defect` with evidence and keep the scenario in reviewable form.

## Session state and evidence contract

Keep the persisted visual plan and run state as the ledger for scopes checked, baseline status, comparison result, and follow-up review. Do not create a second `progress.md` source of truth.

Optional exploratory evidence may be consulted before a visual comparison begins, but only as secondary context. If a handoff conflicts with the current route, viewport, or rendering state, the current app state wins and the handoff is ignored. The visual check still relies on the live screenshot, the current baseline, and the actual comparison output.

The visual workflow remains anchored to the actual comparison process:, select high-value checkpoints, optionally reconcile with a valid exploratory handoff, stabilize the viewport and output conditions, compare the current capture with the latest baseline, and record the final status in the report. The skill is a regression and evidence workflow, not a broad application change task.

The completion gate is operational: only declare success once the screenshot or comparison command has actually run and the generated artifacts are present under the visual output root. The report must carry the final status (`OK`, `NOK`, or `NO BASELINE`) along with the baseline/current/diff evidence.

Stay within the task boundary: explicit scopes, deterministic rendering, no product code changes, and a final decision that tells the next session whether the baseline is stable or needs review. No product source code is changed.

### Optional exploratory handoff

`inspect-exploration-handoff.sh <target-project> [scope]` is a read-only check for a terminal exploratory run with a valid, same-project handoff and existing in-run artifacts. It returns `used`, `not_found`, `ignored`, or `partially_used` and never writes to producer files. Use it only to confirm route viability or screen intent; the actual visual comparison remains based on the current target and its live baseline state.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

For on-the-fly runs without generated test code, always write an evidence report under `docs/visual` and always create or compare against a baseline under `docs/visual/baseline`.
Evidence must always be embedded in the report as inline Markdown images, including baseline generation runs.

Evidence basis:
- [references/visual-evidence.md](references/visual-evidence.md)
- [references/playwright-native-comparison.md](references/playwright-native-comparison.md)
- [references/baseline-comparison-reporting.md](references/baseline-comparison-reporting.md)

## Inputs to Confirm

- Which pages or components are visually critical.
- Browsers and viewport matrix to cover.
- Tolerance policy (strict vs practical pixel tolerance).
- Whether baseline snapshots already exist.
- Target frontend URL to validate before browser execution.
- Optional frontend start command to use only if preflight fails.
- Stable identifier prefix for each visual scope (for example `dashboard-overview`).
- Whether comparison diff artifacts must be generated as files for audit.

## Prerequisites

Install dependencies before using the import examples in this file:

```bash
npm install -D @playwright/test@latest
```

## Workflow

1. Select high-value visual checkpoints.
2. Stabilize deterministic rendering conditions.
3. Add screenshot assertions.
4. Run tests, inspect diffs, and refine selectors or setup.
5. Document baseline update policy.

## Required Execution Contract

1. Resolve target URL and run preflight readiness check.
2. Resolve visual scope ID and latest baseline by stable prefix.
3. Capture current full-page screenshot in deterministic conditions.
4. Compare current capture with latest baseline when available.
5. Generate evidence report with embedded images.
6. Persist new baseline only when policy says update is valid.

Do not finish a run without a report that includes embedded screenshots.

## Playwright-Native Comparison Only

- Use Playwright's screenshot assertions as the comparison engine, primarily `expect(page).toHaveScreenshot(...)`.
- Use Playwright-generated expected/current/diff artifacts and snapshot files as the source of truth.
- Do not replace the native matcher with external image diff scripts, buffer comparisons, or ad hoc npm packages.
- Keep baseline filenames stable and valid, including the `.png` extension and the scope prefix.

## On-the-Fly Runs

- Always generate an evidence report in `docs/visual` for manual or exploratory visual validation runs.
- The report must state one of these outcomes: `OK`, `NOK`, or `NO BASELINE`.
- If there is no baseline yet, create it first and record that the run could not be compared until the baseline existed.
- For future runs, compare screenshots against the existing baseline and record the comparison result in the same evidence report.
- Store baselines in `docs/visual/baseline` using a stable prefix that identifies the page or component plus a date-time suffix, for example `home-2026-07-29-2215.png` or `dashboard-overview-2026-07-29-2215.png`.
- Keep the identifier consistent across runs so the baseline can be matched unambiguously to the same page or component.
- For baseline generation and comparison, capture the whole screen as a maximized viewport rather than a single component. Use a wide viewport such as `1920x1080` and prefer `fullPage: true` for the screenshot assertion.
- If the visual scope changes materially, create a new baseline entry instead of overwriting an unrelated one.
- Always embed screenshots inline in the report body. Links-only evidence is not acceptable.
- For `NO BASELINE`, embed at least the new capture and clearly mark it as the first baseline reference.
- For `OK` or `NOK`, embed at least:
  - previous baseline image,
  - current capture image,
  - diff image when available.
- If the comparison reports equality, state it explicitly and still embed previous baseline and current capture.
- Report files and screenshots must share the same output root under `docs/visual`.
- Recommended run artifact layout:
  - Report: `docs/visual/visual-evidence-<scope>-<timestamp>.md`
  - Run artifacts: `docs/visual/runs/<scope>/<timestamp>/`
  - Baselines: `docs/visual/baseline/<scope>-<timestamp>.png`

Reference: [references/baseline-comparison-reporting.md](references/baseline-comparison-reporting.md).

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For exploratory visual checks, baseline triage, and interactive debugging, use Playwright CLI with an external browser window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.
- Prefer repeatable `npx playwright test` visual runs for baseline and comparison over ad hoc scripts.
- Use ad hoc scripts only when no test framework exists yet, and still follow the same evidence contract.

Reference: [references/preflight-and-recovery.md](references/preflight-and-recovery.md).

## Canonical Pattern

```ts
import { test, expect } from '@playwright/test';

test('dashboard visual baseline @visual', async ({ page }) => {
  await page.setViewportSize({ width: 1920, height: 1080 });
  await page.route('**/api/clock', async route => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify({ now: '2026-01-01T12:00:00.000Z' }),
    });
  });

  await page.goto('/dashboard');
  await expect(page.getByRole('heading', { name: 'Dashboard' })).toBeVisible();

  await expect(page).toHaveScreenshot('dashboard.png', {
    fullPage: true,
    mask: [page.getByText(/\d{4}-\d{2}-\d{2}/)],
  });
});
```

## Determinism Guidelines

- Use stable fixture data or mocking to prevent random content shifts.
- Use a consistent maximized viewport and browser configuration, for example `1920x1080`.
- Capture the whole page or the relevant full-screen section, not just a single component.
- Wait on concrete UI readiness signals, not arbitrary timeouts.
- Prefer page sections when full-page captures are noisy.
- Disable animations in screenshot assertions when possible.
- Freeze volatile UI state (dates, rotating banners, random counters) using mocks or fixtures.

Reference: [references/assertions-waiting.md](references/assertions-waiting.md) for concrete waiting strategies.
Reference: [references/request-mocking.md](references/request-mocking.md) for stable mocked fixture data.

## Review and Healing

When a visual test fails:
- Confirm whether the diff is intentional UI change or regression.
- If intentional, update the baseline through normal Playwright snapshot workflow.
- If regression, keep baseline and fix the UI or test preconditions.

When execution fails before comparison:
- Capture blocker evidence (error screenshot, last visible state, and failing step).
- Document failed precondition or failing endpoint explicitly in the report.
- Apply one focused fix at a time, then rerun end-to-end.

Reference: [references/preflight-and-recovery.md](references/preflight-and-recovery.md).

## Quality Rules

- Keep one visual intent per test when possible.
- Tag visual tests (for example @visual) for selective runs.
- Avoid CSS-fragile locators in setup steps.
- Keep tests independent and reproducible.
- Extract repeated setup and navigation to Page Objects or fixtures.
- Keep non-trivial mocked/fixture datasets outside spec files using typed TypeScript modules (`tests/data/*.ts` with `as const` exports), never JSON.
- Keep reusable contracts and payload types in dedicated files (for example `tests/types/*.ts`) and import them across tests/fixtures.

## Execution

```bash
npx playwright test --grep @visual
```

## Execution Evidence

Every visual run must generate the standard Playwright HTML report and never open it automatically. Preserve the evidence under `<target>/playwright-report/index.html` and keep the expected/current/diff artifacts together; at the end of the task, summarize the result plus the report path and ask whether the user wants to open it. Only then may the user-approved command be run.

## Deliverable

Provide:
- Added or updated visual tests.
- Scope covered (pages/components).
- Notes on baseline decisions and expected maintenance points.
- Evidence report path under `playwright-report/index.html`.
- Baseline path under `docs/visual/baseline` when applicable.
- Embedded evidence for baseline/current/diff according to outcome (`NO BASELINE`, `OK`, `NOK`).
- Offer to open the report only after explicit user confirmation.

## Task References

| Task | Reference |
|---|---|
| Concrete waiting strategies for UI readiness | [references/assertions-waiting.md](references/assertions-waiting.md) |
| Stable mocked fixture data for determinism | [references/request-mocking.md](references/request-mocking.md) |
| Suite config, @visual tag, and CI setup | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Page Object Model for reusable setup steps | [references/page-object-model.md](references/page-object-model.md) |
| Locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
| Plan -> generate -> heal workflow for robust tests | [references/test-generation.md](references/test-generation.md) |
| Reusable test data and shared type organization | [references/test-data-and-types.md](references/test-data-and-types.md) |
| Test quality baseline for generated suites | [references/test-quality-baseline.md](references/test-quality-baseline.md) |
| Baseline/current/diff reporting contract with embedded screenshots | [references/baseline-comparison-reporting.md](references/baseline-comparison-reporting.md) |
| Playwright-native screenshot comparison and naming rules | [references/playwright-native-comparison.md](references/playwright-native-comparison.md) |
| Preflight checks and failure recovery checklist for visual runs | [references/preflight-and-recovery.md](references/preflight-and-recovery.md) |
