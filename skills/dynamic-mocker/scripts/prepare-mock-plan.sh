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

# Create output structure
output_root="$target/docs/mocking/runs/$plan_id"
mkdir -p "$output_root"

# Write plan state
cat > "$output_root/plan.json" <<EOF
{
  "plan_id": "$plan_id",
  "scope": "$scope",
  "state": "planned",
  "created_at": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)",
  "endpoints": $endpoints_json,
  "data_strategy": "$data_strategy",
  "approved": false
}
EOF

echo "Mock plan prepared: $output_root"
echo "Status: planned - awaiting approval"
echo ""
echo "Plan details:"
jq . "$output_root/plan.json"
exit 0
