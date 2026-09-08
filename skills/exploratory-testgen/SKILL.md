---
name: exploratory-testgen
description: Use this skill whenever the user asks for exploratory functional testing, browser-based discovery, UI flow validation, fast health checks before automation, or a test plan proposal for a frontend. This skill performs non-invasive discovery, proposes a plan for approval, executes approved exploratory flows with Playwright (Chrome preferred, Chromium fallback), captures flow evidence screenshots, and writes a final report in docs/testing. Trigger it for rapid product health checks before formal automation.
allowed-tools: Bash(playwright-cli:*)
---

# ExploratoryTestGen

Purpose: run project-agnostic exploratory functional testing with evidence, without changing source code or infrastructure.

## Plan Gate (mandatory)

Before preparing a new run, call `scripts/resolve-plan-continuity.sh <target-project> <scope> [output-root]`. Exit `3` reports an open plan and requires an explicit resume, discard, or supersede decision. Plans live under `<output-root>/plans/<YYYYMMDD-HHMMSS>-<scope>/` as `plan.json` and `plan.md`; each run links its plan through `plan_ref`.

Before executing exploratory flows, the skill must present the plan and wait for explicit approval:

```md
## Exploratory Test Plan
- Scope: <modules and routes to explore>
- Target URL & Environment: <URL + validated ports>
- Ordered Critical Flows:
  1. <Flow 1: Main happy path>
  2. <Flow 2: Error handling and access barriers>
  3. <Flow 3: Navigation and responsive behavior>
- Positive & Negative Scenarios per Flow: <detail of variants>
- Pass/Fail Criteria: <observable acceptance criteria>
- Evidence Artifacts: `docs/testing/exploratory-<flow>-<timestamp>.md` + `docs/testing/screenshots/<flow-id>/*.png`
- Hand-off Contract: `docs/testing/runs/<run-id>/handoff.json`
- Open Questions / Risk Factors: <fragile selectors, async issues>
```

Rules:
- Call `scripts/prepare-exploration.sh <target-project> <url> <plan-id> <scope>` to prepare the plan.
- Wait for explicit user approval before proceeding; the run stays `planned` until approved.
- Call `scripts/approve-exploration-plan.sh <run-root>` to record approval.
- If the user rejects the plan, return to inspection; do not retry without addressing stated gaps.
- `prepare-exploration.sh` leaves the run `planned`; only approval may transition it to execution.

## Visual Settling Policy (UI Stabilization Before Capture)

Before capturing exploratory evidence screenshots:
1. Wait for page navigation transitions to complete: `await page.waitForLoadState('domcontentloaded')`
2. Wait for loading spinners or progress bars to disappear: `await expect(page.locator('.spinner')).not.toBeVisible()`
3. Wait for key content to stabilize: `await expect(page.locator('[role="main"]')).toBeVisible()`
4. Only then take the screenshot for evidence.

This ensures that captured exploratory evidence is visually clear and represents the final, stable state of the flow.

## HTML Report Freshness Gate

When providing exploratory evidence in `docs/testing/exploratory-*.md`:
1. Embed screenshots as relative Markdown image links within the report.
2. Verify all evidence artifacts exist under `docs/testing/runs/<run-id>/`.
3. After final report generation, ask the user: *"I've prepared the exploratory evidence with screenshots and a handoff contract. Would you like me to open the report now?"*
4. If confirmed, open the report directly for immediate review.

## Critical Quality Rules

- `playwright-cli` is the default browser automation path; `npx` is reserved for package-local runner commands, not a substitute for browser exploration.
- `WON'T: Delete, rename, or empty a test to make the suite pass.` A red result must be diagnosed, documented, and repaired with evidence.
- Treat runtime defects as `product-defect` or `environment-defect` findings, not as reasons to hide or remove a failing scenario.
- Every delivered run needs a final-state capture, a summary of findings, and a record of whether the issue is a test defect, product defect, or environment defect.
- Never patch an ambiguous locator with `.first()` or similar softening; scope the locator or use a landmark-aware selector instead.

## Conceptual Visual Review

Every exploratory pass must include a quick visual sanity review before it is considered complete. Check for obvious duplication, clipping, layout drift, overlapped controls, missing states, and user-facing confusion that a text-only pass would miss.

This is an agent-executed guardrail, not a request to create visual tests or code-level assertions. Do not add screenshot assertions, visual specs, or `expect` calls for this review unless the user explicitly requests visual test implementation. It complements functional discovery by checking that the final page state makes sense to a real user. A visual issue is not a reason to remove the scenario; record it as a `product-defect` with evidence.

Keep the final-state screenshot or captured state as the evidence boundary for the review, and document whether the rendered output matches the intended UX contract.

## Exploration Record and Evidence Gates

Treat the run record as the continuity layer for an approved exploration: commands run from the target project and write only to `<output>/runs/<run-id>/` plus `<output>/latest.json`. Resolve the skill root before invoking commands.

1. Run `scripts/prepare-exploration.sh <target-project> <url> <plan-id> <scope> [output-root]`. It creates a `planned` record and checks readiness without starting execution; after approval, transition the run to `running`. Exit `2` blocks for missing inputs/tools/readiness and exit `3` blocks for stale scope state.
2. After every meaningful browser action, run `scripts/record-exploration-step.sh <run-root> <flow-id> <action> <verified|blocked|deferred> [artifact-relative-to-run]`. It appends the ordered ledger; invalid IDs, status, or artifacts exit `5` and block continuation.
3. Before delivery, write `<run-root>/report.md` and run `scripts/validate-exploration-evidence.sh <run-root>`. Exit `0` transitions to `verified` and atomically emits `<run-root>/handoff.json`; exit `1` records failed flow evidence and exit `2` records a report blocker.
4. For interrupted or failed work, run `scripts/resume-exploration.sh <run-root>`. It preserves observations and moves `blocked` or `failed` back to `running` with the exact next action. Do not restart or delete prior evidence.
5. After verified evidence and handoff, transition the state to `complete` with `scripts/lib/run-state.sh`'s `update_state <run-root> complete "Handoff recorded and available as secondary evidence"`; cleanup is required and is completed by evidence validation.

Exit codes are consistent: `0` continue, `1` verification failed, `2` missing readiness/input, `3` stale run, `4` cleanup failure, `5` invalid usage or state. Any non-zero mandatory gate stops delivery.

## Session continuity and completion gate

Keep the persisted plan and run state as the continuity ledger in the chosen report directory:
- Done: flows checked and approved.
- In progress: flows currently being validated or re-tested.
- Pending: flows not yet executed or waiting for approval.
- Blockers: environment or access issues that stopped execution. Do not create a second informal `progress.md` source of truth.

This lets a later session continue from evidence instead of rediscovering the same app surface from zero.

Verified exploratory runs publish a secondary handoff contract in `docs/testing/runs/<run-id>/handoff.json` as part of evidence validation. This file is read-only for consumers and limited to a factual summary of validated observations. It is not a source of truth and must never replace the current project code, live runtime behavior, or the consumer skill's own verification. Consumers must check the current target before trusting any reused flow or artifact.

Before claiming the exploratory pass is complete, execute the relevant browser or test command and document the actual result in the report. For CLI-first runs, record the command used and the observable outcome. For test-code mode, keep the real pass/fail output as evidence. A flow without captured evidence is not complete.

The skill should stay within its explicit scope: confirm target URL and scope, require approval before execution, execute only approved flows, document evidence in the same output root, and never modify product source code. No product source code is changed.

## Handoff contract

When a run reaches `verified`, `validate-exploration-evidence.sh` emits `handoff.json` with this minimal schema:

```json
{
  "schema_version": 1,
  "producer": "exploratory-testgen",
  "run_id": "20260905T000000Z-checkout",
  "captured_at": "2026-09-05T00:00:00.000Z",
  "target_project": "/absolute/path/to/project",
  "exploration_scope": "checkout",
  "source_status": "verified",
  "flows": [
    {
      "id": "checkout-submit",
      "result": "verified",
      "actions": ["navigate", "submit"],
      "artifacts": ["artifacts/checkout-success.png"],
      "observations": ["visible user-facing state recorded in report"]
    }
  ]
}
```

The handoff excludes credentials, tokens, full payloads, and invented selectors. Artifact paths are resolved relative to the run root only; consumers must treat them as secondary evidence and validate them again against the current target before reuse.

Execution reference (bundled in this skill): [references/exploration.md](references/exploration.md) and [references/handoff-contract.md](references/handoff-contract.md)

## Code Modification Guardrail

- Never modify application code under test (frontend or backend source code).
- In on-the-fly mode, do not edit project code files; only generate runtime evidence artifacts.
- In test-code mode, only create or modify Playwright testing code and related testing artifacts.
- Allowed edits in test-code mode are limited to Playwright test files, test fixtures/page objects, Playwright config, and testing evidence docs.
- Do not modify product implementation files (for example: app source, backend source, infrastructure, database scripts, or business logic modules).

Execution reference (bundled in this skill): [references/exploratory-plan.md](references/exploratory-plan.md)

## Activation Checklist

Before execution, confirm:
- Project root to assess.
- Target URL (local, staging, or controlled production).
- Standard frontend port and readiness endpoint for preflight (for example, 3000 and `/`).
- Optional frontend start command to use only if preflight fails.
- Non-sensitive test credentials or profiles.
- User restrictions (what to include or exclude).
- Output path for the report (default: docs/testing).
- Browser policy: launch with Playwright using an external Chrome window first (maximizable), then fallback to external Chromium if Chrome is not available.

## Operating Principles

- Be project-agnostic.
- Base all findings on observable evidence.
- Never perform destructive or code-changing actions.
- Do not use embedded browser tooling from the editor for execution; use Playwright CLI in a separate browser window.
- Do not execute tests until the user approves the proposed plan.
- Always end with a final report in docs/testing.
- Keep execution reproducible in Playwright steps, even if discovery starts from interactive commands.
- Keep all screenshots inside the report output directory. Do not write screenshots outside the chosen output path.
- For user-facing updates, use direct and concrete language focused on functional impact and UX clarity.
- Avoid unnecessary implementation details in user-facing feedback (for example, browser engine details) unless explicitly requested.

## Required Workflow

### Phase 1: Functional Discovery (no tests yet)

Goal: build a minimal functional map to avoid blind testing.

Actions:
- Inspect frontend entry point and navigation structure.
- Identify main modules or screens.
- Detect access rules: roles, permission barriers, authentication states.
- Identify critical dependencies: API calls, client storage, notifications, network behavior.
- Assess locator stability coverage: data-testid, aria attributes, labels, ids.

Output:
- Preliminary functional map with high-impact risk areas.

### Phase 2: Test Plan for Approval

Goal: produce a clear execution plan before opening browser testing loops.

Plan must include:
- Functional scope.
- Ordered flows.
- Positive and negative cases per flow.
- Observable pass/fail criteria.
- Evidence to collect (screenshots, messages, state transitions, HTTP errors).
- Known risks (fragile locators, responsive menus, asynchronous flows).
- Report artifact naming rule using flow + timestamp (for example: exploratory-login-20260729-153010.md).

Rule:
- Stop and request explicit user approval before execution.

### Phase 3: Exploratory Execution

Goal: execute all approved flows and validate real behavior.

Preflight before opening the browser:
- Validate if the target frontend is already reachable at the expected URL/port.
- If reachable, do not run any start command and proceed directly to exploration.
- If unreachable, attempt to start the frontend only when a user-approved start command is available.
- Re-check readiness after startup attempt; if still unreachable, stop and report blocker with evidence.

Execution guidelines:
- Use Playwright CLI to launch browser contexts in an external window. Browser policy is: external Chrome preferred, external Chromium fallback.
- Prioritize realistic user interactions.
- Validate visible UI state transitions.
- Record functional errors and degradations.
- Retry actions only with evidence of sync or viewport issues.
- Document expected vs observed state mismatches.

Screenshot evidence policy:
- Capture screenshots with flexible density by flow complexity.
- For simple flows, capture at least start and final state.
- For complex flows, add transition and error-state captures when relevant.
- Store screenshots only under output path, using this structure:
	- Report file: <output-path>/exploratory-<flow-or-scope>-<timestamp>.md
	- Screenshots: <output-path>/screenshots/<flow-id>/<step-or-state>.png
- Render screenshots inline in the report body using Markdown images with relative paths, so evidence is visible without navigating to links.
- Optional textual links can be added, but never as the only evidence format.

### Phase 4: Findings and Non-invasive Recommendations

Goal: convert observations into actionable guidance without touching code.

Allowed:
- Suggest stable selectors.
- Suggest accessibility improvements that increase automability.
- Suggest functional observability improvements.

Forbidden:
- Editing files.
- Implementing selectors.
- Creating pull requests.
- Running destructive commands.

### Phase 5: Final Report

Goal: produce a trackable artifact in docs/testing.

Artifact requirements:
- Report file must use flow + timestamp naming.
- Report and screenshots must be in the same output root.
- Every executed flow must have at least one inline screenshot evidence block.

Required report structure:
1. Executive summary.
2. Approved context and scope.
3. Environment and assumptions.
4. Executed flows.
5. Flow-by-flow result (OK, Partial, Blocked).
6. Key evidence.
7. Flow evidence gallery (with relative screenshot links per flow).
8. Prioritized findings (High, Medium, Low).
9. Non-invasive recommendations.
10. Residual risks and next steps.

## Functional Coverage Model

Try to cover:
- Access and session.
- Primary navigation.
- Main create/edit business workflow.
- List/detail workflow.
- Relevant state transitions.
- User feedback and notifications.
- Expected error paths (auth, permissions, validations, conflicts, timeout).
- Basic responsive behavior and minimum functional accessibility.

## Completion Criteria

Execution is complete only when:
- User approved a plan.
- All approved flows were executed.
- Evidence and results are documented.
- Non-invasive recommendations are provided.
- Report was generated in docs/testing (or configured output path).
- Screenshot files exist inside the report output directory and are embedded inline in the report.
- No screenshot link points outside the report output directory.

## Task References

| Task | Reference |
|---|---|
| Inspect element attributes and generate stable locators | [references/element-attributes.md](references/element-attributes.md) |
| Exploration runbook and command sequence | [references/exploration.md](references/exploration.md) |
| Locator stability assessment and anti-patterns | [references/locators.md](references/locators.md) |
| Named browser sessions for isolated exploration | [references/session-management.md](references/session-management.md) |
| Test credentials and storage state management | [references/storage-state.md](references/storage-state.md) |
