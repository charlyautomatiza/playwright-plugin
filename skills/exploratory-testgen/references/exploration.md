# Exploration Runbook

This runbook operationalizes the five phases defined in the skill.

## Phase 1: Functional Discovery

Checklist:
- Map top-level routes and navigation entry points.
- Identify authentication boundaries and role-dependent screens.
- Identify critical API dependencies and loading states.
- Identify candidate high-risk flows.

Deliverable:
- Preliminary functional map with risk tags (high, medium, low).

## Phase 2: Plan for Approval

For each planned flow include:
- Flow objective.
- Preconditions.
- Positive path.
- Negative path.
- Pass/fail observable criteria.
- Planned screenshot evidence points.

Do not execute without explicit user approval.

## Phase 3: Exploratory Execution

Preflight sequence (before launching browser):
- Validate target availability with HTTP check to the expected URL.
- Validate process/listener on standard port when applicable.
- If target is already available, continue without starting frontend.
- If target is unavailable, run the approved frontend start command, then retry readiness checks.
- If readiness fails after startup attempt, mark flow as Blocked and attach evidence.

Execution principles:
- Launch browser with Playwright CLI in an external window (Chrome first, Chromium fallback).
- Avoid editor-embedded browser execution for this workflow.
- Use realistic user interactions.
- Capture evidence with flexible density based on flow complexity.
- Save all screenshots under report output root.

CLI examples:

```bash
# Readiness check (URL)
curl -fsS http://localhost:3000/ >/dev/null

# Port listener check
lsof -nP -iTCP:3000 -sTCP:LISTEN

# External browser launch (prefer Chrome, fallback Chromium)
playwright-cli open --browser chrome http://localhost:3000 || playwright-cli open --browser chromium http://localhost:3000
```

Per-flow evidence minimum:
- Simple flow: start and final state.
- Complex flow: start, transition(s), and final or error state.

## Phase 4: Findings and Recommendations

Classify findings by severity:
- High: blocks critical task completion.
- Medium: degrades correctness or reliability.
- Low: minor inconsistency or observability gap.

Recommendations must be non-invasive.

## Phase 5: Final Report

Required:
- Flow + timestamp report naming.
- Flow-by-flow status.
- Linked screenshot evidence using relative paths.
- Residual risks and next steps.
