# Architecture Refactoring Plan — Playwright Plugin Skillset

> **Audit mode:** Empirical strict. All findings are based exclusively on the textual content and code actually present in the files listed below. No assumptions, no inferences beyond what is explicitly written.

---

## 1. Empirical Inventory of Processed Files

The following files were fully read and analyzed:

### Root

| File | Description |
|---|---|
| `README.md` | Project overview, skill catalog, plugin conventions, quick-usage examples |
| `skills/README.md` | Skill entry-point description, structural rules |

### `skills/playwright-master/`

| File | Thematic blocks |
|---|---|
| `SKILL.md` | Prerequisites, Pillar 1 (exploration), Pillar 2 (test generation), Pillar 3 (CLI execution/debugging), Pillar 4 (best practices), task reference table |
| `references/accessibility.md` | axe-core pattern, keyboard/focus checks, guidance rules |
| `references/assertions-waiting.md` | Web-first assertions, soft assertions, waiting strategies, legitimate polling, timeouts, forbidden anti-patterns |
| `references/element-attributes.md` | `eval` inspection patterns, `generate-locator` usage |
| `references/exploration.md` | 10-step command flow, delivery format (markdown summary template), proposed test cases |
| `references/locators.md` | 5-level locator hierarchy, patterns by type (`getByRole`, `getByLabel`, `getByPlaceholder`, `getByText`, `getByTestId`), filtering, chaining, shadow DOM, iframes, forbidden anti-patterns |
| `references/page-object-model.md` | POM overview, basic structure, component pattern, shared fixtures (`test.extend`), fixture integration |
| `references/performance-testing.md` | PerformanceNavigationTiming pattern, TTFB, domContentLoaded, loadComplete thresholds |
| `references/playwright-tests.md` | `npx playwright test` invocation, `--debug=cli` flow, attach/detach, heal loop |
| `references/request-mocking.md` | CLI route commands, URL patterns, conditional responses, modify real response, network failures, delayed response |
| `references/running-code.md` | `run-code` syntax, geolocation, permissions, media emulation, wait strategies, iframes, downloads, JS execution, complex workflows |
| `references/security-testing.md` | XSS resistance pattern, CSRF, auth session expiry, role boundaries, input validation |
| `references/session-management.md` | Named sessions (`-s` flag), session commands, env variable, persistent profile, CDP attach, best practices |
| `references/storage-state.md` | `state-save/load`, cookies, LocalStorage, SessionStorage, reuse-auth pattern, security notes |
| `references/test-generation.md` | Plan→Generate→Heal lifecycle (phases 1–3), test file template, debug flow, reconcile spec |
| `references/test-suite-structure.md` | Full `playwright.config.ts` template, E2E/API/visual test examples, tags+filtering, recommended directory structure, anti-patterns, project initialization |
| `references/tracing.md` | `tracing-start/stop`, trace output files, trace vs video vs screenshot comparison, best practices |
| `references/video-recording.md` | Basic recording, chapter annotations, hero scripts, `run-code` overlay API, tracing vs video comparison |
| `references/visual-regression.md` | `toHaveScreenshot` canonical pattern, determinism rules, review/healing guidance |

### Specialized Skills

| File | Content summary |
|---|---|
| `skills/a11y-sentinel/SKILL.md` | Inputs, prerequisites, workflow, axe-core test pattern, functional checks list, quality rules, execution, deliverable |
| `skills/a11y-sentinel/references/a11y-evidence.md` | 4 bullet operational quality anchors (locator hierarchy, web-first assertions, test isolation, coverage scope) |
| `skills/dynamic-mocker/SKILL.md` | Inputs, prerequisites, workflow, CLI mocking, test implementation pattern, intent catalog (7 intents), quality rules, deliverable |
| `skills/dynamic-mocker/references/mocking-evidence.md` | 3 verified patterns (CLI, test-level, deterministic intents), 3 operational quality anchors |
| `skills/exploratory-testgen/SKILL.md` | Activation checklist, operating principles, 5-phase workflow (discovery→plan→execution→recommendations→report), functional coverage model, completion criteria |
| `skills/exploratory-testgen/references/exploratory-plan.md` | 5 non-invasive constraints, 5 discovery phases enumerated |
| `skills/frontend-orchestrator/SKILL.md` | Required inputs, 5-step orchestration workflow, architecture rules, recommended layout, locator + assertion rules, 4-layer patterns, CI defaults, tagging model, healing protocol, deliverable |
| `skills/frontend-orchestrator/references/orchestration-evidence.md` | 4 mapped capabilities, 6 best-practice anchors |
| `skills/visual-guard/SKILL.md` | Inputs, prerequisites, workflow, canonical `toHaveScreenshot` pattern, determinism guidelines, review/healing, quality rules, execution, deliverable |
| `skills/visual-guard/references/visual-evidence.md` | 4 operational quality anchors (isolation, tag-based execution, retry/trace, masking) |

