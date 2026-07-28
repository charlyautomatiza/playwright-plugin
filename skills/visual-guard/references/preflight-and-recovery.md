# Preflight and Recovery for Visual Runs

Use this checklist before visual capture and comparison.

## Preflight

1. Validate target URL reachability.
2. If reachable, do not start the frontend.
3. If unreachable, run only a user-approved start command.
4. Re-check readiness after startup.
5. Abort with blocker evidence if still unreachable.

## Deterministic Setup

- Use fixed viewport, recommended `1920x1080`.
- Wait for concrete ready signals.
- Avoid arbitrary waits.
- Freeze volatile data with fixtures or request mocking.

## Comparison Readiness

- Resolve stable scope prefix.
- Resolve latest baseline for that prefix.
- Capture current screenshot into run artifact directory.
- Compare against baseline when available.

## Failure Recovery

When a run fails:

1. Capture screenshot of failure state.
2. Capture exact failing step and error message.
3. Capture last successful state screenshot.
4. Apply one fix only.
5. Re-run full flow.

If the failure comes from screenshot comparison naming or matcher setup, correct the Playwright snapshot name or assertion first, then rerun the native comparison instead of introducing another diff implementation.

## Report Requirements

Always include these sections:

1. Preflight status.
2. Baseline resolution status.
3. Comparison outcome (`OK`, `NOK`, `NO BASELINE`).
4. Embedded screenshots.
5. Blockers and applied recovery steps.
