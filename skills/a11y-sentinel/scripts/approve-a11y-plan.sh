#!/bin/bash
set -euo pipefail

# approve-a11y-plan.sh
# Approve a prepared accessibility audit plan to proceed with execution
# Usage: approve-a11y-plan.sh <run-root> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

plan_file="$run_root/plan.json"
if [ ! -f "$plan_file" ] && [ -f "$run_root/state.json" ]; then
  plan_ref=$(node -e "const fs=require('node:fs');const s=JSON.parse(fs.readFileSync(process.argv[1]));process.stdout.write(s.plan_ref||'')" "$run_root/state.json")
  [ -n "$plan_ref" ] && plan_file=$(node -e "const path=require('node:path');process.stdout.write(path.resolve(process.argv[1],'..','..',process.argv[2]))" "$run_root" "$plan_ref")
fi
[ -f "$plan_file" ] || { echo "ERROR: No plan.json found for $run_root" >&2; exit 2; }

# Verify current state is 'planned'
current_state=$(jq -r '.status' "$plan_file" 2>/dev/null || echo "missing")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: A11y audit is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

# Update plan state to approved
jq \
  --arg note "$approval_note" \
  --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" \
  --arg run_id "$(node -e "const fs=require('node:fs');process.stdout.write(JSON.parse(fs.readFileSync(process.argv[1])).run_id||'')" "$run_root/state.json" 2>/dev/null || true)" \
  '.approved = true | .approved_at = $approved_at | .approval_note = $note | .status = "approved" | .run_id = (if $run_id == "" then .run_id else $run_id end)' \
  "$plan_file" > "$plan_file.tmp" && mv "$plan_file.tmp" "$plan_file"
node - "$plan_file" "$run_root" "$approval_note" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [file,run,note]=process.argv.slice(2);const plan=JSON.parse(fs.readFileSync(file));const md=path.join(path.dirname(file),plan.document||'plan.md');let text=fs.readFileSync(md,'utf8');text=text.replace(/- Approved at: .*/,`- Approved at: ${plan.approved_at}`).replace(/- Status: .*/, '- Status: approved').replace(/- Run ID: .*/,`- Run ID: ${plan.run_id||path.basename(run)}`);fs.writeFileSync(md,text);
NODE
if [ -f "$run_root/state.json" ]; then
  jq --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" '.status = "approved" | .approved_at = $approved_at | .next_action = "Approved plan ready for audit execution"' "$run_root/state.json" > "$run_root/state.json.tmp" && mv "$run_root/state.json.tmp" "$run_root/state.json"
fi

echo "Accessibility audit plan approved at $run_root"
echo "Approval note: $approval_note"
echo ""
echo "Updated plan:"
jq . "$plan_file"
exit 0
