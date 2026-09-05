#!/bin/bash
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/lib/env-setup.sh"
source "$SCRIPT_DIR/lib/run-state.sh"
target="${1:-}"; url="${2:-}"; plan_id="${3:-}"; scope="${4:-}"; output="${5:-docs/testing}"
require_value target-project "$target"; require_value url "$url"; require_value plan-identifier "$plan_id"; require_value scope "$scope"
check_tool playwright-cli || exit 2
[[ "$url" =~ ^https?:// ]] || { echo "ERROR: URL must be http(s)" >&2; exit 5; }
run_root=$(create_run "$target" "$scope" "$plan_id" "$output")
if ! curl --fail --silent --show-error --max-time 10 "$url" >"$run_root/commands/readiness.log" 2>&1; then
  update_state "$run_root" blocked "Make the approved target URL reachable, then resume this run"
  exit 2
fi
update_state "$run_root" running "Execute approved flow steps and record each result"
echo "$run_root"