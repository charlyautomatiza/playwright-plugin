#!/bin/bash
set -euo pipefail
file=${1:?missing plan directory}; status=${2:?missing status}; reason=${3:-No reason supplied}; [[ "$status" == abandoned || "$status" == superseded ]] || exit 5
node - "$file/plan.json" "$status" "$reason" <<'NODE'
const fs=require('node:fs');const [f,status,reason]=process.argv.slice(2),p=JSON.parse(fs.readFileSync(f));if(!['planned','approved','in_progress'].includes(p.status))process.exit(5);p.status=status;p.reason=reason;p.completed_at=new Date().toISOString();fs.writeFileSync(f,JSON.stringify(p,null,2));
NODE
