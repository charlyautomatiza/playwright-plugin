# Session Management for Exploratory Execution

Use isolated browser contexts per flow group to keep findings reproducible.

## Session Model

- One context per scenario group (auth, business flow, error flow).
- Fresh page per flow when state isolation is needed.
- Reuse context only when cross-step continuity is required.

## Browser Launch Policy

- Preferred: launch an external Chrome window (separate from editor, maximizable).
- Fallback: external Chromium if Chrome is unavailable.
- Do not use embedded browser panels for exploratory execution.

CLI-oriented example:

```bash
playwright-cli open --browser chrome my-app.com || playwright-cli open --browser chromium my-app.com
```

## Isolation Rules

- Close and reopen context before testing permission boundaries.
- Avoid carrying unintended state between unrelated flows.
- Capture screenshots after context switches.

## Evidence Notes

Document in the report:
- Session/profile used.
- Context reset points.
- Any state carry-over that affected outcomes.

## Troubleshooting

If behavior appears flaky:
- Re-run the same flow in a fresh context.
- Validate viewport and auth state.
- Compare screenshots between attempts.
