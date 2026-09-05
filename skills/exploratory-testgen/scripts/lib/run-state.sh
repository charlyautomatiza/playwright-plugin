#!/bin/bash

require_value() {
  local name="$1" value="$2"
  [[ -n "$value" ]] || { echo "ERROR: missing $name" >&2; exit 5; }
}

create_run() {
  local target="$1" scope="$2" plan_id="$3" output="${4:-docs/testing}"
  [[ -d "$target" ]] || { echo "ERROR: target project does not exist: $target" >&2; exit 2; }
  [[ "$output" != /* && "$output" != *".."* ]] || { echo "ERROR: output must be relative to target project" >&2; exit 5; }
  node - "$target" "$scope" "$plan_id" "$output" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [target, scope, planId, output] = process.argv.slice(2);
const root = path.resolve(target, output);
if (!root.startsWith(`${path.resolve(target)}${path.sep}`)) process.exit(5);
fs.mkdirSync(root, { recursive: true });
const latestPath = path.join(root, 'latest.json');
if (fs.existsSync(latestPath)) {
  const latest = JSON.parse(fs.readFileSync(latestPath, 'utf8'));
  const prior = path.join(root, 'runs', latest.run_id, 'state.json');
  if (fs.existsSync(prior)) {
    const state = JSON.parse(fs.readFileSync(prior, 'utf8'));
    if (state.scope.name === scope && state.status !== 'complete') {
      console.error(`ERROR: unreconciled run ${state.run_id} for scope ${scope}`); process.exit(3);
    }
  }
}
const runId = `${new Date().toISOString().replace(/[-:.]/g, '').replace('Z', 'Z')}-${scope.replace(/[^a-zA-Z0-9_-]/g, '-')}`;
const runRoot = path.join(root, 'runs', runId);
fs.mkdirSync(path.join(runRoot, 'commands'), { recursive: true });
fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
const now = new Date().toISOString();
const state = { schema_version: 1, skill: 'exploratory-testgen', run_id: runId, status: 'planned', started_at: now, updated_at: now, target_project: path.resolve(target), scope: { name: scope, plan_id: planId, flows: [] }, inputs: { output_root: output }, commands: [], artifacts: [], result: null, blockers: [], cleanup: { required: true, status: 'pending' }, next_action: 'Run readiness checks' };
fs.writeFileSync(path.join(runRoot, 'state.json'), JSON.stringify(state, null, 2));
fs.writeFileSync(latestPath, JSON.stringify({ run_id: runId, state: path.relative(root, path.join(runRoot, 'state.json')) }, null, 2));
console.log(runRoot);
NODE
}

update_state() {
  local run_root="$1" status="$2" next_action="$3"
  node - "$run_root" "$status" "$next_action" <<'NODE'
const fs = require('node:fs'); const path = require('node:path');
const [root, status, next] = process.argv.slice(2); const file = path.join(root, 'state.json');
if (!fs.existsSync(file)) process.exit(5); const state = JSON.parse(fs.readFileSync(file, 'utf8'));
const transitions = { planned: ['running', 'blocked'], running: ['blocked', 'failed', 'verified'], blocked: ['running'], failed: ['running'], verified: ['complete'] };
if (!(transitions[state.status] || []).includes(status) && state.status !== status) process.exit(5);
state.status = status; state.next_action = next; state.updated_at = new Date().toISOString(); fs.writeFileSync(file, JSON.stringify(state, null, 2));
NODE
}