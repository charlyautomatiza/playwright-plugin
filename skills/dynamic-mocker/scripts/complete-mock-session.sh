#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
run="${1:-}"; files_json="${2:-[]}"; confirmation="${3:-}"; need run-root "$run"
if [[ "$confirmation" != "confirmed" ]]; then
  printf '%s\n' 'Do you want to open the HTML report and complete this run? Re-run with: complete-mock-session.sh <run-root> <files-json> confirmed'
  exit 2
fi
"$root/check-persistence.sh" "$run" "$files_json"
mock_state status "$run" complete 'Mock session completed after report review and persistence checkpoint'
printf '%s\n' 'Mock session marked complete.'