**Total files read: 31**

---

## 2. Coverage and Gap Matrix

The table below maps each specialized skill against the 17 reference files in `playwright-master/references/`. A cell marked **✅** means the skill already uses or explicitly references that topic. A cell marked **❌ Missing** means the topic is applicable to that skill's domain but is absent from the skill's current files.

| Reference | a11y-sentinel | dynamic-mocker | exploratory-testgen | frontend-orchestrator | visual-guard |
|---|---|---|---|---|---|
| `accessibility.md` | ✅ (inline, same pattern) | — | — | ✅ (inline snippet) | — |
| `assertions-waiting.md` | ❌ Missing | ❌ Missing | — | ✅ (inline rules) | ❌ Missing |
| `element-attributes.md` | — | — | ❌ Missing | — | — |
| `exploration.md` | — | — | ❌ Missing | — | — |
| `locators.md` | ❌ Missing | ❌ Missing | ❌ Missing | ✅ (inline hierarchy) | — |
| `page-object-model.md` | ❌ Missing | — | — | ❌ Missing | ❌ Missing |
| `performance-testing.md` | — | — | — | ❌ Missing | — |
| `playwright-tests.md` | — | — | — | ✅ (inline heal loop) | — |
| `request-mocking.md` | — | ❌ Missing | — | ✅ (inline snippet) | ❌ Missing |
| `running-code.md` | — | — | — | — | — |
| `security-testing.md` | — | — | — | ❌ Missing | — |
| `session-management.md` | — | ❌ Missing | ❌ Missing | — | — |
| `storage-state.md` | — | — | ❌ Missing | — | — |
| `test-generation.md` | — | — | — | ✅ (inline lifecycle) | — |
| `test-suite-structure.md` | ❌ Missing | ❌ Missing | — | ❌ Missing | ❌ Missing |
| `tracing.md` | ❌ Missing | — | — | ❌ Missing | — |
| `video-recording.md` | — | — | — | ❌ Missing | — |
| `visual-regression.md` | — | — | — | ✅ (inline snippet) | ✅ (inline pattern) |

**Legend:** `—` = not applicable to this skill's domain based on its stated purpose.

---

## 3. Detailed Change Plan by File

Each item below specifies exactly what to add or modify in each file, citing the source in `playwright-master/references/` for traceability.

---

### 3.1 `skills/a11y-sentinel/SKILL.md`

**Gap:** The skill uses `npx playwright test --grep @a11y` (which implies CI integration) but never references the full config template. The quality rules say "Prefer getByRole and getByLabel" and "Avoid brittle selectors and waitForTimeout" without citing the detailed guidance. POM is not mentioned but accessibility test setups benefit from reusable page objects. Debugging failures via tracing is absent.

**Changes:**

Add a **Task References** table at the end of the file (mirror the pattern established in `skills/playwright-master/SKILL.md`, line range "## Task References"):

```markdown
## Task References

| Task | Reference |
|---|---|
| Role-first locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| CI config, tags, and suite structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Page Object Model for reusable setup | [references/page-object-model.md](references/page-object-model.md) |
| Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
```

