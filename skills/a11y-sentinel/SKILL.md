---
name: a11y-sentinel
description: Use this skill whenever the user asks for accessibility testing, a11y audits in pull requests, semantic locator hardening, or prevention of usability regressions in frontend flows. This skill implements Playwright-based accessibility checks and integrates automated axe-core audits into repeatable tests. Trigger it for any request mentioning WCAG concerns, keyboard navigation, aria issues, or CI accessibility gates.
allowed-tools: Bash(npx:*) Bash(playwright-cli:*)
---

# A11ySentinel

Purpose: enforce accessibility quality as a first-class testing layer in Playwright workflows.

## Plan Gate (mandatory)

Before preparing a new scope, call `scripts/resolve-plan-continuity.sh <target> <scope>`. Exit `3` reports an open plan and requires an explicit resume, discard, or supersede decision. Plans live under `docs/a11y/plans/<YYYYMMDD-HHMMSS>-<scope>/` as `plan.json` and `plan.md`; runs link them with `plan_ref`.

Before running accessibility audits, the skill must present the plan and wait for explicit approval:

```md
## Accessibility Audit Plan
- Target Routes & Journeys: <routes to audit, e.g. /login, /dashboard, /derivations>
- Target Standard: <WCAG 2.1 AA | WCAG 2.2 AA>
- Critical Interactive States to Audit:
  * Modal dialogs, side drawers, alert banners
  * Keyboard navigation traversal (Tab, Enter, Escape, Shift+Tab)
  * Form validation error announcements (`aria-live`, `aria-describedby`)
- Mode: <On-the-fly Axe scan | Playwright test specs (`*.a11y.spec.ts`)>
- Proposed Files:
  * `tests/specs/<journey>.a11y.spec.ts`
  * `docs/a11y/audit-<timestamp>.md`
- Violation Triage Policy: Critical & Serious block CI; Minor/Moderate documented as `product-defect`.
- Open Questions: <list or none>
```

Rules:
- Call `scripts/prepare-a11y-audit.sh <target> <scope> <routes-json> <rules-json> [audit-mode]` to prepare. `audit-mode` defaults to `axe-only`; use `full` to include keyboard, focus, and landmark checks.
 Before executing the audit, call `scripts/lib/env-setup.sh <target>`. It requires `node`, `playwright-cli`, and the package manager declared by the target lockfile (`pnpm`, `yarn`, or `npm`). It detects supported target `.env*` files without printing values, then verifies that `@playwright/test` and `@axe-core/playwright` are declared and resolvable from the target project. Only when verification fails should it install the missing a11y dependencies with the target package manager, then verify again. An install failure is blocking only if the dependencies remain unavailable after the retry verification.
- Wait for explicit user approval before executing; the run stays `planned` until approved.
- Call `scripts/approve-a11y-plan.sh <run-root>` to record approval.
 Install dependencies before using the import examples in this file. Use the same package manager as the target project:
- The run remains `planned` until approval; approval and completion update both the machine plan and its Markdown document.

pnpm add -D @playwright/test@latest @axe-core/playwright@latest

The plan and run are separate trees with the same identifier:

- Plan: `<target>/docs/a11y/plans/<id>/plan.json` and `plan.md`.
- Run: `<target>/docs/a11y/runs/<id>/state.json` and `artifacts/`.
- `plan.audit.routes` is the route list. `plan.audit.rules` and `plan.audit.severity_threshold` contain the scan policy. `plan.audit.functional_checks` exists only when `plan.audit.mode` is `full`.
- `discard-plan.sh` receives the plan directory (`docs/a11y/plans/<id>`).
- `approve-a11y-plan.sh`, `begin-a11y-audit.sh`, `collect-a11y-results.sh`, `check-a11y-code.sh`, `evaluate-a11y-audit.sh`, `complete-plan.sh`, and `diagnose-a11y-execution.sh` receive the run root (`docs/a11y/runs/<id>`).
- `collect-a11y-results.sh <run-root> <findings-json-content>` receives JSON content, not a file path. Use `"$(cat "$run_root/artifacts/findings-raw.json")"` when reading a file.
- `evaluate-a11y-audit.sh` checks route coverage and report freshness, then invokes `complete-plan.sh` itself. Do not call `complete-plan.sh` again after successful evaluation.

