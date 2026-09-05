#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"; run="${1:-}"; name="${2:-}"; need run-root "$run"; need failed-command "$name"; log="$run/commands/$name.log"; [[ -f "$log" ]] || exit 5
kind=$(grep -Eqi 'locator|strict mode' "$log" && echo locator || grep -Eqi 'expect|assertion' "$log" && echo assertion || grep -Eqi 'fixture|import|compile|typescript' "$log" && echo compile || grep -Eqi 'ECONN|timeout|environment' "$log" && echo environment || echo test)
target=$(node -e "const fs=require('node:fs');const s=JSON.parse(fs.readFileSync(process.argv[1],'utf8'));console.log(s.target_project);" "$run/state.json")
report_path="$target/playwright-report/index.html"
if [[ -f "$report_path" ]]; then
  echo "HTML report: $report_path"
fi
state status "$run" failed "Diagnose $kind failure in $log, repair only its scope, then rerun the recorded command"; echo "$kind"