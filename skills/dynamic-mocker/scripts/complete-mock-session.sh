#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
run="${1:-}"; files_json="${2:-[]}"; confirmation="${3:-}"; need run-root "$run"
autonomous=$(node -e "const s=require('$run/state.json');process.stdout.write(s.autonomous?'true':'false')")
if [[ "$autonomous" != "true" && "$confirmation" != "confirmed" ]]; then
  printf '%s\n' 'Do you want to open the HTML report and complete this run? Re-run with: complete-mock-session.sh <run-root> <files-json> confirmed'
  exit 2
fi
"$root/check-persistence.sh" "$run" "$files_json"
mock_state status "$run" complete 'Mock session completed after report review and persistence checkpoint'
"$root/complete-plan.sh" "$run" "route_hits=$(node -e "const s=require('$run/state.json');process.stdout.write(String(s.result.route_hits))"), ui_observed=$(node -e "const s=require('$run/state.json');process.stdout.write(String(s.result.ui_observed))")" "runs/${run##*/}/artifacts/"
printf '%s\n' "execution_mode=$(node -e "const s=require('$run/state.json');process.stdout.write(s.execution_mode||'manual')")"
printf '%s\n' 'Mock session marked complete.'