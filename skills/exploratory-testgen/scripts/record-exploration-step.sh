#!/bin/bash
set -euo pipefail
run_root="${1:-}"; flow_id="${2:-}"; action="${3:-}"; result="${4:-}"; artifact="${5:-}"
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/run-state.sh"
require_value run-id "$run_root"; require_value flow-id "$flow_id"; require_value action "$action"; require_value result "$result"
node - "$run_root" "$flow_id" "$action" "$result" "$artifact" <<'NODE'
const fs=require('node:fs'),path=require('node:path'); const [root,flow,action,result,artifact]=process.argv.slice(2); const file=path.join(root,'state.json');
const state=JSON.parse(fs.readFileSync(file,'utf8')); if(state.status==='approved') state.status='in_progress'; if(!['running','in_progress'].includes(state.status)) process.exit(5);
if(artifact && (!path.resolve(root,artifact).startsWith(`${path.resolve(root,'artifacts')}${path.sep}`) || !fs.existsSync(path.resolve(root,artifact)))) process.exit(5);
state.scope.flows.push({flow_id:flow,action,result,artifact:artifact||null,recorded_at:new Date().toISOString()}); if(artifact) state.artifacts.push(artifact); state.updated_at=new Date().toISOString(); fs.writeFileSync(file,JSON.stringify(state,null,2));
NODE