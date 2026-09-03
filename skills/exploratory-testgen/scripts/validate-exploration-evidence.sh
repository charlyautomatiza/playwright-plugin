#!/bin/bash
set -euo pipefail
run_root="${1:-}"; source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/run-state.sh"; require_value run-id "$run_root"
node - "$run_root" <<'NODE'
const fs=require('node:fs'),path=require('node:path'); const root=process.argv[2], file=path.join(root,'state.json'), state=JSON.parse(fs.readFileSync(file,'utf8'));
const flows=state.scope.flows; const invalid=flows.filter(f=>!['verified','blocked','deferred'].includes(f.result)||!f.artifact||!fs.existsSync(path.resolve(root,f.artifact)));
if(!flows.length||invalid.length){state.status='failed';state.next_action='Record terminal flow results with current-run evidence';state.updated_at=new Date().toISOString();fs.writeFileSync(file,JSON.stringify(state,null,2));process.exit(1)}
const report=path.join(root,'report.md'); if(!fs.existsSync(report)){state.status='blocked';state.next_action='Write report.md with links to every recorded artifact';state.updated_at=new Date().toISOString();fs.writeFileSync(file,JSON.stringify(state,null,2));process.exit(2)}
state.status='verified';state.cleanup.status='complete';state.next_action='Record handoff and mark complete';state.updated_at=new Date().toISOString();fs.writeFileSync(file,JSON.stringify(state,null,2));
NODE