**Source citations:**
- Locator strategy: `skills/playwright-master/references/locators.md` — "Required Preference Order" section
- Assertions: `skills/playwright-master/references/assertions-waiting.md` — "Web-First Assertions (Preferred)" section
- Suite structure: `skills/playwright-master/references/test-suite-structure.md` — "Tags and Filtering" section (demonstrates `@a11y` tag pattern)
- POM: `skills/playwright-master/references/page-object-model.md` — "Basic Structure" section
- Tracing: `skills/playwright-master/references/tracing.md` — "Basic Usage" section

---

### 3.2 `skills/a11y-sentinel/references/a11y-evidence.md`

**Gap:** Current evidence (4 bullets) restates quality anchors without code examples. The existing `skills/playwright-master/references/locators.md` contains the full locator hierarchy with TypeScript code, and `skills/playwright-master/references/assertions-waiting.md` contains the exact forbidden anti-patterns table. These should be surfaced here to make the evidence file self-supporting.

**Changes:**

Add three sections after the existing operational quality anchors:

1. **Locator preference order** — verbatim 5-level list from `skills/playwright-master/references/locators.md` ("Required Preference Order" section), with a note that this directly improves both test stability and accessibility intent.

2. **Forbidden wait anti-patterns** — the anti-pattern table from `skills/playwright-master/references/assertions-waiting.md` ("Forbidden Anti-Patterns" section), specifically the `waitForTimeout` and `networkidle` rows.

3. **CI tagging example** — the `@a11y` tag and `npx playwright test --grep @a11y` snippet from `skills/playwright-master/references/test-suite-structure.md` ("Tags and Filtering" section).

---

### 3.3 `skills/dynamic-mocker/SKILL.md`

**Gap:** The skill documents CLI mocking and `page.route()` inline, but does not reference `playwright-master/references/request-mocking.md`, which contains additional advanced patterns (conditional responses, response modification, network failure simulation, delayed responses) not present in the skill. The quality rules mention "Prefer semantic assertions" and "avoid waitForTimeout" without citing the locator or assertion references. CI integration for mock tests is absent.

**Changes:**

Add a **Task References** table at the end of the file:

```markdown
## Task References

| Task | Reference |
|---|---|
| Advanced route interception patterns | [references/request-mocking.md](references/request-mocking.md) |
| Role-first locator strategy and anti-patterns | [references/locators.md](references/locators.md) |
| Web-first assertions and waits | [references/assertions-waiting.md](references/assertions-waiting.md) |
| CI config, tags, and suite structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
| Session-scoped mocking with named browsers | [references/session-management.md](references/session-management.md) |
```

**Source citations:**
- Advanced mocking: `skills/playwright-master/references/request-mocking.md` — "Advanced Mocking with run-code" section (conditional responses, modify real response, network failure simulation, delayed response)
- Locators: `skills/playwright-master/references/locators.md` — "Required Preference Order" and "Forbidden Anti-Patterns"
- Assertions: `skills/playwright-master/references/assertions-waiting.md` — "Forbidden Anti-Patterns" table
- Suite structure: `skills/playwright-master/references/test-suite-structure.md` — "API Mocking in Tests" section
- Session management: `skills/playwright-master/references/session-management.md` — named sessions and environment variable sections

---

### 3.4 `skills/dynamic-mocker/references/mocking-evidence.md`

**Gap:** Current evidence lists 3 CLI patterns and 3 anchors. The `skills/playwright-master/references/request-mocking.md` has 4 additional advanced patterns (conditional response, modify real response, network failure simulation, delayed response via `run-code`) not present here.

**Changes:**

Expand the "Verified patterns" section to include:

- **Conditional response** — the `route.request().postDataJSON()` + `route.fulfill()` branch pattern from `skills/playwright-master/references/request-mocking.md` ("Conditional Response Based on Request" section).
- **Modify real response** — `route.fetch()` + `json` merge + `route.fulfill({ response, json })` pattern from the same reference ("Modify Real Response" section).
- **Network failure simulation** — `route.abort('internetdisconnected')` with all abort reason options from `skills/playwright-master/references/request-mocking.md` ("Simulate Network Failures" section).

---

### 3.5 `skills/exploratory-testgen/SKILL.md`

