# Video Recording

> Source: `skills/playwright-cli/references/video-recording.md` (microsoft/playwright-cli)

Capture browser automation sessions as video for debugging, documentation, or verification. Produces WebM (VP8/VP9 codec).

## Basic Recording

```bash
playwright-cli open
playwright-cli video-start demo.webm
playwright-cli video-chapter "Getting Started" --description="Opening the homepage" --duration=2000
playwright-cli goto https://example.com
playwright-cli click e1
playwright-cli video-chapter "Filling Form" --description="Entering test data" --duration=2000
playwright-cli fill e2 "test input"
playwright-cli video-stop
```

## Anotaciones durante la grabación

```bash
# Mostrar acciones del usuario
playwright-cli video-show-actions --duration=600 --position=top-right
playwright-cli video-hide-actions
```

## Hero Scripts (grabaciones avanzadas)

Para grabaciones con pauses, animaciones y overlays, crear un script y ejecutarlo con `run-code`:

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
  await page.waitForTimeout(1000);

  const annotation = await page.screencast.showOverlay(`
    <div style="position: absolute; top: 8px; right: 8px;
      padding: 6px 12px; background: rgba(0,0,0,0.7);
      border-radius: 8px; font-size: 13px; color: white;">
      ✓ Item added successfully
    </div>
  `);

  await page.waitForTimeout(1500);
  await annotation.dispose();
  await page.screencast.stop();
}
```

**Nota:** Los overlays son `pointer-events: none` — no interfieren con las interacciones de la página.

## Overlay API

| Método | Uso |
|--------|-----|
| `page.screencast.showChapter(title, { description?, duration? })` | Capítulo con backdrop borroso |
| `page.screencast.showOverlay(html, { duration? })` | HTML overlay personalizado |
| `disposable.dispose()` | Eliminar overlay sticky |
| `page.screencast.hideOverlays()` / `showOverlays()` | Mostrar/ocultar todos los overlays |

## Tracing vs Video

| Feature | Video | Tracing |
|---------|-------|---------|
| Output | WebM file | Trace file |
| Muestra | Grabación visual | DOM, red, consola, acciones |
| Uso | Demos, documentación | Debugging, análisis |
| Tamaño | Mayor | Menor |
