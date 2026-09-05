#!/bin/bash
set -euo pipefail
run="${1:-}";approval="${2:-}";cases="${3:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";need approval-record "$approval";need selected-cases-json "$cases";[[ -f "$approval" ]]||exit 2;visual approval "$run" "$approval" "$cases"