**Gap:** Phase 1 ("Functional Discovery") mentions "Assess locator stability coverage: data-testid, aria attributes, labels, ids" without any reference to how to perform that inspection via CLI. The `skills/playwright-master/references/element-attributes.md` file provides exactly the `eval`-based inspection commands needed. Similarly, Phase 3 ("Exploratory Execution") mentions "realistic user interactions" without referencing the detailed CLI command sequence in `skills/playwright-master/references/exploration.md`. Storage state and sessions are relevant for test credentials management mentioned in the activation checklist.

**Changes:**

Add a **Task References** table at the end of the file:

```markdown
## Task References

| Task | Reference |
|---|---|
| Inspect element attributes and generate stable locators | [references/element-attributes.md](references/element-attributes.md) |
| CLI command sequence for site exploration | [references/exploration.md](references/exploration.md) |
| Locator stability assessment and anti-patterns | [references/locators.md](references/locators.md) |
| Named browser sessions for isolated exploration | [references/session-management.md](references/session-management.md) |
| Test credentials and storage state management | [references/storage-state.md](references/storage-state.md) |
```

**Source citations:**
- Element attributes: `skills/playwright-master/references/element-attributes.md` — "Examples" section (`eval`, `generate-locator`)
- Exploration: `skills/playwright-master/references/exploration.md` — "Command Flow" section (10-step sequence)
- Locators: `skills/playwright-master/references/locators.md` — "Required Preference Order" and `getByTestId` section
- Session management: `skills/playwright-master/references/session-management.md` — "Named Browser Sessions" and "Persistent Profile" sections
- Storage state: `skills/playwright-master/references/storage-state.md` — "Pattern: Reuse Authentication State" section

---

### 3.6 `skills/exploratory-testgen/references/exploratory-plan.md`

**Gap:** Current evidence (5 constraints, 5 phases enumerated) does not include any CLI command examples for the exploration CLI flow, despite Phase 3 depending on `playwright-cli` commands. The `skills/playwright-master/references/exploration.md` contains the full command sequence.

**Changes:**

Add a new section **Exploration CLI Reference** after the existing constraints:

Include the 10-step command flow from `skills/playwright-master/references/exploration.md` ("Command Flow" section) verbatim, as this is the concrete CLI evidence for Phase 3 execution. Scope it as applicable during Phase 3 (Exploratory Execution) only.

---

### 3.7 `skills/frontend-orchestrator/SKILL.md`

**Gap:** The skill defines a recommended layout with `tests/pages/` and `tests/components/` but does not link to `page-object-model.md`, which contains the full POM pattern, component locators, and `test.extend` fixture integration. The CI defaults section lists config properties but does not reference the complete `playwright.config.ts` template in `test-suite-structure.md`. Performance and security layers are completely absent from the four-layer model despite both existing as standalone references in `playwright-master`. The healing protocol uses snapshot, console, and requests diagnostics but omits tracing, which is the most detailed debugging artifact. Video recording is not mentioned for demo or documentation use cases.

**Changes:**

1. In the "Architecture Rules" section, add after the recommended layout block:

   ```markdown
   Reference: [references/page-object-model.md](references/page-object-model.md)
   ```

   Source: `skills/playwright-master/references/page-object-model.md` — "Basic Structure" and "Fixture Integration" sections.

2. In the "CI-Focused Defaults" section, replace the trailing sentence with:

   ```markdown
   Reference: [references/test-suite-structure.md](references/test-suite-structure.md)
   ```

   Source: `skills/playwright-master/references/test-suite-structure.md` — full `playwright.config.ts` template.

3. Expand the "Orchestration Workflow" step 3 to list six layers (not four):

   ```markdown
   3. Compose six layers:
      - Web UI behavior tests.
      - API interaction and mocking tests.
      - Accessibility tests with axe-core.
      - Visual regression tests with toHaveScreenshot.
      - Performance baseline checks (Core Web Vitals metrics).
      - Security boundary checks (XSS resistance, auth session expiry).
   ```

   Source for new layers:
   - Performance: `skills/playwright-master/references/performance-testing.md` — "Example Pattern" section
   - Security: `skills/playwright-master/references/security-testing.md` — "Example Pattern" section

