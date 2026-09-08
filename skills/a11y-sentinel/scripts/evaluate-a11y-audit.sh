#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";node - "$run" <<'NODE'
const s=require(process.argv[2]+'/state.json'),f=s.result&&s.result.findings;if(!f){process.exit(2)}const scanned=new Set(f.map(x=>x.route));if(s.scope.routes.some(x=>!scanned.has(x))){process.exit(1)}
NODE
classification=$(node -e "const s=require('$run/state.json');console.log(s.result.findings.length?'violations_found':'pass')");a11y status "$run" verified "Audit $classification; record remediation and handoff";"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/complete-plan.sh" "$run" "$classification" "runs/${run##*/}/artifacts/findings.json";echo "$classification"