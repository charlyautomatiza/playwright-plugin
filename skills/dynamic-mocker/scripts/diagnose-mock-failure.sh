#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";s=$(cat "$run/state.json");case "$s" in *'"route_hits": 0'*) k=unmatched_pattern;;*'"ui_observed": false'*) k=ui_nonreaction;;*) k=invalid_payload_or_execution_error;;esac;mock_state status "$run" failed "Inspect $k evidence, repair the scenario, then retry";echo "$k"