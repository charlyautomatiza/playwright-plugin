#!/bin/bash
set -euo pipefail

# prepare-mock-plan.sh
# Prepare and validate a mocking plan before execution
# Usage: prepare-mock-plan.sh <target> <plan-id> <scope> <endpoints-json> <data-strategy> [execution-mode] [source-plan-ref]

target="${1:?Missing target project path}"
plan_id="${2:?Missing plan ID}"
scope="${3:?Missing scope}"
endpoints_json="${4:?Missing endpoints JSON}"
data_strategy="${5:?Missing data strategy}"
execution_mode="${6:-manual}"
source_plan_ref="${7:-}"

if [[ "$execution_mode" == "--execution-mode" ]]; then
  execution_mode="${7:-manual}"
  source_plan_ref="${9:-}"
fi
if [[ "$execution_mode" != "manual" && "$execution_mode" != "autonomous" ]]; then
  echo "ERROR: execution mode must be manual or autonomous" >&2
  exit 5
fi

# Ensure target exists
if [ ! -d "$target" ]; then
  echo "ERROR: Target project not found: $target" >&2
  exit 2
fi

timestamp=$(date -u +%Y%m%d-%H%M%S)
output_root="$target/docs/mocking/plans/$timestamp-$plan_id"
mkdir -p "$output_root"
created_at=$(date -u +%Y-%m-%dT%H:%M:%S.000Z)

node - "$output_root" "$plan_id" "$scope" "$created_at" "$target" "$endpoints_json" "$data_strategy" "$execution_mode" "$source_plan_ref" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [root, planId, scope, createdAt, target, endpoints, dataStrategy, executionMode, sourcePlanRef] = process.argv.slice(2);
const autonomous = executionMode === 'autonomous';
const planOrigin = sourcePlanRef ? 'reused-explicit' : 'new';
const plan = { schema_version: 2, skill: 'dynamic-mocker', plan_id: planId, scope, status: 'planned', created_at: createdAt, approved_at: null, completed_at: null, run_id: null, superseded_by: null, target_project: path.resolve(target), document: 'plan.md', execution: { mode: executionMode, requested_by: autonomous ? 'user' : null, request_source: autonomous ? 'explicit-autonomous-request' : null, requested_at: autonomous ? createdAt : null, plan_origin: planOrigin, source_plan_ref: sourcePlanRef || null, approval: null }, reuse: { inspected: [], reused: [], extended: [], created: [], rejected: [] }, mocking: { endpoints: JSON.parse(endpoints), data_strategy: dataStrategy, persistence_expectation: 'verify after reload', cleanup_contract: { required: true } } };
fs.writeFileSync(`${root}/plan.json`, JSON.stringify(plan, null, 2));
const indexFile = path.join(path.dirname(root), 'index.json');
const index = fs.existsSync(indexFile) ? JSON.parse(fs.readFileSync(indexFile)) : { schema_version: 1, plans: [] };
index.plans = index.plans.filter(entry => entry.plan_id !== planId);
index.plans.push({ plan_id: planId, scope, status: 'planned', execution_mode: executionMode, plan_origin: planOrigin, document: path.relative(path.dirname(root), `${root}/plan.md`) });
fs.writeFileSync(indexFile, JSON.stringify(index, null, 2));
fs.writeFileSync(`${root}/plan.md`, `# Mock Plan - ${scope}\n\n- Plan ID: ${planId}\n- Created at: ${createdAt}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n- Execution mode: ${executionMode}\n- Plan origin: ${planOrigin}\n- Source plan: ${sourcePlanRef || 'none'}\n- Approval: ${autonomous ? 'pending auto-approval' : 'pending human approval'}\n- Human validation: ${autonomous ? 'not requested by autonomous mode' : 'required'}\n\n## Mock Plan\n- Endpoints: ${endpoints}\n- Data strategy: ${dataStrategy}\n- Persistence expectation: verify after reload\n- Cleanup required: true\n\n## Reuse Inventory\n- Inspected: none\n- Reused: none\n- Extended: none\n- Created: none\n- Rejected: none\n`);
NODE

echo "Mock plan prepared: $output_root"
echo "execution_mode=$execution_mode"
echo "plan_mode=$execution_mode"
echo "plan_origin=$( [[ -n "$source_plan_ref" ]] && printf '%s' reused-explicit || printf '%s' new )"
echo "plan_id=$plan_id"
echo "status=planned"
if [[ "$execution_mode" == "autonomous" ]]; then
  echo "[AUTONOMOUS] Mock plan persisted and ready for auto-approval."
else
  echo "Status: planned - awaiting approval"
fi
echo ""
echo "Plan details:"
jq . "$output_root/plan.json"
exit 0
