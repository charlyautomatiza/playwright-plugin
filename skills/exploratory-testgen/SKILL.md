---
name: exploratory-testgen
description: Use this skill whenever the user asks for exploratory functional testing, browser-based discovery, UI flow validation, fast health checks before automation, or a test plan proposal for a frontend. This skill performs non-invasive discovery, proposes a plan for approval, executes approved exploratory flows in the embedded browser, and writes a final report in docs/testing. Trigger it for rapid product health checks before formal automation.
allowed-tools: Bash(playwright-cli:*)
---

# ExploratoryTestGen

Purpose: run project-agnostic exploratory functional testing with evidence, without changing source code or infrastructure.

Execution reference (bundled in this skill): [references/exploratory-plan.md](references/exploratory-plan.md)

## Activation Checklist

Before execution, confirm:
- Project root to assess.
- Target URL (local, staging, or controlled production).
- Non-sensitive test credentials or profiles.
- User restrictions (what to include or exclude).
- Output path for the report (default: docs/testing).

## Operating Principles

- Be project-agnostic.
- Base all findings on observable evidence.
- Never perform destructive or code-changing actions.
- Do not execute tests until the user approves the proposed plan.
- Always end with a final report in docs/testing.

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

Rule:
- Stop and request explicit user approval before execution.

### Phase 3: Exploratory Execution

Goal: execute all approved flows and validate real behavior.

Execution guidelines:
- Prioritize realistic user interactions.
- Validate visible UI state transitions.
- Record functional errors and degradations.
- Retry actions only with evidence of sync or viewport issues.
- Document expected vs observed state mismatches.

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

Required report structure:
1. Executive summary.
2. Approved context and scope.
3. Environment and assumptions.
4. Executed flows.
5. Flow-by-flow result (OK, Partial, Blocked).
6. Key evidence.
7. Prioritized findings (High, Medium, Low).
8. Non-invasive recommendations.
9. Residual risks and next steps.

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
- Report was generated in docs/testing.

## Task References

| Task | Reference |
|---|---|
| Inspect element attributes and generate stable locators | [references/element-attributes.md](references/element-attributes.md) |
| CLI command sequence for site exploration | [references/exploration.md](references/exploration.md) |
| Locator stability assessment and anti-patterns | [references/locators.md](references/locators.md) |
| Named browser sessions for isolated exploration | [references/session-management.md](references/session-management.md) |
| Test credentials and storage state management | [references/storage-state.md](references/storage-state.md) |
