#!/bin/bash
set -euo pipefail

# approve-exploration-plan.sh
# Approve a prepared exploration plan to proceed with execution
# Usage: approve-exploration-plan.sh <run-root> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

# Ensure plan exists in the run state
state_file="$run_root/state.json"
if [ ! -f "$state_file" ]; then
  echo "ERROR: No state.json found at $run_root" >&2
  exit 2
fi

plan_file="$run_root/plan.json"
if [ ! -f "$plan_file" ]; then
  plan_ref=$(node -e "const fs=require('node:fs');const s=JSON.parse(fs.readFileSync(process.argv[1]));process.stdout.write(s.plan_ref||'')" "$state_file")
  [ -n "$plan_ref" ] && plan_file=$(node -e "const path=require('node:path');process.stdout.write(path.resolve(process.argv[1],'..','..',process.argv[2]))" "$run_root" "$plan_ref")
fi
[ -f "$plan_file" ] || { echo "ERROR: No plan.json found for $run_root" >&2; exit 2; }

# Verify current state is 'planned'
current_state=$(jq -r '.status' "$plan_file" 2>/dev/null || echo "missing")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: Exploration is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

# Update plan state to approved
jq \
  --arg note "$approval_note" \
  --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" \
  --arg run_id "$(node -e "const fs=require('node:fs');process.stdout.write(JSON.parse(fs.readFileSync(process.argv[1])).run_id||'')" "$state_file")" \
  '.approved = true | .approved_at = $approved_at | .approval_note = $note | .status = "approved" | .run_id = $run_id' \
  "$plan_file" > "$plan_file.tmp" && mv "$plan_file.tmp" "$plan_file"

jq --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" '.status = "approved" | .approved_at = $approved_at' "$state_file" > "$state_file.tmp" && mv "$state_file.tmp" "$state_file"
node - "$plan_file" "$run_root" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [file,run]=process.argv.slice(2);const plan=JSON.parse(fs.readFileSync(file));const md=path.join(path.dirname(file),plan.document||'plan.md');let text=fs.readFileSync(md,'utf8');text=text.replace(/- Approved at: .*/,`- Approved at: ${plan.approved_at}`).replace(/- Status: .*/, '- Status: approved').replace(/- Run ID: .*/,`- Run ID: ${plan.run_id||path.basename(run)}`);fs.writeFileSync(md,text);
NODE

echo "Exploration plan approved at $run_root"
echo "Approval note: $approval_note"
echo ""
echo "Updated state:"
jq . "$plan_file"
exit 0
