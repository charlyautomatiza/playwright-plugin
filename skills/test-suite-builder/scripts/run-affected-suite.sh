#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"; run="${1:-}"; selection="${2:-}"; need run-root "$run"; need affected-selection "$selection"
target=$(node -e "console.log(require('$run/state.json').target_project)"); log=commands/playwright.log; set +e; (cd "$target" && npx playwright test "$selection") >"$run/$log" 2>&1; code=$?; set -e; state command "$run" playwright "npx playwright test $selection" "$code" "$log"
[[ $code -eq 0 ]] || { state status "$run" failed "Run diagnose-suite-failure.sh $run playwright"; exit 1; }; grep -Eqi '[1-9][0-9]* (passed|tests?)' "$run/$log" || { state status "$run" failed 'Select at least one collected test'; exit 1; }; state status "$run" verified 'Record handoff and mark complete'