#!/bin/bash
set -euo pipefail

# approve-mock-plan.sh
# Approve a prepared mocking plan to proceed with execution
# Usage: approve-mock-plan.sh <run-root> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

plan_file="$run_root/plan.json"
[ -f "$plan_file" ] || { echo "ERROR: No plan.json found at $run_root" >&2; exit 2; }

# Verify current state is 'planned'
current_state=$(jq -r '.status' "$plan_file")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: Plan is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

# Update plan state to approved
jq \
  --arg note "$approval_note" \
  --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" \
  '.approved = true | .approved_at = $approved_at | .approval_note = $note | .status = "approved"' \
  "$plan_file" > "$plan_file.tmp" && mv "$plan_file.tmp" "$plan_file"
node - "$plan_file" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const file=process.argv[2],plan=JSON.parse(fs.readFileSync(file));const md=path.join(path.dirname(file),plan.document||'plan.md');let text=fs.readFileSync(md,'utf8');text=text.replace(/- Approved at: .*/,`- Approved at: ${plan.approved_at}`).replace(/- Status: .*/, '- Status: approved');fs.writeFileSync(md,text);
NODE

echo "Mock plan approved at $run_root"
echo "Approval note: $approval_note"
echo ""
echo "Updated plan:"
jq . "$plan_file"
exit 0
