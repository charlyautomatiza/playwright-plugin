#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"; run="${1:-}"; selection="${2:-}"; need run-root "$run"; need affected-selection "$selection"
target=$(node -e "console.log(require('$run/state.json').target_project)"); report_dir="$target/playwright-report"; mkdir -p "$report_dir"; report_file="$report_dir/index.html"; log="commands/playwright.log"; started_ms=$(node -e 'console.log(Date.now())'); set +e; (cd "$target" && PW_TEST_HTML_REPORT_OPEN=never npx playwright test "$selection") >"$run/$log" 2>&1; code=$?; set -e; state command "$run" playwright "PW_TEST_HTML_REPORT_OPEN=never npx playwright test $selection" "$code" "$log"
[[ -f "$report_file" ]] || { state status "$run" failed 'HTML report missing: no verifiable Playwright evidence'; exit 1; }
report_mtime_ms=$(node -e "console.log(Math.trunc(require('node:fs').statSync('$report_file').mtimeMs))")
[[ "$report_mtime_ms" -gt "$started_ms" ]] || { state status "$run" failed 'HTML report is stale: rerun without a reporter override'; exit 1; }
[[ $code -eq 0 ]] || { state status "$run" failed "Run diagnose-suite-failure.sh $run playwright"; exit 1; }
grep -Eqi '[1-9][0-9]* (passed|tests?)' "$run/$log" || { state status "$run" failed 'Select at least one collected test'; exit 1; }
state set-report "$run" "$report_file"
state status "$run" verified 'HTML evidence captured; offer to open the report after user confirmation' 
printf '%s\n' "HTML report: $report_file" "Run summary: $(grep -Eio '[0-9]+ passed|[0-9]+ failed|[0-9]+ skipped' "$run/$log" | paste -sd ', ' -)" 'Do you want to open the HTML report? Confirm before completing the run.'