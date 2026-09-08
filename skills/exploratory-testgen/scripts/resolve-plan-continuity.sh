#!/bin/bash
set -euo pipefail
target=${1:-}; scope=${2:-}; output=${3:-docs/testing}; [[ -d "$target" ]] || exit 2
root="$target/$output/plans"; match=$(find "$root" -mindepth 2 -maxdepth 2 -name plan.json -print 2>/dev/null | while read -r file; do node - "$file" "$scope" <<'NODE'
const fs=require('node:fs');const [f,s]=process.argv.slice(2),p=JSON.parse(fs.readFileSync(f));if(p.scope===s&&['planned','approved','in_progress'].includes(p.status))console.log(f)
NODE
done | tail -n 1)
[[ -z "$match" ]] && { echo '{"decision":"new"}'; exit 0; }
node - "$match" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const f=process.argv[2],p=JSON.parse(fs.readFileSync(f));console.log(JSON.stringify({decision:'choose',plan_id:p.plan_id,created_at:p.created_at,status:p.status,next_action:'Resume the pending exploration flow',document:path.resolve(path.dirname(f),p.document||'plan.md')}));
NODE
exit 3
