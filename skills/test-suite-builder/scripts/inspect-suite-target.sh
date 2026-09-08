#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
target="${1:-}"; layers="${2:-}"; scope="${3:-suite}"
need target-project "$target"; need requested-layers "$layers"; [[ -f "$target/package.json" ]] || exit 2
latest="$target/docs/testing/suite-builder/latest.json"
if [[ -f "$latest" ]]; then
  run=$(node -e "const fs=require('node:fs');const p=process.argv[1];const x=JSON.parse(fs.readFileSync(p,'utf8'));console.log(require('node:path').join(process.argv[2], 'docs/testing/suite-builder/runs', x.run_id));" "$latest" "$target")
  if [[ -f "$run/state.json" ]]; then
    if ! node -e "const fs=require('node:fs'),path=require('node:path');const stateFile=process.argv[1],s=JSON.parse(fs.readFileSync(stateFile,'utf8'));const p=s.plan_ref&&path.resolve(path.dirname(stateFile),'..','..',s.plan_ref);if(!p||!fs.existsSync(p))process.exit(1);const plan=JSON.parse(fs.readFileSync(p));process.exit(plan.status === 'approved' ? 0 : 1);" "$run/state.json"; then
      echo "Run exists but is not approved" >&2; exit 2
    fi
    manifest "$run" "$target" || { state status "$run" blocked 'Provide an executable Playwright target'; exit 2; }
    echo "$run"
    exit 0
  fi
fi
run=$(state init "$target" "$scope" docs/testing/suite-builder) || exit $?
state_path="$run/state.json"
if ! node -e "const fs=require('node:fs'),path=require('node:path');const stateFile=process.argv[1],s=JSON.parse(fs.readFileSync(stateFile,'utf8'));const p=s.plan_ref&&path.resolve(path.dirname(stateFile),'..','..',s.plan_ref);if(!p||!fs.existsSync(p))process.exit(1);const plan=JSON.parse(fs.readFileSync(p));process.exit(plan.status === 'approved' ? 0 : 1);" "$state_path"; then
  state status "$run" blocked 'Plan approval required before suite execution'; exit 2
fi
manifest "$run" "$target" || { state status "$run" blocked 'Provide an executable Playwright target'; exit 2; }
echo "$run"