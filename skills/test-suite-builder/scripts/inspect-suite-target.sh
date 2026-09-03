#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
target="${1:-}"; layers="${2:-}"; scope="${3:-suite}"
need target-project "$target"; need requested-layers "$layers"; [[ -f "$target/package.json" ]] || exit 2
run=$(state init "$target" "$scope" docs/testing/suite-builder) || exit $?
manifest "$run" "$target" || { state status "$run" blocked 'Provide an executable Playwright target'; exit 2; }
echo "$run"