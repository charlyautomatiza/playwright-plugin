#!/bin/bash
set -euo pipefail

need() { [[ -n "${2:-}" ]] || { echo "ERROR: missing $1" >&2; exit 5; }; }

mock_state() {
  node - "$@" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [op, ...args] = process.argv.slice(2);
const write = (file, value) => fs.writeFileSync(file, JSON.stringify(value, null, 2));
const stamp = () => { const value = new Date().toISOString(); return value.slice(0, 19).replace(/[-:]/g, '').replace('T', '-'); };
const safe = value => value.replace(/[^a-zA-Z0-9_-]/g, '-');

if (op === 'init') {
  const [target, scope, pattern, intent, mode] = args;
  const root = path.resolve(target, 'docs/mocking');
  if (!fs.existsSync(target) || !root.startsWith(`${path.resolve(target)}${path.sep}`)) process.exit(5);
  fs.mkdirSync(root, { recursive: true });
  const plansRoot = path.join(root, 'plans');
  let planFile = null;
  if (fs.existsSync(plansRoot)) {
    for (const directory of fs.readdirSync(plansRoot)) {
      const candidate = path.join(plansRoot, directory, 'plan.json');
      if (!fs.existsSync(candidate)) continue;
      const plan = JSON.parse(fs.readFileSync(candidate));
      if (plan.scope === scope && plan.status === 'approved') { planFile = candidate; break; }
    }
  }
  const runId = `${stamp()}-${safe(scope)}`;
  const runRoot = path.join(root, 'runs', runId);
  const now = new Date().toISOString();
  fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
  fs.mkdirSync(path.join(runRoot, 'commands'), { recursive: true });
  if (!planFile) {
    const planDirectory = path.join(plansRoot, runId);
    planFile = path.join(planDirectory, 'plan.json');
    fs.mkdirSync(planDirectory, { recursive: true });
    const plan = { schema_version: 1, skill: 'dynamic-mocker', plan_id: runId, scope, status: 'planned', created_at: now, approved_at: null, completed_at: null, run_id: null, superseded_by: null, target_project: path.resolve(target), document: 'plan.md', mocking: { endpoints: [{ pattern, method: 'GET', intent, mode }], data_strategy: 'runtime-input', persistence_expectation: 'verify after reload', cleanup_contract: { required: true } } };
    write(planFile, plan);
    fs.writeFileSync(path.join(planDirectory, 'plan.md'), `# Mock Plan - ${scope}\n\n- Plan ID: ${runId}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n\n## Mock Plan\n- Endpoint: ${pattern}\n- Intent: ${intent}\n- Mode: ${mode}\n- Cleanup required: true\n`);
  }
  const plan = JSON.parse(fs.readFileSync(planFile));
  plan.run_id = runId;
  write(planFile, plan);
  const state = { schema_version: 1, skill: 'dynamic-mocker', run_id: runId, status: plan.status === 'approved' ? 'approved' : 'planned', started_at: now, updated_at: now, target_project: path.resolve(target), plan_ref: path.relative(root, planFile), scope: { name: scope }, inputs: { pattern, intent, mode }, commands: [], artifacts: [], result: { route_hits: 0, ui_observed: false }, blockers: [], cleanup: { required: true, status: 'pending' }, next_action: plan.status === 'approved' ? 'Exercise the approved mock route' : 'Await explicit plan approval' };
  write(path.join(runRoot, 'state.json'), state);
  write(path.join(root, 'latest.json'), { run_id: runId, state: path.relative(root, path.join(runRoot, 'state.json')) });
  console.log(runRoot);
  process.exit(0);
}

const [runRoot, ...rest] = args;
const stateFile = path.join(runRoot, 'state.json');
if (!fs.existsSync(stateFile)) process.exit(5);
const state = JSON.parse(fs.readFileSync(stateFile, 'utf8'));
if (op === 'exercise') {
  state.status = 'in_progress';
  const [request, ui] = rest;
  if (!fs.existsSync(path.resolve(runRoot, request)) || !fs.existsSync(path.resolve(runRoot, ui))) process.exit(5);
  state.result.route_hits += 1;
  state.result.ui_observed = true;
  state.artifacts.push(request, ui);
  const planFile = path.resolve(runRoot, '..', '..', state.plan_ref);
  if (fs.existsSync(planFile)) { const plan = JSON.parse(fs.readFileSync(planFile)); plan.status = 'in_progress'; write(planFile, plan); }
}
if (op === 'status') { state.status = rest[0]; state.next_action = rest[1]; }
if (op === 'cleanup') {
  const proof = rest[0];
  if (!fs.existsSync(path.resolve(runRoot, proof))) process.exit(4);
  state.cleanup.status = 'complete';
  state.artifacts.push(proof);
}
state.updated_at = new Date().toISOString();
write(stateFile, state);
NODE
}