4. Add two new **Layer Patterns** snippets after the existing Visual block:

   **Performance:**

   ```ts
   const timing = await page.evaluate(() => {
     const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;
     return {
       ttfb: nav.responseStart - nav.requestStart,
       domContentLoaded: nav.domContentLoadedEventEnd - nav.startTime,
       loadComplete: nav.loadEventEnd - nav.startTime,
     };
   });
   expect(timing.ttfb).toBeLessThan(600);
   ```

   Source: `skills/playwright-master/references/performance-testing.md` — "Example Pattern".

   **Security:**

   ```ts
   const payload = '<script>alert("xss")</script>';
   await page.goto(`/search?q=${encodeURIComponent(payload)}`);
   const content = await page.content();
   expect(content).not.toContain('<script>alert');
   ```

   Source: `skills/playwright-master/references/security-testing.md` — "Example Pattern".

5. In the "Healing Protocol" step 2, add tracing as a diagnostic step:

   ```markdown
   2. Inspect page state with snapshot.
   3. Start tracing before reproducing the failure for full DOM and network capture.
   ```

   Source: `skills/playwright-master/references/tracing.md` — "Basic Usage" and "What Traces Capture" sections.

6. Add a **Task References** table at the end of the file:

   ```markdown
   ## Task References

   | Task | Reference |
   |---|---|
   | Page Object Model and fixtures | [references/page-object-model.md](references/page-object-model.md) |
   | Suite config, tags, and directory structure | [references/test-suite-structure.md](references/test-suite-structure.md) |
   | Performance baseline checks | [references/performance-testing.md](references/performance-testing.md) |
   | Security boundary checks | [references/security-testing.md](references/security-testing.md) |
   | Trace captures for failure debugging | [references/tracing.md](references/tracing.md) |
   | Video recording for demos and documentation | [references/video-recording.md](references/video-recording.md) |
   ```

---

### 3.8 `skills/frontend-orchestrator/references/orchestration-evidence.md`

**Gap:** Current evidence has 4 mapped capabilities and 6 best-practice anchors. Performance testing and security testing (both fully present in `playwright-master`) are not mentioned, creating a context gap when the orchestrator is asked to cover those layers.

**Changes:**

Add two entries to the "Mapped capabilities" list:

- **Performance baseline enforcement** — PerformanceNavigationTiming pattern (`TTFB`, `domContentLoaded`, `loadComplete`), sourced from `skills/playwright-master/references/performance-testing.md` — "Example Pattern" section.
- **Security boundary checks** — XSS resistance, auth session expiry, role boundary checks, sourced from `skills/playwright-master/references/security-testing.md` — "Focus Areas" section.

Add one entry to the "Best-practice anchors" list:

- **Tracing** — start before failure reproduction, captures DOM snapshots, network, console, sourced from `skills/playwright-master/references/tracing.md` — "What Traces Capture" table.

---

### 3.9 `skills/visual-guard/SKILL.md`

**Gap:** The "Determinism Guidelines" section says "Wait on concrete UI readiness signals, not arbitrary timeouts" and "Use stable fixture data or mocking" without referencing the corresponding master references. The `@visual` tag is used without showing how to configure it or run selectively in CI. POM is not referenced for setup steps. The config property `animations: 'disabled'` appears in the canonical pattern but the full CI config template with retry and trace settings is not linked.

**Changes:**

1. In the "Determinism Guidelines" section, add after the last bullet:

   ```markdown
   Reference: [references/assertions-waiting.md](references/assertions-waiting.md) for concrete waiting strategies.
   Reference: [references/request-mocking.md](references/request-mocking.md) for stable mocked fixture data.
   ```

   Source:
   - Assertions: `skills/playwright-master/references/assertions-waiting.md` — "Waiting Strategies" section
   - Mocking: `skills/playwright-master/references/request-mocking.md` — CLI route and `page.route()` patterns

