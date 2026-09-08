#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";node - "$run" <<'NODE'
const fs=require('node:fs'),path=require('node:path');
const run=process.argv[2];
const state=JSON.parse(fs.readFileSync(path.join(run,'state.json'),'utf8'));
const findings=state.result&&state.result.findings;
if(!findings){process.exit(2)}
const scanned=new Set(findings.map(x=>x.route));
if(state.scope.routes.some(x=>!scanned.has(x))){process.exit(1)}
const report=path.join(state.target_project,'playwright-report','index.html');
if(!fs.existsSync(report)||!state.audit_started_at){
	console.error('HTML report freshness check failed: report or audit start timestamp is missing');
	process.exit(1);
}
const reportTime=fs.statSync(report).mtimeMs;
const auditStart=Date.parse(state.audit_started_at);
if(!Number.isFinite(auditStart)||reportTime<=auditStart){
	console.error(`HTML report freshness check failed: ${report} was not regenerated after audit start`);
	process.exit(1);
}
NODE
classification=$(node -e "const s=require('$run/state.json');console.log(s.result.findings.length?'violations_found':'pass')");a11y status "$run" verified "Audit $classification; record remediation and handoff";"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/complete-plan.sh" "$run" "$classification" "runs/${run##*/}/artifacts/findings.json";echo "$classification"