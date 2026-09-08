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
node - "$run_root" "$url" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [run,url]=process.argv.slice(2);const stateFile=path.join(run,'state.json');const state=JSON.parse(fs.readFileSync(stateFile));const planFile=path.resolve(run,'..','..',state.plan_ref);const plan=JSON.parse(fs.readFileSync(planFile));plan.exploration.target_url=url;fs.writeFileSync(planFile,JSON.stringify(plan,null,2));const md=path.join(path.dirname(planFile),plan.document||'plan.md');fs.appendFileSync(md,`- Target URL and environment: ${url}\n`);
NODE
if ! curl --fail --silent --show-error --max-time 10 "$url" >"$run_root/commands/readiness.log" 2>&1; then
  update_state "$run_root" blocked "Make the approved target URL reachable, then resume this run"
  exit 2
fi
echo "$run_root"