2. In the "CI-Focused Defaults" section (implicitly present in the retries/trace anchors of visual-evidence.md), add a direct link in SKILL.md to the full config template:

   ```markdown
   Reference: [references/test-suite-structure.md](references/test-suite-structure.md) for the full playwright.config.ts template including animations, retries, and trace settings.
   ```

   Source: `skills/playwright-master/references/test-suite-structure.md` — "Visual Tests" section and full config template.

3. Add a **Task References** table at the end of the file:

   ```markdown
   ## Task References

   | Task | Reference |
   |---|---|
   | Concrete waiting strategies for UI readiness | [references/assertions-waiting.md](references/assertions-waiting.md) |
   | Stable mocked fixture data for determinism | [references/request-mocking.md](references/request-mocking.md) |
   | Suite config, @visual tag, and CI setup | [references/test-suite-structure.md](references/test-suite-structure.md) |
   | Page Object Model for reusable setup steps | [references/page-object-model.md](references/page-object-model.md) |
   ```

   Source citations:
   - Assertions: `skills/playwright-master/references/assertions-waiting.md`
   - Mocking: `skills/playwright-master/references/request-mocking.md`
   - Suite structure: `skills/playwright-master/references/test-suite-structure.md` — "Visual Tests" and "Tags and Filtering" sections
   - POM: `skills/playwright-master/references/page-object-model.md` — "Fixture Integration" section

---

### 3.10 `skills/visual-guard/references/visual-evidence.md`

**Gap:** Current evidence (4 bullets) lists isolation, tag-based execution, retry/trace, and masking without citing the specific config options or code patterns. The assertions-waiting and test-suite-structure references contain the concrete code needed.

**Changes:**

Add two sections after the existing operational quality anchors:

1. **CI configuration anchors** — the visual-test relevant properties from `skills/playwright-master/references/test-suite-structure.md` ("Essential Playwright Configuration" section):
   - `retries: process.env.CI ? 2 : 0`
   - `trace: 'on-first-retry'`
   - `screenshot: 'only-on-failure'`
   - `animations: 'disabled'` (from the "Visual Tests" snippet in the same reference)

2. **Waiting strategy** — `waitFor({ state: 'hidden' })` and `waitFor({ state: 'visible' })` patterns from `skills/playwright-master/references/assertions-waiting.md` ("Wait for Element State" section), as these are the correct way to achieve "concrete UI readiness signals" mentioned in the skill's determinism guidelines.

---

## 4. Refactoring Design Decisions

### What to share vs. adapt

Based exclusively on what is present in the files:

| Category | Strategy | Rationale (from file content) |
|---|---|---|
| Locator hierarchy | **Reference** (link to `locators.md`) | The 5-level priority list is identical across all skills that mention it. No skill-specific adaptation needed. Source: `playwright-master/references/locators.md` — "Required Preference Order". |
| Assertion/wait rules | **Reference** (link to `assertions-waiting.md`) | The forbidden anti-pattern table applies identically. Source: `playwright-master/references/assertions-waiting.md` — "Forbidden Anti-Patterns". |
| axe-core test pattern | **Duplicate/adapt** | `a11y-sentinel/SKILL.md` and `playwright-master/references/accessibility.md` both contain the same pattern. Keeping it inline in the skill avoids context dilution (skill is self-contained). No migration needed. |
| POM structure | **Reference** (link to `page-object-model.md`) | Used across `a11y-sentinel`, `visual-guard`, `frontend-orchestrator`. No duplication; one authoritative source. |
| `playwright.config.ts` template | **Reference** (link to `test-suite-structure.md`) | Full template lives in master; skills should link rather than embed the full config to avoid divergence. |
| Route/mock patterns (advanced) | **Expand evidence** (in `mocking-evidence.md`) | The advanced patterns (conditional, modify, abort) from `request-mocking.md` are strictly applicable to `dynamic-mocker` and missing from its evidence. Should be included to make the evidence file self-supporting. |
| Performance and security checks | **Add layer + Reference** | Completely absent from `frontend-orchestrator`. The patterns in `performance-testing.md` and `security-testing.md` are minimal and self-contained — add as inline snippets with a reference link. |
| Exploration CLI sequence | **Expand evidence** (in `exploratory-plan.md`) | The 10-step command flow from `exploration.md` is directly applicable to ExploratoryTestGen Phase 3 and absent from `exploratory-plan.md`. |