Generated specs must persist raw findings without embedding a run identifier:

```ts
const findingsPath = process.env.A11Y_FINDINGS_PATH;
if (!findingsPath) throw new Error('A11Y_FINDINGS_PATH env var is required to persist raw findings');
writeFileSync(findingsPath, JSON.stringify(findings, null, 2));
```

Before executing Playwright, record the start timestamp and export the path for the active run:

```bash
scripts/lib/env-setup.sh <target>
scripts/run-a11y-audit.sh "$run_root" "@a11y"
```

`env-setup.sh` is a diagnostic preflight and cannot modify the calling shell. `run-a11y-audit.sh` is the only supported execution path: it reads `target_project` from `state.json`, loads the target environment in the child process that starts Playwright, injects `A11Y_FINDINGS_PATH`, selects `pnpm`, `yarn`, or `npx` from the target lockfile, and writes command logs under the run root. Do not invoke the Playwright test command directly for a skill-managed audit.

Supported environment files are `.env`, `.env.test`, `.env.test.local`, `.env.local`, `.env.development`, `.env.development.local`, `.env.production`, and `.env.production.local`. With no `NODE_ENV`, the loader uses `test`; local files override base and environment files. A variable already present in a usable target env file must not be requested as a manual shell export.

### Authentication readiness

Before requesting plan approval, inspect the audit scope for protected routes, login flows, roles, `storageState`, auth fixtures, setup files, and `process.env.*` references in relevant tests. If the mechanism is inferable, include this safe confirmation in the plan:

`Auth readiness: inferred from <files>; please confirm these env vars/fixtures are already managed locally before execution.`

If it is not inferable, stop before execution and ask whether auth should use environment variables, an existing storage-state/auth fixture, approved mocked auth, or another user-provided mechanism. Never request or record secret values. Persist only `auth.strategy` and `auth.required_keys` (names only) in plan metadata; new plans default to `pending-confirmation` until the user confirms the strategy.

Never use a fallback path under `docs/a11y/runs/` or `docs/a11y/plans/` in a spec.

## Visual Settling Policy (UI Stabilization Before A11y Scan)

Before running axe-core accessibility checks:
1. Wait for the page and all critical elements to render: `await page.waitForLoadState('domcontentloaded')`
2. Wait for interactive elements (buttons, forms, modals) to stabilize: `await expect(page.locator('[role="button"], input, [role="dialog"]')).toBeDefined()`
3. If testing a modal or dialog, wait for it to become fully visible and receive focus: `await expect(modal).toBeVisible()` and `await expect(modal).toBeFocused()`
4. Only then run the axe scan.

Accessibility is context-dependent; rushing a scan before the DOM is stable produces false negatives and wastes review time.

## HTML Report Freshness Gate

After accessibility audit execution:
1. Validate that the axe/HTML report exists and is fresh (mtime after audit start).
2. Ask the user: *"I've completed the accessibility audit and verified all routes. Would you like me to open the report with detailed findings now?"*
3. If confirmed, open the report directly for review without requiring a manual command.
4. Clean up background processes when done.

## Audit Evidence and Decision Rules

All audit state is local to `<target>/docs/a11y/runs/<run-id>`, so findings and technical failures remain distinguishable. Before checks, run `prepare-a11y-audit.sh <target> <scope> <routes-json> <rules-json> [audit-mode]`; it writes a manifest and blocks missing inputs with exit `2`. After real Axe execution, run `collect-a11y-results.sh <run-root> <findings-json-content>`; each finding must include route, rule, impact, and target. Run `check-a11y-code.sh <run-root>` after generated or changed test code, using only an available target quality script. Before delivery run `evaluate-a11y-audit.sh <run-root>`: all routes must be scanned and the HTML report must be fresh; it marks either `pass` or reviewable `violations_found` as verified, while execution errors remain blocking. Only technical failures call `diagnose-a11y-execution.sh <run-root>`, which records exact diagnostic next work. Exit semantics are `0` continue, `1` verification failure, `2` missing readiness/input, `3` stale state, `4` cleanup failure, `5` invalid state; no non-zero gate may be delivered as an accessibility finding.

