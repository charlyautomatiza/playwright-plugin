#!/bin/bash
set -euo pipefail
target=${1:-}; scope=${2:-}
[[ -d "$target" ]] || exit 2
root="$target/docs/a11y/plans"
[[ "$target" != *".."* ]] || exit 5
match=$(find "$root" -mindepth 2 -maxdepth 2 -name plan.json -print 2>/dev/null | while read -r file; do node - "$file" "$scope" <<'NODE'
const fs=require('node:fs');const [file,scope]=process.argv.slice(2);const p=JSON.parse(fs.readFileSync(file));if(p.scope===scope&&['planned','approved','in_progress'].includes(p.status))console.log(file)
NODE
done | tail -n 1)
if [[ -z "$match" ]]; then printf '{"decision":"new"}\n'; exit 0; fi
node - "$match" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const file=process.argv[2],p=JSON.parse(fs.readFileSync(file));console.log(JSON.stringify({decision:'choose',plan_id:p.plan_id,created_at:p.created_at,status:p.status,next_action:'Resume or discard this plan',document:path.resolve(path.dirname(file),p.document)}));
NODE
exit 3