---

## 5. Recommended Final Project Structure

```
playwright-plugin/
├── README.md
├── .gitignore
├── docs/
│   └── plan-refactor/
│       └── plan-refactor.md          ← this file
├── skills/
│   ├── README.md
│   ├── playwright-master/
│   │   ├── SKILL.md                  ← unchanged (already complete)
│   │   └── references/
│   │       ├── accessibility.md      ← unchanged
│   │       ├── assertions-waiting.md ← unchanged
│   │       ├── element-attributes.md ← unchanged
│   │       ├── exploration.md        ← unchanged
│   │       ├── locators.md           ← unchanged
│   │       ├── page-object-model.md  ← unchanged
│   │       ├── performance-testing.md← unchanged
│   │       ├── playwright-tests.md   ← unchanged
│   │       ├── request-mocking.md    ← unchanged
│   │       ├── running-code.md       ← unchanged
│   │       ├── security-testing.md   ← unchanged
│   │       ├── session-management.md ← unchanged
│   │       ├── storage-state.md      ← unchanged
│   │       ├── test-generation.md    ← unchanged
│   │       ├── test-suite-structure.md← unchanged
│   │       ├── tracing.md            ← unchanged
│   │       ├── video-recording.md    ← unchanged
│   │       └── visual-regression.md  ← unchanged
│   ├── a11y-sentinel/
│   │   ├── SKILL.md                  ← ADD Task References table (§3.1)
│   │   └── references/
│   │       └── a11y-evidence.md      ← EXPAND with locators, assertions, CI tag patterns (§3.2)
│   ├── dynamic-mocker/
│   │   ├── SKILL.md                  ← ADD Task References table (§3.3)
│   │   └── references/
│   │       └── mocking-evidence.md   ← EXPAND with advanced mock patterns (§3.4)
│   ├── exploratory-testgen/
│   │   ├── SKILL.md                  ← ADD Task References table (§3.5)
│   │   └── references/
│   │       └── exploratory-plan.md   ← EXPAND with CLI exploration command flow (§3.6)
│   ├── frontend-orchestrator/
│   │   ├── SKILL.md                  ← ADD 2 new layers + POM/config refs + Task References table (§3.7)
│   │   └── references/
│   │       └── orchestration-evidence.md ← EXPAND with performance, security, tracing anchors (§3.8)
│   └── visual-guard/
│       ├── SKILL.md                  ← ADD determinism refs + Task References table (§3.9)
│       └── references/
│           └── visual-evidence.md    ← EXPAND with CI config properties and wait patterns (§3.10)
```

**No new folders or files are needed.** All changes are additions to existing files.

---

## 6. Modular Integrity Rules (Preservation of Domain)

To prevent "context dilution" when applying these changes:

1. **Each skill references only its local `references/` folder for evidence.** Cross-skill links (e.g., linking directly to `playwright-master/references/locators.md` from `a11y-sentinel/SKILL.md`) are **not allowed** per the structural rules in `skills/README.md` ("Each skill references only its local `references/` folder for bundled evidence"). Instead, the applicable patterns should be added to the skill's own evidence file.

2. **Do not embed the full `playwright.config.ts` template inline in any skill.** Link to `references/test-suite-structure.md` within the skill's own references folder after copying the relevant section there, or keep a focused excerpt only.

3. **Do not replicate the entire `page-object-model.md` or `locators.md` content into every skill.** Include only the sections strictly applicable to the skill's domain (e.g., for `a11y-sentinel`, only the `getByRole` and `getByLabel` rows of the locator hierarchy, since those are the ones improving accessibility intent).

4. **The exploration CLI sequence in `exploratory-plan.md` must be scoped to Phase 3 only.** Adding it without phase context would break the skill's principle that "stop and request explicit user approval before execution."

5. **Performance and security layers in `frontend-orchestrator` should use the minimal inline pattern** (as sourced from the respective references), not the full file content, to maintain token budget discipline.
