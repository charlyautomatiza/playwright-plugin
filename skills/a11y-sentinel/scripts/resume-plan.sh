#!/bin/bash
set -euo pipefail
file=${1:?missing plan directory}; plan="$file/plan.json"; [[ -f "$plan" ]] || exit 2
node - "$plan" <<'NODE'
const fs=require('node:fs');const f=process.argv[2],p=JSON.parse(fs.readFileSync(f));if(!['planned','approved','in_progress'].includes(p.status))process.exit(5);p.status='in_progress';fs.writeFileSync(f,JSON.stringify(p,null,2));console.log(`Resume accessibility audit for ${p.audit.routes.join(', ')}`)
NODE
