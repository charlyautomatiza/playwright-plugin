#!/bin/bash
set -euo pipefail
run="${1:-}"; files_json="${2:-[]}"
[[ -n "$run" && -f "$run/state.json" ]] || exit 5
node - "$run" "$files_json" <<'NODE'
const fs = require('node:fs');
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const [run, raw] = process.argv.slice(2);
const state = JSON.parse(fs.readFileSync(path.join(run, 'state.json'), 'utf8'));
const files = JSON.parse(raw);
if (!Array.isArray(files)) process.exit(5);
if (state.autonomous) {
	if (state.execution_mode !== 'autonomous' || state.plan_mode !== 'autonomous') process.exit(1);
	const planFile = path.resolve(run, '..', '..', state.plan_ref);
	if (!fs.existsSync(planFile)) process.exit(1);
	const plan = JSON.parse(fs.readFileSync(planFile, 'utf8'));
	if (plan.execution?.mode !== 'autonomous') process.exit(1);
	if (!files.length) { console.log('execution_mode=autonomous'); console.log('persistence=verified'); process.exit(0); }
}
if (!files.length) process.exit(5);
const result = spawnSync('git', ['-C', state.target_project, 'status', '--porcelain', '--', ...files], { encoding: 'utf8' });
if (result.status !== 0 || !result.stdout.trim()) process.exit(1);
process.stdout.write(result.stdout);
NODE