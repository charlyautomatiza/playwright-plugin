#!/bin/bash
set -euo pipefail

# Install and verify the latest test dependencies for the target project.

target="${1:-}"
[[ -n "$target" && -d "$target" ]] || { echo "ERROR: target project directory is required" >&2; exit 2; }
[[ -f "$target/package.json" ]] || { echo "ERROR: target project has no package.json" >&2; exit 2; }

check_tool() {
  if ! command -v "$1" &> /dev/null; then
    echo "ERROR: Required tool '$1' not found"
    return 1
  fi
  return 0
}

for tool in node npm npx playwright-cli; do
  check_tool "$tool" || exit 2
done

(
  cd "$target"
  npm install --save-dev @playwright/test@latest @axe-core/playwright@latest
)

node - "$target" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const target = process.argv[2];
const packageJson = JSON.parse(fs.readFileSync(path.join(target, 'package.json'), 'utf8'));
const dependencies = { ...packageJson.dependencies, ...packageJson.devDependencies };
for (const dependency of ['@playwright/test', '@axe-core/playwright']) {
  if (!dependencies[dependency]) {
    console.error(`ERROR: ${dependency} is not declared after npm install`);
    process.exit(1);
  }
  try {
    require.resolve(`${dependency}/package.json`, { paths: [target] });
  } catch {
    console.error(`ERROR: ${dependency} is not resolvable from ${target}`);
    process.exit(1);
  }
  console.log(`${dependency}=${dependencies[dependency]}`);
}
NODE
