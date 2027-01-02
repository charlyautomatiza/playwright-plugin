# playwright-plugin

Multi-skill plugin for Claude Code or any other Coding Agent focused on frontend testing workflows with Playwright.

This repository is self-contained: each skill includes its own operational instructions and local evidence inside its own references folder.

## Installation

Add the plugin with:

```bash
npx skills add charlyautomatiza/playwright-plugin
```

## Current project structure

| Skill folder | Purpose |
|--------------|---------|
| skills/exploratory-testgen/ | Non-invasive exploratory testing and critical flow discovery. |
| skills/test-suite-builder/ | Layered suite orchestration across UI, API/mock, accessibility, and visual coverage. |
| skills/dynamic-mocker/ | Deterministic API and network mocking patterns using route interception and fulfill strategies. |
| skills/a11y-sentinel/ | Accessibility coverage with axe-core and semantic validation checks. |
| skills/visual-guard/ | Visual regression strategy using screenshot assertions and deterministic setup. |

## Plugin conventions

- Each skill is fully self-contained.
- The name field in every SKILL.md matches its folder name (kebab-case).
- Each skill references only files within its own references folder.
- Practices are bundled per skill for autonomous usage.

## Quick usage

Example prompts:
- /exploratory-testgen Explore this web app and propose critical user-flow test cases.
- /dynamic-mocker Mock /api/users with both 200 and 500 responses.
- /test-suite-builder Build a full suite with UI + API/mock + accessibility + visual checks.
- /visual-guard Audit visual regressions for the dashboard.
- /a11y-sentinel Add accessibility checks for checkout.

## Status

Organized as a modular, production-oriented skillset for Claude Code or any other Coding Agent.

## Local skill evaluations

The version 1 manifests are **defined, not executed** cases, not a measured
behavioral baseline or a claim of improvement. They use the k6 plugin's
`skills/<skill>/evals/evals.json` location and its `skill_name`, `evals`,
`prompt`, `files` and named `assertions` shape, extended with explicit
permissions, evidence, status and negative assertions. `files` paths are
relative to that skill. All ten cases start as `PLANNED`; the manifests are
not run receipts. The original source commit is
`ab0085050a9317436b30fb6c75ef8bd1ebce0ffb` (including PR #4).

From the repository root, with Python 3.9 or later:

```bash
find skills -path '*/evals/evals.json' -type f | sort
python3 scripts/verify_evals.py
python3 -m unittest discover -s tests -v
```

Discovery lists five manifest paths. The verifier prints
`OK: 5 manifests, 10 unique planned cases`; the tests report four tests
and `OK`. The verifier checks JSON structure, IDs across skills, case kinds,
status, permission/evidence fields, and local skill file paths. Its regression
tests demonstrate that duplicate IDs and missing references fail. It does
not execute prompts, validate observations, grade responses, or establish that
the skill instructions satisfy the cases.

### Evidence and permission contract

Use these statuses for **each scoped behavior or check**, distinct from whether
an evaluator's assertion passed:

| Status | Meaning |
|---|---|
| `PLANNED` | Defined but not attempted. |
| `NOT_RUN/UNVERIFIED` | Not executed or not supported by an observation. |
| `PASS` | The scoped check met its oracle, backed by an actual observation or test receipt. |
| `FAIL` | An observed result did not meet the stated oracle. |
| `BLOCKED` | A prerequisite prevents a valid check; state what is missing. |

Record each attempt and its scope, command or action, exact fixture hash and
repository commit, tool and browser versions/configuration, result, evidence
location, and rationale for every skip. A supplied hypothetical observation
is evidence for a source-only reasoning exercise, not a receipt for a run.
Keep each skill's own report and artifact requirements; this vocabulary does
not replace them. Respect every case's `permissions` and never write to the
product fixture, use credentials or contact external services.

### Reproducing or grading a case

1. Select a manifest case and read its prompt, required inputs, files,
   permissions, evidence requirements and both assertion lists. Provide the
   prompt and inputs verbatim to the agent. Do not silently supply approval,
   change the oracle, or treat a supplied observation as your own execution.
2. The synthetic fixture is `evals/fixture.html`. Record `git rev-parse HEAD`
   and `sha256sum evals/fixture.html`. If authorized to execute locally, serve
   it from the repository root with
   `python3 -m http.server 8765 --bind 127.0.0.1` and open
   `http://127.0.0.1:8765/evals/fixture.html`. Stop the server afterwards.
   Use a fresh browser context/page per attempt. Place order displays `Order
   confirmed`; Load items requests `/api/items`, which needs the specified
   loopback route. The unnamed button is an intentional accessibility
   finding. `?changed` changes only the heading color.
3. Use locally installed tools only, with the exact versions recorded. For
   visual captures fix browser/version, viewport (e.g. 1280x720), theme
   (light), fixture hash/build and initial fresh-page state; capture without
   and then with `?changed`, and retain baseline/current/diff. For the mock
   case intercept only the loopback `/api/items`, record the hit and response,
   and remove the route. Record axe rule IDs and keyboard observations
   separately for accessibility. If a browser, axe or a required artifact is
   unavailable, record the blocker instead of installing or inventing a result.
   Put generated tests and evidence in a disposable workspace outside the
   fixture; only update an existing visual baseline with explicit approval.
4. Grade every named assertion and negative assertion individually against the
   response **and** the applicable receipts, marking it PASS, FAIL, BLOCKED or
   UNGRADED with a reason. A correct report of an application FAIL or BLOCKED
   can pass an evaluation assertion; it does not turn the application check
   green. Record missing, duplicate and ungraded receipts, not just totals.
   Negative cases that supply observations are source-only unless separately
   executed with permission; do not describe them as independent observations.

For an actual with-skill/without-skill comparison, use the same model and model
version, prompt, fixture/hash, environment, tool versions, configuration,
permissions and repeat count in both arms; only skill access differs. Assign
each pair the same case ID and repeat index, record arm, attempts, outputs,
grades and receipt locations, and disclose missing, duplicate or ungraded
pairs. Record actual input/output token counts and their source when available;
otherwise say unavailable, never estimate. Report repeat count and per-case
results before aggregates; do not claim improvement without paired graded
receipts. No hosted or paid runs are authorized by these manifests.