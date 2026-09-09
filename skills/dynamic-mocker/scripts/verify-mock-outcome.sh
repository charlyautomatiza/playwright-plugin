#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";node - "$run" <<'NODE'
const s=require(process.argv[2]+'/state.json');if(!s.result.route_hits||!s.result.ui_observed)process.exit(1)
NODE
printf '%s\n' "execution_mode=$(node -e "const s=require('$run/state.json');process.stdout.write(s.execution_mode||'manual')")" "status=verified" "route_hit=true" "ui_observed=true"