# Video Recording

Self-contained reference for video recording.

Capture browser automation sessions as video for debugging, documentation, or verification. Produces WebM (VP8/VP9 codec).

## Basic Recording

```bash
playwright-cli open
playwright-cli video-start demo.webm
playwright-cli video-chapter "Getting Started" --description="Opening the homepage" --duration=2000
playwright-cli goto example.com
playwright-cli click e1
playwright-cli video-chapter "Filling Form" --description="Entering test data" --duration=2000
playwright-cli fill e2 "test input"
playwright-cli video-stop
```

## Annotations During Recording

```bash
# Show user actions
playwright-cli video-show-actions --duration=600 --position=top-right
playwright-cli video-hide-actions
```

## Hero Scripts (advanced recordings)

For recordings with pauses, animations, and overlays, create a script and run it with `run-code`. This is a demo script, not a test. Wait for concrete UI states before making claims about the result. The two fixed pauses below are for recording and annotation pacing only; never reuse them as test synchronization. See [assertions-waiting.md](assertions-waiting.md) for state-based test waits.

```bash
playwright-cli run-code --filename=mi-demo.js
```

```js
// mi-demo.js
async page => {
  await page.screencast.start({ path: 'video.webm', size: { width: 1280, height: 800 } });
  await page.goto('https://demo.playwright.dev/todomvc');

  await page.screencast.showChapter('Adding Todo Items', {
    description: 'We will add several items to the todo list.',
    duration: 2000,
  });

  await page.getByRole('textbox', { name: 'What needs to be done?' })
    .pressSequentially('Walk the dog', { delay: 60 });
  await page.getByRole('textbox', { name: 'What needs to be done?' }).press('Enter');
  await page.getByText('Walk the dog', { exact: true }).waitFor({ state: 'visible' });
  // Recording-only pause so the viewer can see the confirmed state.
  await page.waitForTimeout(1000);

  const annotation = await page.screencast.showOverlay(`
    <div style="position: absolute; top: 8px; right: 8px;
      padding: 6px 12px; background: rgba(0,0,0,0.7);
      border-radius: 8px; font-size: 13px; color: white;">
      ✓ Item added successfully
    </div>
  `);

  // Recording-only pause so the annotation remains on screen.
  await page.waitForTimeout(1500);
  await annotation.dispose();
  await page.screencast.stop();
}
```

Note: overlays use `pointer-events: none`, so they do not interfere with page interactions.

## Overlay API

| Method | Usage |
|--------|-----|
| `page.screencast.showChapter(title, { description?, duration? })` | Chapter card with blurred backdrop |
| `page.screencast.showOverlay(html, { duration? })` | Custom HTML overlay |
| `disposable.dispose()` | Remove sticky overlay |
| `page.screencast.hideOverlays()` / `showOverlays()` | Hide/show all overlays |

## Tracing vs Video

| Feature | Video | Tracing |
|---------|-------|---------|
| Output | WebM file | Trace file |
| Captures | Visual recording | DOM, network, console, actions |
| Best use | Demos, documentation | Debugging, analysis |
| File size | Larger | Smaller |