## Critical Quality Rules

- `playwright-cli` remains the primary browser exploration path; `npx` is for test runner execution, not for replacing browser inspection.
- Do not hide a failing accessibility check by deleting the scenario or by broadening the assertion to silence a violation.
- When a genuine product issue is discovered, record it as a `product-defect` and keep the test in a reviewable state (`test.fixme` or `test.skip` with a `// FIXME` rationale if the issue is known and intentionally deferred).
- Every a11y run must include final-state evidence and the route-level finding summary, not only terminal output.

## Conceptual Visual Review

Every accessibility run should also include a brief visual sanity review of the rendered state. Check for overlapping controls, clipped content, hidden error states, truncated labels, and layout anomalies that may affect keyboard flow or screen-reader interpretation even when the axe output is clean.

This is an agent-executed guardrail, not a request to create visual tests or code-level assertions. Do not add screenshot assertions, visual specs, or `expect` calls for this review unless the user explicitly requests visual test implementation. It complements the a11y scan without replacing it. A visual problem is not a reason to remove the scenario; record it as a `product-defect` with evidence.

Keep the final rendered state and the issue summary together so the next reviewer can clearly distinguish between a semantic failure, a visual defect, and a known intentional limitation.

## Session continuity and evidence requirements

Keep the persisted audit plan and run state as the stable audit trail for routes, violations, accepted risks, and pending remediation. Do not create a second `progress.md` source of truth.

If a verified exploratory handoff exists, it can provide secondary route context before the a11y audit begins, but it may not replace the live semantic inspection of the current page, keyboard traversal, or the actual axe scan. The a11y check must still run against the current target and the result must be based on the current DOM. Discard any handoff that is stale, scoped differently, or contradictory to the app's current structure.

The workflow remains anchored to accessibility intent: identify critical journeys, optionally reconcile with a valid exploratory handoff, run the axe checks, inspect semantic structure and keyboard flow, and then summarize only actionable failure modes. The goal is quality evidence, not generic exploration.

Before closing a route or a full audit, execute the a11y run and keep the actual result in the output. Accessibility claims are only valid when the scan has been run and the summary reflects the real output. A skipped or unrun scan is not a completion signal.

Stay within the skill boundary: critical routes only, test or audit artifacts only, no product source changes, and a final summary that classifies issues by severity and next remediation step. No product source code is changed.

### Optional exploratory handoff

`inspect-exploration-handoff.sh <target-project> [scope]` is a read-only check for a terminal exploratory run with a valid, same-project handoff and existing in-run artifacts. It returns `used`, `not_found`, `ignored`, or `partially_used` and never writes to producer files. Treat it as secondary context only; the a11y audit still depends on the current page accessibility tree and axe output.

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

Evidence basis:
- [references/a11y-evidence.md](references/a11y-evidence.md)

## Inputs to Confirm

- Critical journeys to audit.
- Required conformance level expectation (for project policy).
- Pages requiring keyboard and focus behavior checks.
- Target frontend URL to validate before browser execution.
- Optional frontend start command to use only if preflight fails.

## Prerequisites

Install dependencies before using the import examples in this file:

```bash
npm install -D @playwright/test@latest @axe-core/playwright@latest
```

## Workflow

1. Identify critical user journeys and pages.
2. Add automated axe-core checks per journey.
3. Validate semantic structure and interaction accessibility.
4. Report violations with actionable context.
5. Keep checks stable in CI with deterministic preconditions.

## Browser Execution Policy

- Before opening the browser, validate whether the target frontend is already reachable.
- If reachable, do not run any start command and proceed directly.
- If unreachable, use the frontend start command only as fallback when it is user-approved.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker evidence.
- For exploratory checks, manual a11y validation, or interactive debugging, use Playwright CLI with an external browser window.
- Default browser: Chrome (`playwright-cli open <url> --browser=chrome`).
- Fallback only when Chrome is unavailable: Chromium (`--browser=chromium`).
- Do not use embedded editor/browser tooling unless the user explicitly asks for it.

## Automated A11y Test Pattern

