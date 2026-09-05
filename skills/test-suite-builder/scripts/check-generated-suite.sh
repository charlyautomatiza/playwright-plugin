#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"; run="${1:-}"; need run-root "$run"
"$root/audit-generated-suite.sh" "$run" || { state status "$run" failed 'Generated suite audit failed'; exit 1; }
target=$(node -e "console.log(require('$run/state.json').target_project)"); manifest_file="$run/artifacts/capability-manifest.json"; [[ -f "$manifest_file" ]] || exit 5
for kind in lint_script typecheck_script; do script=$(node -e "console.log(require('$manifest_file').$kind||'')"); [[ -z "$script" ]] && continue; log="commands/$kind.log"; set +e; (cd "$target" && npm run "$script") >"$run/$log" 2>&1; code=$?; set -e; state command "$run" "$kind" "npm run $script" "$code" "$log"; [[ $code -eq 0 ]] || { state status "$run" failed "Fix $kind and rerun"; exit 1; }; done