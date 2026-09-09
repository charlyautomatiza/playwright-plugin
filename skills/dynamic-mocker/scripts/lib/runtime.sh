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
  const [target, scope, pattern, intent, mode, executionMode = 'manual', sourcePlanRef = ''] = args;
  if (!['manual', 'autonomous'].includes(executionMode)) process.exit(5);
  const root = path.resolve(target, 'docs/mocking');
  if (!fs.existsSync(target) || !root.startsWith(`${path.resolve(target)}${path.sep}`)) process.exit(5);
  fs.mkdirSync(root, { recursive: true });
  const plansRoot = path.join(root, 'plans');
  let planFile = null;
  if (sourcePlanRef) {
    const candidate = path.resolve(root, sourcePlanRef);
    if (!candidate.startsWith(`${plansRoot}${path.sep}`) || !fs.existsSync(candidate)) process.exit(5);
    planFile = candidate.endsWith('plan.json') ? candidate : path.join(candidate, 'plan.json');
    if (!fs.existsSync(planFile)) process.exit(5);
  } else if (fs.existsSync(plansRoot)) {
    for (const directory of fs.readdirSync(plansRoot)) {
      const candidate = path.join(plansRoot, directory, 'plan.json');
      if (!fs.existsSync(candidate)) continue;
      const plan = JSON.parse(fs.readFileSync(candidate));
      if (plan.scope === scope && plan.status === 'approved' && (!plan.execution || plan.execution.mode === executionMode)) { planFile = candidate; break; }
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
    const plan = { schema_version: 2, skill: 'dynamic-mocker', plan_id: runId, scope, status: 'planned', created_at: now, approved_at: null, completed_at: null, run_id: null, superseded_by: null, target_project: path.resolve(target), document: 'plan.md', execution: { mode: executionMode, plan_origin: sourcePlanRef ? 'reused-explicit' : 'new', source_plan_ref: sourcePlanRef || null, approval: null }, reuse: { inspected: [], reused: [], extended: [], created: [], rejected: [] }, mocking: { endpoints: [{ pattern, method: 'GET', intent, mode }], data_strategy: 'runtime-input', persistence_expectation: 'verify after reload', cleanup_contract: { required: true } } };
    write(planFile, plan);
    fs.writeFileSync(path.join(planDirectory, 'plan.md'), `# Mock Plan - ${scope}\n\n- Plan ID: ${runId}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n\n## Mock Plan\n- Endpoint: ${pattern}\n- Intent: ${intent}\n- Mode: ${mode}\n- Cleanup required: true\n`);
  }
  const plan = JSON.parse(fs.readFileSync(planFile));
  plan.run_id = runId;
  write(planFile, plan);
  const autonomous = executionMode === 'autonomous' || plan.execution?.mode === 'autonomous';
  const effectiveMode = autonomous ? 'autonomous' : 'manual';
  const state = { schema_version: 2, skill: 'dynamic-mocker', run_id: runId, status: plan.status === 'approved' ? 'approved' : 'planned', execution_mode: effectiveMode, plan_mode: effectiveMode, plan_origin: plan.execution?.plan_origin || 'new', source_plan_ref: plan.execution?.source_plan_ref || null, autonomous, started_at: now, updated_at: now, target_project: path.resolve(target), plan_ref: path.relative(root, planFile), scope: { name: scope }, inputs: { pattern, intent, mode }, commands: [], artifacts: [], decision_log: [], reuse: plan.reuse || { inspected: [], reused: [], extended: [], created: [] }, result: { route_hits: 0, ui_observed: false }, blockers: [], cleanup: { required: true, status: 'pending' }, next_action: plan.status === 'approved' ? `${autonomous ? 'AUTONOMOUS: ' : ''}Exercise the approved mock route` : `${autonomous ? 'AUTONOMOUS: Await technical approval transition' : 'Await explicit plan approval'}` };
  write(path.join(runRoot, 'state.json'), state);
  write(path.join(root, 'latest.json'), { run_id: runId, plan_ref: path.relative(root, planFile), execution_mode: effectiveMode, autonomous, state: path.relative(root, path.join(runRoot, 'state.json')) });
  console.log(`execution_mode=${effectiveMode}`);
  console.log(`plan_mode=${effectiveMode}`);
  console.log(`plan_origin=${state.plan_origin}`);
  console.log(`plan_id=${plan.plan_id}`);
  console.log(`run_id=${runId}`);
  console.log(`status=${state.status}`);
  console.log(runRoot);
  process.exit(0);
}

const [runRoot, ...rest] = args;
const stateFile = path.join(runRoot, 'state.json');
if (!fs.existsSync(stateFile)) process.exit(5);
const state = JSON.parse(fs.readFileSync(stateFile, 'utf8'));
if (op === 'exercise') {
  if (state.status !== 'approved' && state.status !== 'in_progress') process.exit(3);
  state.status = 'in_progress';
  const [request, ui] = rest;
  if (!fs.existsSync(path.resolve(runRoot, request)) || !fs.existsSync(path.resolve(runRoot, ui))) process.exit(5);
  state.result.route_hits += 1;
  state.result.ui_observed = true;
  state.artifacts.push(request, ui);
  const planFile = path.resolve(runRoot, '..', '..', state.plan_ref);
  if (fs.existsSync(planFile)) { const plan = JSON.parse(fs.readFileSync(planFile)); if (!['approved', 'in_progress'].includes(plan.status)) process.exit(3); plan.status = 'in_progress'; write(planFile, plan); }
}
if (op === 'status') { state.status = rest[0]; state.next_action = `${state.autonomous ? 'AUTONOMOUS: ' : ''}${rest[1]}`; }
if (op === 'cleanup') {
  const proof = rest[0];
  if (!fs.existsSync(path.resolve(runRoot, proof))) process.exit(4);
  state.cleanup.status = 'complete';
  state.artifacts.push(proof);
}
state.updated_at = new Date().toISOString();
write(stateFile, state);
console.log(`execution_mode=${state.execution_mode}`);
console.log(`plan_mode=${state.plan_mode}`);
console.log(`plan_origin=${state.plan_origin}`);
console.log(`run_id=${state.run_id}`);
console.log(`status=${state.status}`);
NODE
}