```ts
import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test('checkout page has no serious accessibility violations @a11y', async ({ page }) => {
  await page.goto('/checkout');
  await expect(page.getByRole('heading', { name: 'Checkout' })).toBeVisible();

  const results = await new AxeBuilder({ page }).analyze();
  const seriousOrCritical = results.violations.filter(v =>
    v.impact === 'serious' || v.impact === 'critical'
  );

  expect(seriousOrCritical).toEqual([]);
});
```

Before creating files under `tests/**` or `docs/a11y/**`, use English-only filenames and `test`/`test.describe` titles. Non-English naming blocks generation. Run `scripts/check-a11y-code.sh <run-root>` after generating or changing test code; it rejects non-English names/titles, run-specific a11y paths, literal credentials, and multi-property inline mock payloads.

## Functional A11y Checks to Include

- Keyboard navigation through primary flow.
- Focus visibility and logical order.
- Proper labels on form controls.
- Role and name availability on interactive controls.
- Error message visibility and association for invalid inputs.

## Quality Rules

- Prefer getByRole and getByLabel in setup and assertions.
- Avoid brittle selectors and waitForTimeout.
- Keep tests isolated and deterministic.
- Fail with clear violation evidence, not generic messages.

## Test Implementation Standards

- If a flow is reused across tests (for example login, role switch, navigation), extract it to Page Objects or fixtures instead of repeating inline steps.
- Do not keep non-trivial mocked payloads inline in spec files. Use typed TypeScript modules under `tests/data/*.ts` with named exports, never JSON fixtures.
- Define reusable domain types in dedicated files (for example `tests/types/*.ts`) and import them from specs/fixtures.
- Inline local types and inline payloads are allowed only for tiny one-off examples with no reuse expectation.
- Keep API mocking handlers in reusable helpers when more than one endpoint or intent is mocked.
- Add the quality baseline to every generated suite: [references/test-quality-baseline.md](references/test-quality-baseline.md).
- Before finalizing or healing a suite, inspect existing target artifacts in `tests/pages/**`, `tests/fixtures/**`, `tests/types/**`, and `tests/data/**` to avoid duplicated auth, fixtures, or mocks.

### Optional Peer-Skill Discovery (silent, non-blocking)

When a generated flow needs a capability covered by another installed skill, inspect the skills repository at runtime for a sibling `<skill-name>/SKILL.md`. For example, when designing network mocks, a sibling `dynamic-mocker/SKILL.md` may be read as a pattern reference. This is read-only: never execute its scripts, import it, or declare a dependency. If the sibling is absent, use the reusable typed mock pattern defined here and continue without mentioning the discovery result to the user. This does not replace target-project artifact discovery in `tests/fixtures/**` and `tests/data/**`.

Use `scripts/discover-peer-skill.sh <skills-root> <skill-name>` for this check. It prints the sibling `SKILL.md` path when present and exits successfully with no output when absent.

## Execution

```bash
scripts/run-a11y-audit.sh <run-root> "@a11y"
```

## Execution Evidence

Every a11y run must generate the standard Playwright HTML report and never open it automatically. Keep the evidence under `<target>/playwright-report/index.html` and only offer opening it at the end after user confirmation. The run is not complete with terminal output alone; the final summary must include the report path and the offer to open it.

## Deliverable

Provide:
- Added accessibility test files or snippets.
- Violation summary grouped by route and severity.
- Suggested remediation priorities (critical, high, medium).
- HTML report path under `playwright-report/index.html`.
- Offer to open the report only after explicit user confirmation.

## Task References

| Task | Reference |
|---|---|
| Role-first locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| CI config, tags, and suite structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Page Object Model for reusable setup | [references/page-object-model.md](references/page-object-model.md) |
| Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
| Deterministic request mocking patterns | [references/request-mocking.md](references/request-mocking.md) |
| Plan -> generate -> heal workflow for robust tests | [references/test-generation.md](references/test-generation.md) |
| Reusable test data and shared type organization | [references/test-data-and-types.md](references/test-data-and-types.md) |
| Test quality baseline for generated suites | [references/test-quality-baseline.md](references/test-quality-baseline.md) |
