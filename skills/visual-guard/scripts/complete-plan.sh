#!/bin/bash
set -euo pipefail
run=${1:?missing run root}; result=${2:?missing result}; evidence=${3:?missing evidence}
node - "$run" "$result" "$evidence" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [run,result,evidence]=process.argv.slice(2);const stateFile=path.join(run,'state.json');const state=JSON.parse(fs.readFileSync(stateFile));const file=path.resolve(run,'..','..',state.plan_ref);if(!fs.existsSync(file))process.exit(4);const plan=JSON.parse(fs.readFileSync(file));const completed=new Date().toISOString();plan.status='completed';plan.completed_at=completed;plan.run_id=state.run_id;fs.writeFileSync(file,JSON.stringify(plan,null,2));const md=path.join(path.dirname(file),plan.document||'plan.md');let text=fs.readFileSync(md,'utf8');text=text.replace(/- Status: .*/, '- Status: completed');fs.writeFileSync(md,text+`\n---\n## Completion\n- Status: completed\n- Completed at: ${completed}\n- Run ID: ${state.run_id}\n- Result: ${result}\n- Evidence: ${evidence}\n`);state.status='complete';state.next_action='Plan and evidence completed';state.updated_at=completed;fs.writeFileSync(stateFile,JSON.stringify(state,null,2));
NODE
