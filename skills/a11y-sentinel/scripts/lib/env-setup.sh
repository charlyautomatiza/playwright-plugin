#!/bin/bash
set -euo pipefail

# Verify the target project can run a11y checks; install missing dependencies only when needed.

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

check_tool node || exit 2
check_tool playwright-cli || exit 2

loader="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env-loader.mjs"
diagnostic_status=0
node "$loader" --diagnose "$target" || diagnostic_status=$?
if [[ "$diagnostic_status" -ne 0 ]]; then
  [[ "$diagnostic_status" -eq 2 ]] || exit "$diagnostic_status"
  echo "WARN: required environment variables are missing; Playwright execution may be blocked" >&2
fi
echo "INFO: env files are diagnosed here only; launch Playwright through run-a11y-audit.sh to inherit them"

if [[ -f "$target/pnpm-lock.yaml" ]]; then
  check_tool pnpm || exit 2
  install_command=(pnpm add -D @playwright/test@latest @axe-core/playwright@latest)
elif [[ -f "$target/yarn.lock" ]]; then
  check_tool yarn || exit 2
  install_command=(yarn add --dev @playwright/test@latest @axe-core/playwright@latest)
else
  check_tool npm || exit 2
  install_command=(npm install --save-dev @playwright/test@latest @axe-core/playwright@latest)
fi

verify_dependencies() {
  node - "$target" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const target = process.argv[2];
const packageJson = JSON.parse(fs.readFileSync(path.join(target, 'package.json'), 'utf8'));
const dependencies = { ...packageJson.dependencies, ...packageJson.devDependencies };
let valid = true;
for (const dependency of ['@playwright/test', '@axe-core/playwright']) {
  if (!dependencies[dependency]) {
    console.error(`ERROR: ${dependency} is not declared in package.json`);
    valid = false;
    continue;
  }
  try {
    require.resolve(dependency, { paths: [target] });
  } catch (error) {
    console.error(`ERROR: ${dependency} is not resolvable from ${target}`);
    console.error(error.message);
    valid = false;
    continue;
  }
  console.log(`${dependency}=${dependencies[dependency]}`);
}
process.exit(valid ? 0 : 1);
NODE
}

if verify_dependencies; then
  exit 0
fi

if ! (
  cd "$target"
  "${install_command[@]}"
); then
  echo "WARN: dependency install failed; re-checking existing project dependencies before blocking" >&2
fi

verify_dependencies || {
  echo "ERROR: required a11y dependencies are unavailable after install attempt" >&2
  exit 1
}
