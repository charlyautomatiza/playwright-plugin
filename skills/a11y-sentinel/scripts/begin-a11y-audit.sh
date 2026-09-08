#!/bin/bash
set -euo pipefail

run_root="${1:-}"
[[ -n "$run_root" && -f "$run_root/state.json" ]] || exit 2

node - "$run_root" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const runRoot = process.argv[2];
const stateFile = path.join(runRoot, 'state.json');
const state = JSON.parse(fs.readFileSync(stateFile, 'utf8'));
if (state.status !== 'approved') process.exit(3);

const startedAt = new Date().toISOString();
state.audit_started_at = startedAt;
state.updated_at = startedAt;
state.next_action = 'Run the approved Playwright accessibility audit';
fs.writeFileSync(stateFile, JSON.stringify(state, null, 2));
console.log(startedAt);
NODE