# Evidence Source for FrontendOrchestrator

This reference is self-contained.

Mapped capabilities:
- Scenario-driven test generation with step-by-step execution before code emission.
- Plan -> generate -> heal lifecycle for robust suite evolution.
- Audit and best-practice enforcement across locators, waits, and config.
- Network and API mocking with `page.route()` and `route.fulfill()`.
- **Performance baseline enforcement** — PerformanceNavigationTiming pattern (`TTFB`, `domContentLoaded`, `loadComplete`) to detect slow or heavy pages.
- **Security boundary checks** — XSS resistance, CSRF token presence, auth session expiry, role authorization boundaries, and input validation via Playwright-driven assertions.

Best-practice anchors:
- Locator hierarchy and anti-patterns.
- Web-first assertions and no hard waits.
- POM structure and fixtures.
- Test isolation and CI-safe config defaults.
- Visual testing with `toHaveScreenshot()`.
- Accessibility testing with axe-core.
- **Tracing** — start before failure reproduction; captures DOM snapshots, network activity, and console logs per action for precise debugging.
