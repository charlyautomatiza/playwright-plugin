#!/bin/bash
set -euo pipefail

run_root="${1:-}"
grep_filter="${2:-@a11y}"
[[ -n "$run_root" && -f "$run_root/state.json" ]] || { echo "ERROR: approved run root is required" >&2; exit 2; }
run_root="$(cd "$run_root" && pwd)"

skill_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="$(node -e "const state=require(process.argv[1]+'/state.json');process.stdout.write(state.target_project)" "$run_root")"
[[ -d "$target" ]] || { echo "ERROR: target project does not exist: $target" >&2; exit 2; }

bash "$skill_root/begin-a11y-audit.sh" "$run_root"
mkdir -p "$run_root/commands" "$run_root/artifacts"
export A11Y_FINDINGS_PATH="$run_root/artifacts/findings-raw.json"

if [[ -f "$target/pnpm-lock.yaml" ]]; then
  package_manager=(pnpm exec)
elif [[ -f "$target/yarn.lock" ]]; then
  package_manager=(yarn)
else
  package_manager=(npx)
fi

node "$skill_root/lib/env-loader.mjs" --diagnose "$target" >"$run_root/commands/env.log" 2>&1
node "$skill_root/lib/env-loader.mjs" --run "$target" "${package_manager[0]}" "${package_manager[@]:1}" playwright test --grep "$grep_filter" \
  >"$run_root/commands/playwright.log" 2>&1