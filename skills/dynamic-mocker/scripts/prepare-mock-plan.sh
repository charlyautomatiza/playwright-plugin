#!/bin/bash
set -euo pipefail

# prepare-mock-plan.sh
# Prepare and validate a mocking plan before execution
# Usage: prepare-mock-plan.sh <target> <plan-id> <scope> <endpoints-json> <data-strategy>

target="${1:?Missing target project path}"
plan_id="${2:?Missing plan ID}"
scope="${3:?Missing scope}"
endpoints_json="${4:?Missing endpoints JSON}"
data_strategy="${5:?Missing data strategy}"

# Ensure target exists
if [ ! -d "$target" ]; then
  echo "ERROR: Target project not found: $target" >&2
  exit 2
fi

timestamp=$(date -u +%Y%m%d-%H%M%S)
output_root="$target/docs/mocking/plans/$timestamp-$plan_id"
mkdir -p "$output_root"
created_at=$(date -u +%Y-%m-%dT%H:%M:%S.000Z)

node - "$output_root" "$plan_id" "$scope" "$created_at" "$target" "$endpoints_json" "$data_strategy" <<'NODE'
const fs = require('node:fs');
const [root, planId, scope, createdAt, target, endpoints, dataStrategy] = process.argv.slice(2);
const plan = { schema_version: 1, skill: 'dynamic-mocker', plan_id: planId, scope, status: 'planned', created_at: createdAt, approved_at: null, completed_at: null, run_id: null, superseded_by: null, target_project: target, document: 'plan.md', mocking: { endpoints: JSON.parse(endpoints), data_strategy: dataStrategy, persistence_expectation: 'verify after reload', cleanup_contract: { required: true } } };
fs.writeFileSync(`${root}/plan.json`, JSON.stringify(plan, null, 2));
const indexFile = require('node:path').join(require('node:path').dirname(root), 'index.json');
const index = fs.existsSync(indexFile) ? JSON.parse(fs.readFileSync(indexFile)) : { schema_version: 1, plans: [] };
index.plans = index.plans.filter(entry => entry.plan_id !== planId);
index.plans.push({ plan_id: planId, scope, status: 'planned', document: require('node:path').relative(require('node:path').dirname(root), `${root}/plan.md`) });
fs.writeFileSync(indexFile, JSON.stringify(index, null, 2));
fs.writeFileSync(`${root}/plan.md`, `# Mock Plan - ${scope}\n\n- Plan ID: ${planId}\n- Created at: ${createdAt}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${target}\n\n## Mock Plan\n- Endpoints: ${endpoints}\n- Data strategy: ${dataStrategy}\n- Persistence expectation: verify after reload\n- Cleanup required: true\n`);
NODE

echo "Mock plan prepared: $output_root"
echo "Status: planned - awaiting approval"
echo ""
echo "Plan details:"
jq . "$output_root/plan.json"
exit 0
