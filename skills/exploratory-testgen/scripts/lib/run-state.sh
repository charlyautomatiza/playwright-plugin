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
const timestamp = new Date().toISOString().slice(0, 19).replace(/[-:]/g, '').replace('T', '-');
const runId = `${timestamp}-${scope.replace(/[^a-zA-Z0-9_-]/g, '-')}`;
const runRoot = path.join(root, 'runs', runId);
fs.mkdirSync(path.join(runRoot, 'commands'), { recursive: true });
fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
const now = new Date().toISOString();
const planDir = path.join(root, 'plans', runId);
fs.mkdirSync(planDir, { recursive: true });
const plan = { schema_version: 1, skill: 'exploratory-testgen', plan_id: planId, scope, status: 'planned', created_at: now, approved_at: null, completed_at: null, run_id: null, superseded_by: null, target_project: path.resolve(target), document: 'plan.md', exploration: { target_url: null, flows: [], pass_fail_criteria: [], evidence_plan: { output_root: output }, risks: [] } };
fs.writeFileSync(path.join(planDir, 'plan.json'), JSON.stringify(plan, null, 2));
const indexPath = path.join(root, 'plans', 'index.json');
const index = fs.existsSync(indexPath) ? JSON.parse(fs.readFileSync(indexPath, 'utf8')) : { schema_version: 1, plans: [] };
index.plans = index.plans.filter(entry => entry.plan_id !== planId);
index.plans.push({ plan_id: planId, scope, status: 'planned', document: path.relative(root, path.join(planDir, 'plan.md')) });
fs.writeFileSync(indexPath, JSON.stringify(index, null, 2));
fs.writeFileSync(path.join(planDir, 'plan.md'), `# Exploratory Test Plan - ${scope}\n\n- Plan ID: ${planId}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n\n## Exploratory Test Plan\n- Scope: ${scope}\n- Target URL and environment: pending input\n- Ordered critical flows: pending input\n- Pass/fail criteria: pending input\n- Evidence output: ${output}\n`);
const state = { schema_version: 1, skill: 'exploratory-testgen', run_id: runId, status: 'planned', started_at: now, updated_at: now, target_project: path.resolve(target), plan_ref: path.relative(root, path.join(planDir, 'plan.json')), scope: { name: scope, plan_id: planId, flows: [] }, inputs: { output_root: output }, commands: [], artifacts: [], result: null, blockers: [], cleanup: { required: true, status: 'pending' }, next_action: 'Await explicit plan approval' };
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
const transitions = { planned: ['approved', 'running', 'blocked', 'superseded', 'abandoned'], approved: ['running', 'superseded', 'abandoned'], running: ['blocked', 'failed', 'verified'], blocked: ['running'], failed: ['running'], verified: ['complete'], complete: [], superseded: [], abandoned: [] };
if (!(transitions[state.status] || []).includes(status) && state.status !== status) process.exit(5);
state.status = status; state.next_action = next; state.updated_at = new Date().toISOString(); fs.writeFileSync(file, JSON.stringify(state, null, 2));
NODE
}