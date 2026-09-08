#!/bin/bash
set -euo pipefail

need() { [[ -n "${2:-}" ]] || { echo "ERROR: missing $1" >&2; exit 5; }; }

a11y() {
  node - "$@" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [op, ...args] = process.argv.slice(2);
const write = (file, value) => fs.writeFileSync(file, JSON.stringify(value, null, 2));
const stamp = () => { const value = new Date().toISOString(); return `${value.slice(0, 19).replace(/[-:]/g, '').replace('T', '-')}-${value.slice(20, 23)}`; };
const safe = value => value.replace(/[^a-zA-Z0-9_-]/g, '-');

if (op === 'init') {
  const [target, scope, routesArg, rulesArg, auditMode = 'axe-only'] = args;
  if (!fs.existsSync(target)) process.exit(2);
  if (!['axe-only', 'full'].includes(auditMode)) process.exit(5);
  const root = path.resolve(target, 'docs/a11y');
  const id = `${stamp()}-${safe(scope)}`;
  const runRoot = path.join(root, 'runs', id);
  const planDir = path.join(root, 'plans', id);
  const now = new Date().toISOString();
  const routes = JSON.parse(routesArg);
  const rules = JSON.parse(rulesArg);
  const plan = {
    schema_version: 1, skill: 'a11y-sentinel', plan_id: id, scope, status: 'planned',
    created_at: now, approved_at: null, completed_at: null, run_id: null,
    superseded_by: null, target_project: path.resolve(target), document: 'plan.md',
    audit: { routes, rules, severity_threshold: 'serious', mode: auditMode, ...(auditMode === 'full' ? { functional_checks: ['keyboard', 'focus', 'landmarks'] } : {}) },
    auth: { strategy: 'pending-confirmation', required_keys: [] }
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
  fs.writeFileSync(path.join(planDir, 'plan.md'), `# Accessibility Audit Plan - ${scope}\n\n- Plan ID: ${id}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: -\n- Target project: ${path.resolve(target)}\n\n## Accessibility Audit Plan\n- Routes: ${JSON.stringify(routes)}\n- Rules: ${JSON.stringify(rules)}\n- Severity threshold: serious\n${auditMode === 'full' ? '- Functional checks: keyboard, focus, landmarks' : '- Functional checks: none (axe-only mode)'}\n`);
  const state = {
    schema_version: 1, skill: 'a11y-sentinel', run_id: id, status: 'planned',
    started_at: now, updated_at: now, target_project: path.resolve(target),
    plan_ref: path.relative(root, path.join(planDir, 'plan.json')),
    scope: { name: scope, routes }, inputs: { rules, mode: auditMode }, auth: { strategy: 'pending-confirmation', required_keys: [] }, commands: [],
    artifacts: ['artifacts/audit-manifest.json'], result: null, blockers: [],
    cleanup: { required: false, status: 'not_applicable' }, next_action: 'Await explicit plan approval'
  };
  write(path.join(runRoot, 'state.json'), state);
  write(path.join(runRoot, 'artifacts/audit-manifest.json'), { routes, rules });
  write(path.join(root, 'latest.json'), { run_id: id, state: path.relative(root, path.join(runRoot, 'state.json')) });
  console.log(runRoot);
  process.exit(0);
}

const [runRoot, ...rest] = args;
const stateFile = path.join(runRoot, 'state.json');
if (!fs.existsSync(stateFile)) process.exit(5);
const state = JSON.parse(fs.readFileSync(stateFile, 'utf8'));
if (op === 'results') {
  state.status = 'in_progress';
  const findings = JSON.parse(rest[0]);
  write(path.join(runRoot, 'artifacts/findings.json'), findings);
  state.artifacts.push('artifacts/findings.json');
  state.result = { findings };
  const planFile = path.resolve(runRoot, '..', '..', state.plan_ref);
  if (fs.existsSync(planFile)) { const plan = JSON.parse(fs.readFileSync(planFile)); plan.status = 'in_progress'; write(planFile, plan); }
}
if (op === 'status') {
  state.status = rest[0];
  state.next_action = rest[1];
}
state.updated_at = new Date().toISOString();
write(stateFile, state);
NODE
}
