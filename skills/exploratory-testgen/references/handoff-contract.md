# Exploratory Handoff Contract

This document defines the secondary handoff automatically produced by a verified exploratory run.

## Purpose

The handoff is a read-only summary of validated observations for downstream skills such as suite building, mocking, accessibility, and visual regression. It accelerates discovery but does not replace the current project inspection or the consumer's own verification.

## Security and scope rules

- Only include observable facts already present in the run report and artifacts.
- Exclude credentials, tokens, cookies, full API payloads, and any selector or route that was not independently verified.
- Keep artifact paths relative to the producer run directory.
- Require every flow to expose `id`, `result`, `actions`, `artifacts`, and `observations` arrays with the declared types.
- Require `state.target_project` and `handoff.target_project` to match the resolved consumer target.
- Treat malformed, stale, mismatched, or incomplete handoffs as ignored secondary evidence, never as a blocking consumer error.
- Treat the handoff as a hint only; the target project's current code and live behavior remain the final authority.

## Contract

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

## Eligibility

A handoff is eligible only when:

- the producer run status is `verified` or `complete`;
- the run belongs to the same target project;
- the schema matches version `1`;
- every declared artifact is inside the producer run directory and exists;
- the requested scope matches the flow or the exploration scope.

If any of those checks fail, the consumer must discard the handoff and continue with fresh inspection.
