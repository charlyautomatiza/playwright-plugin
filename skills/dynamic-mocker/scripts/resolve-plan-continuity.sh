#!/bin/bash
set -euo pipefail
target=${1:-}; scope=${2:-}; execution_mode=${3:-manual}; source_ref=${4:-}
[[ -d "$target" ]] || exit 2
[[ "$execution_mode" == "manual" || "$execution_mode" == "autonomous" ]] || exit 5
root="$target/docs/mocking/plans"

emit_plan() {
	node - "$1" "$execution_mode" <<'NODE'
const fs=require('node:fs'),path=require('node:path');
const [f,mode]=process.argv.slice(2);let p;
try { p=JSON.parse(fs.readFileSync(f,'utf8')); } catch { process.exit(5); }
if (p.skill !== 'dynamic-mocker' || path.resolve(p.target_project||'') !== path.resolve(process.env.TARGET_PROJECT||'')) process.exit(2);
const terminal=['completed','abandoned','superseded'].includes(p.status), decision=terminal&&mode==='autonomous'?'derive':p.status==='in_progress'?'resume':mode==='autonomous'?'reuse':'choose';
console.log(JSON.stringify({decision,plan_id:p.plan_id,created_at:p.created_at,status:p.status,execution_mode:p.execution?.mode||'manual',source_plan_ref:path.relative(path.resolve(process.env.TARGET_PROJECT||'.'),'')||null,next_action:terminal?'Create a derived plan from the immutable terminal plan':'Resume the pending endpoint or intent',document:path.resolve(path.dirname(f),p.document||'plan.md')}));
NODE
}

if [[ -n "$source_ref" ]]; then
	candidate=$(node - "$target/docs/mocking" "$source_ref" <<'NODE'
const path=require('node:path');const [base,ref]=process.argv.slice(2);process.stdout.write(path.resolve(base,ref));
NODE
	)
	if [[ -d "$candidate" ]]; then candidate="$candidate/plan.json"; fi
	[[ "$candidate" == "$root"/* && -f "$candidate" ]] || { echo '{"decision":"blocked","reason":"explicit plan reference is invalid"}'; exit 2; }
	TARGET_PROJECT="$target" emit_plan "$candidate"
	[[ "$execution_mode" == "autonomous" ]] && exit 0 || exit 3
fi

match=""
if [[ -d "$root" ]]; then
	while IFS= read -r file; do
		if TARGET_PROJECT="$target" node - "$file" "$scope" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [f,s]=process.argv.slice(2);const p=JSON.parse(fs.readFileSync(f));process.exit(p.skill==='dynamic-mocker'&&p.scope===s&&['planned','approved','in_progress'].includes(p.status)&&path.resolve(p.target_project||'')===path.resolve(process.env.TARGET_PROJECT||'')?0:1);
NODE
		then match="$file"; fi
	done < <(find "$root" -mindepth 2 -maxdepth 2 -name plan.json -print 2>/dev/null | sort)
fi
[[ -z "$match" ]] && { echo '{"decision":"new"}'; exit 0; }
TARGET_PROJECT="$target" emit_plan "$match"
[[ "$execution_mode" == "autonomous" ]] && exit 0 || exit 3
