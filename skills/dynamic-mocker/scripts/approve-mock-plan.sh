#!/bin/bash
set -euo pipefail

# approve-mock-plan.sh
# Approve a prepared mocking plan to proceed with execution
# Usage: approve-mock-plan.sh <run-root-or-plan-dir> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

plan_file="$run_root/plan.json"
if [ ! -f "$plan_file" ] && [ -f "$run_root/state.json" ]; then
  plan_file=$(node - "$run_root" <<'NODE'
const fs=require('node:fs'),path=require('node:path');
const run=process.argv[2],state=JSON.parse(fs.readFileSync(path.join(run,'state.json')));
process.stdout.write(path.resolve(run,'..','..',state.plan_ref));
NODE
  )
fi
[ -f "$plan_file" ] || { echo "ERROR: No plan.json found at $run_root" >&2; exit 2; }

# Verify current state is 'planned'
current_state=$(jq -r '.status' "$plan_file")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: Plan is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

node - "$plan_file" "$approval_note" <<'NODE'
const fs=require('node:fs'),path=require('node:path');
const [file,note]=process.argv.slice(2),plan=JSON.parse(fs.readFileSync(file,'utf8'));
if (plan.status !== 'planned') process.exit(3);
const approvedAt=new Date().toISOString(), autonomous=plan.execution?.mode==='autonomous';
plan.approved=true; plan.approved_at=approvedAt; plan.approval_note=note; plan.status='approved';
plan.execution=plan.execution||{mode:'manual'};
plan.execution.approval={kind:autonomous?'auto':'human',approved_by:autonomous?'agent':'user',approved_at:approvedAt,reason:autonomous?'Explicit autonomous dynamic-mocker execution':note};
fs.writeFileSync(file,JSON.stringify(plan,null,2));
const md=path.join(path.dirname(file),plan.document||'plan.md');
if (fs.existsSync(md)) { let text=fs.readFileSync(md,'utf8'); text=text.replace(/- Approved at: .*/,`- Approved at: ${approvedAt}`).replace(/- Approval: .*/,`- Approval: ${autonomous?'auto-approved by agent':'approved by user'} at ${approvedAt}`).replace(/- Status: .*/, '- Status: approved'); fs.writeFileSync(md,text); }
NODE

run_state=""
if [ -f "$run_root/state.json" ]; then run_state="$run_root/state.json"; fi
execution_mode=$(jq -r '.execution.mode // "manual"' "$plan_file")
plan_origin=$(jq -r '.execution.plan_origin // "new"' "$plan_file")
plan_id=$(jq -r '.plan_id' "$plan_file")
if [ -n "$run_state" ]; then
  node - "$run_state" "$execution_mode" "$plan_origin" <<'NODE'
const fs=require('node:fs');const [file,mode,origin]=process.argv.slice(2);const state=JSON.parse(fs.readFileSync(file));state.status='approved';state.execution_mode=mode;state.plan_mode=mode;state.autonomous=mode==='autonomous';state.plan_origin=origin;state.next_action=`${state.autonomous?'AUTONOMOUS: ':''}Exercise the approved mock route`;state.decision_log=state.decision_log||[];state.decision_log.push({at:new Date().toISOString(),decision:'plan-auto-approved',actor:state.autonomous?'agent':'user',reason:state.autonomous?'Explicit autonomous execution requested':'User approval recorded'});state.updated_at=new Date().toISOString();fs.writeFileSync(file,JSON.stringify(state,null,2));
NODE
fi
echo "Mock plan approved at $(dirname "$plan_file")"
echo "execution_mode=$execution_mode"
echo "plan_mode=$execution_mode"
echo "plan_origin=$plan_origin"
echo "plan_id=$plan_id"
echo "status=approved"
if [ "$execution_mode" = "autonomous" ]; then echo "[AUTONOMOUS] Mock plan auto-approved and execution started."; else echo "Approval note: $approval_note"; fi
echo ""
echo "Updated plan:"
jq . "$plan_file"
exit 0
