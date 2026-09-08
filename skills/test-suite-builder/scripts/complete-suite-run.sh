#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
run="${1:-}"; confirmation="${2:-}"; need run-root "$run"
if [[ "$confirmation" != "confirmed" ]]; then
  printf '%s\n' 'Do you want to open the HTML report and complete this run? Re-run with: complete-suite-run.sh <run-root> confirmed'
  exit 2
fi
"$root/check-persistence.sh" "$run"
state status "$run" complete 'Suite run completed after report review and persistence checkpoint'
"$root/complete-plan.sh" "$run" "pass" "runs/${run##*/}/report.json"
printf '%s\n' 'Suite run marked complete.'