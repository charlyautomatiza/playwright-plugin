#!/bin/bash
set -euo pipefail

need() { [[ -n "${2:-}" ]] || { echo "ERROR: missing $1" >&2; exit 5; }; }

visual() {
  node - "$@" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [op, ...args] = process.argv.slice(2);
const write = (file, value) => fs.writeFileSync(file, JSON.stringify(value, null, 2));
const stamp = () => { const value = new Date().toISOString(); return value.slice(0, 19).replace(/[-:]/g, '').replace('T', '-'); };
const safe = value => value.replace(/[^a-zA-Z0-9_-]/g, '-');

if (op === 'init') {
  const [target, scope, routesArg, viewportsArg, policy] = args;
  if (!fs.existsSync(target)) process.exit(2);
  const root = path.resolve(target, 'docs/visual');
  const id = `${stamp()}-${safe(scope)}`;
  const runRoot = path.join(root, 'runs', id);
  const planDir = path.join(root, 'plans', id);
  const now = new Date().toISOString();
  const routes = JSON.parse(routesArg);
  const viewports = JSON.parse(viewportsArg);
  const plan = {
    schema_version: 1, skill: 'visual-guard', plan_id: id, scope, status: 'planned',
    created_at: now, approved_at: null, completed_at: null, run_id: null,
    superseded_by: null, target_project: path.resolve(target), document: 'plan.md',
    visual: { routes, viewports, baseline_policy: policy, masks: [], determinism_controls: ['animations-disabled', 'network-idle'] }
  };
  fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
  fs.mkdirSync(path.join(runRoot, 'commands'), { recursive: true });
  fs.mkdirSync(planDir, { recursive: true });
  write(path.join(planDir, 'plan.json'), plan);
  const indexFile = path.join(root, 'plans', 'index.json');
  const index = fs.existsSync(indexFile) ? JSON.parse(fs.readFileSync(indexFile)) : { schema_version: 1, plans: [] };
  index.plans = index.plans.filter(entry => entry.plan_id !== id);
  index.plans.push({ plan_id: id, scope, status: 'planned', document: path.relative(root, path.join(planDir, 'plan.md')) });
  write(indexFile, index);
  fs.writeFileSync(path.join(planDir, 'plan.md'), `# Visual Baseline Plan - ${scope}\n\n- Plan ID: ${id}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n\n## Visual Baseline Plan\n- Routes: ${JSON.stringify(routes)}\n- Viewports: ${JSON.stringify(viewports)}\n- Baseline policy: ${policy}\n- Masks: []\n- Determinism controls: animations-disabled, network-idle\n`);
  const state = {
    schema_version: 1, skill: 'visual-guard', run_id: id, status: 'planned',
    started_at: now, updated_at: now, target_project: path.resolve(target),
    plan_ref: path.relative(root, path.join(planDir, 'plan.json')),
    scope: { name: scope, routes, viewports }, inputs: { baseline_policy: policy },
    commands: [], artifacts: ['artifacts/visual-manifest.json'], result: null, blockers: [],
    cleanup: { required: false, status: 'not_applicable' }, next_action: 'Await explicit plan approval'
  };
  write(path.join(runRoot, 'state.json'), state);
  write(path.join(runRoot, 'artifacts/visual-manifest.json'), state.scope);
  write(path.join(root, 'latest.json'), { run_id: id, state: path.relative(root, path.join(runRoot, 'state.json')) });
  console.log(runRoot);
  process.exit(0);
}

const [runRoot, ...rest] = args;
const stateFile = path.join(runRoot, 'state.json');
if (!fs.existsSync(stateFile)) process.exit(5);
const state = JSON.parse(fs.readFileSync(stateFile, 'utf8'));
if (op === 'result') { state.status = 'in_progress'; state.result = { classification: rest[0], cases: JSON.parse(rest[1]) }; const planFile = path.resolve(runRoot, '..', '..', state.plan_ref); if (fs.existsSync(planFile)) { const plan = JSON.parse(fs.readFileSync(planFile)); plan.status = 'in_progress'; write(planFile, plan); } }
if (op === 'approval') {
  state.result = { ...(state.result || {}), baseline_update: { approval_record: rest[0], cases: JSON.parse(rest[1]) } };
  const planFile = path.resolve(runRoot, '..', '..', state.plan_ref);
  if (!fs.existsSync(planFile)) process.exit(4);
  const plan = JSON.parse(fs.readFileSync(planFile));
  plan.visual.baseline_update = state.result.baseline_update;
  write(planFile, plan);
}
if (op === 'status') { state.status = rest[0]; state.next_action = rest[1]; }
state.updated_at = new Date().toISOString();
write(stateFile, state);
NODE
}
