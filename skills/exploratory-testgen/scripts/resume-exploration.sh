#!/bin/bash
set -euo pipefail
run_root="${1:-}"; source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/run-state.sh"; require_value run-id "$run_root"
node - "$run_root" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const root=process.argv[2],file=path.join(root,'state.json'),state=JSON.parse(fs.readFileSync(file,'utf8'));
if(!['blocked','failed'].includes(state.status))process.exit(5);const last=state.scope.flows.at(-1);state.status='running';state.next_action=last?`Resume flow ${last.flow_id} after action: ${last.action}`:'Start the first approved flow';state.updated_at=new Date().toISOString();fs.writeFileSync(file,JSON.stringify(state,null,2));console.log(state.next_action);
NODE