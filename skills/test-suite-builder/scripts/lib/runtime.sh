#!/bin/bash
set -euo pipefail

need() { [[ -n "${2:-}" ]] || { echo "ERROR: missing $1" >&2; exit 5; }; }

state() {
  node - "$@" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [op, ...args] = process.argv.slice(2);
const write = (file, value) => fs.writeFileSync(file, JSON.stringify(value, null, 2));
const timestamp = () => new Date().toISOString().replace(/[-:.]/g, '').replace('Z', 'Z');
const safe = value => value.replace(/[^\w-]/g, '-');

if (op === 'init') {
  const [target, scope, output] = args;
  const root = path.resolve(target, output);
  if (!fs.existsSync(target) || !root.startsWith(`${path.resolve(target)}${path.sep}`)) process.exit(5);
  fs.mkdirSync(root, { recursive: true });
  const latest = path.join(root, 'latest.json');
  if (fs.existsSync(latest)) {
    const previous = JSON.parse(fs.readFileSync(latest));
    const previousState = path.join(root, 'runs', previous.run_id, 'state.json');
    if (fs.existsSync(previousState)) {
      const previousData = JSON.parse(fs.readFileSync(previousState));
      if (previousData.scope.name === scope && previousData.status !== 'complete') process.exit(3);
    }
  }
  const runId = `${timestamp()}-${safe(scope)}`;
  const runRoot = path.join(root, 'runs', runId);
  const planRoot = path.join(root, 'plans', runId);
  const now = new Date().toISOString();
  fs.mkdirSync(path.join(runRoot, 'commands'), { recursive: true });
  fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
  fs.mkdirSync(planRoot, { recursive: true });
  const stateData = { schema_version: 1, skill: 'test-suite-builder', run_id: runId, status: 'planned', started_at: now, updated_at: now, target_project: path.resolve(target), plan_ref: path.relative(root, path.join(planRoot, 'plan.json')), scope: { name: scope, coverage: [] }, inputs: { output_root: output }, commands: [], artifacts: [], result: null, blockers: [], cleanup: { required: false, status: 'not_applicable' }, next_action: 'Await explicit plan approval' };
  write(path.join(runRoot, 'state.json'), stateData);
  write(latest, { run_id: runId, state: path.relative(root, path.join(runRoot, 'state.json')) });
  console.log(runRoot);
  process.exit(0);
}

const [runRoot] = args;
const stateFile = path.join(runRoot, 'state.json');
if (!fs.existsSync(stateFile)) process.exit(5);
const data = JSON.parse(fs.readFileSync(stateFile));
if (op === 'change') {
  data.status = 'in_progress';
  const [, layer, files, coverage, selection] = args;
  data.scope.coverage.push({ layer, files: JSON.parse(files), coverage_ids: JSON.parse(coverage), selection });
  data.artifacts.push('artifacts/coverage-matrix.json');
  write(path.join(runRoot, 'artifacts/coverage-matrix.json'), data.scope.coverage);
  const planFile = path.resolve(runRoot, '..', '..', data.plan_ref);
  if (fs.existsSync(planFile)) { const plan = JSON.parse(fs.readFileSync(planFile)); plan.status = 'in_progress'; write(planFile, plan); }
}
if (op === 'command') {
  const [, name, command, code, log] = args;
  data.commands.push({ name, command, started_at: new Date().toISOString(), finished_at: new Date().toISOString(), exit_code: Number(code), log });
}
if (op === 'status') {
  data.status = args[1];
  data.next_action = args[2];
}
if (op === 'plan') {
  const [, planId, scope, layers, dataStrategy] = args;
  const planRoot = path.resolve(runRoot, '..', '..', 'plans', planId);
  const now = new Date().toISOString();
  const plan = { schema_version: 1, skill: 'test-suite-builder', plan_id: planId, scope, status: 'planned', created_at: now, approved_at: null, completed_at: null, run_id: null, target_project: data.target_project, document: 'plan.md', suite: { layers: JSON.parse(layers || '[]'), layers_excluded: [], data_strategy: dataStrategy || 'real-data', files_to_create: [], files_to_modify: [], tags: [], handoff_source: null } };
  fs.mkdirSync(planRoot, { recursive: true });
  write(path.join(planRoot, 'plan.json'), plan);
  const indexFile = path.join(path.dirname(planRoot), 'index.json');
  const index = fs.existsSync(indexFile) ? JSON.parse(fs.readFileSync(indexFile)) : { schema_version: 1, plans: [] };
  index.plans = index.plans.filter(entry => entry.plan_id !== planId);
  index.plans.push({ plan_id: planId, scope, status: 'planned', document: path.relative(path.resolve(runRoot, '..', '..'), path.join(planRoot, 'plan.md')) });
  write(indexFile, index);
  fs.writeFileSync(path.join(planRoot, 'plan.md'), `# Suite Plan - ${scope}\n\n- Plan ID: ${planId}\n- Created at: ${now}\n- Approved at: -\n- Status: planned\n- Run ID: ${data.run_id}\n- Target project: ${data.target_project}\n\n## Suite Plan\n- Flow(s): ${scope}\n- Layers proposed: ${layers}\n- Data strategy: ${dataStrategy || 'real-data'}\n`);
  data.scope.name = scope;
  data.plan_ref = path.relative(path.resolve(runRoot, '..', '..'), path.join(planRoot, 'plan.json'));
  data.next_action = 'Await explicit plan approval';
}
if (op === 'approve') {
  const approval = args[1] ? JSON.parse(args[1]) : {};
  data.status = 'approved';
  data.approval = approval;
  data.next_action = 'Approved plan ready for suite inspection';
  if (data.plan_ref) {
    const planFile = path.resolve(runRoot, '..', '..', data.plan_ref);
    const plan = JSON.parse(fs.readFileSync(planFile));
    plan.status = 'approved';
    plan.approved_at = new Date().toISOString();
    plan.run_id = data.run_id;
    write(planFile, plan);
    const markdown = path.join(path.dirname(planFile), plan.document || 'plan.md');
    let text = fs.readFileSync(markdown, 'utf8');
    text = text.replace(/- Approved at: .*/, `- Approved at: ${plan.approved_at}`).replace(/- Status: .*/, '- Status: approved');
    fs.writeFileSync(markdown, text);
  }
}
if (op === 'set-report') {
  const reportPath = path.resolve(args[1]);
  data.reportPath = reportPath;
  data.reportGeneratedAt = new Date().toISOString();
  data.attachmentsPath = path.join(path.dirname(reportPath), 'test-results');
  data.status = 'verified';
  data.next_action = 'Review HTML evidence and confirm before opening';
  write(path.join(runRoot, 'report.json'), { reportPath, reportGeneratedAt: data.reportGeneratedAt, attachmentsPath: data.attachmentsPath });
}
data.updated_at = new Date().toISOString();
write(stateFile, data);
NODE
}

manifest() {
  node - "$1" "$2" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [root, target] = process.argv.slice(2);
const pkg = JSON.parse(fs.readFileSync(path.join(target, 'package.json')));
const scripts = pkg.scripts || {};
const command = names => names.map(name => scripts[name] && name).find(Boolean) || null;
const output = { package_manager: fs.existsSync(path.join(target, 'pnpm-lock.yaml')) ? 'pnpm' : fs.existsSync(path.join(target, 'yarn.lock')) ? 'yarn' : 'npm', playwright_config: ['playwright.config.ts', 'playwright.config.js', 'playwright.config.mts'].find(file => fs.existsSync(path.join(target, file))) || null, test_directories: ['tests', 'test', 'e2e'].filter(dir => fs.existsSync(path.join(target, dir))), lint_script: command(['lint', 'eslint']), typecheck_script: command(['typecheck', 'type-check', 'check-types', 'tsc']) };
fs.writeFileSync(path.join(root, 'artifacts', 'capability-manifest.json'), JSON.stringify(output, null, 2));
if (!output.playwright_config) process.exit(2);
NODE
}
