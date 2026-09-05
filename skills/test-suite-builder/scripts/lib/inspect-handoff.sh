#!/bin/bash
set -euo pipefail

inspect_handoff() {
  local target="$1" scope="$2"
  node - "$target" "$scope" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [target, requestedScope] = process.argv.slice(2);
const root = path.resolve(target);
const testingRoot = path.join(root, 'docs', 'testing');
const latestPath = path.join(testingRoot, 'latest.json');
const emit = (payload, code = 0) => { process.stdout.write(`${JSON.stringify(payload, null, 2)}\n`); process.exit(code); };
const readJson = file => { try { return JSON.parse(fs.readFileSync(file, 'utf8')); } catch { return null; } };
const contained = (runRoot, relativePath) => {
  if (typeof relativePath !== 'string' || !relativePath || path.isAbsolute(relativePath)) return false;
  const resolved = path.resolve(runRoot, relativePath);
  if (!resolved.startsWith(`${path.resolve(runRoot)}${path.sep}`) || !fs.existsSync(resolved)) return false;
  try { return fs.realpathSync(resolved).startsWith(`${fs.realpathSync(runRoot)}${path.sep}`); } catch { return false; }
};
if (!fs.existsSync(latestPath)) emit({ status: 'not_found', reason: 'no_exploration_latest_json' });
const latest = readJson(latestPath);
if (!latest || typeof latest.run_id !== 'string' || !/^[A-Za-z0-9_-]+$/.test(latest.run_id)) emit({ status: 'ignored', reason: 'latest_json_invalid' });
const runRoot = path.join(testingRoot, 'runs', latest.run_id);
const state = readJson(path.join(runRoot, 'state.json'));
const handoff = readJson(path.join(runRoot, 'handoff.json'));
if (!state || !handoff) emit({ status: 'ignored', reason: 'exploration_state_or_handoff_missing', run_id: latest.run_id });
if (state.skill !== 'exploratory-testgen' || !['verified', 'complete'].includes(state.status)) emit({ status: 'ignored', reason: 'exploration_run_not_terminal', run_id: latest.run_id });
if (path.resolve(String(state.target_project || '')) !== root || path.resolve(String(handoff.target_project || '')) !== root) emit({ status: 'ignored', reason: 'project_mismatch', run_id: latest.run_id, expected_target: root });
if (handoff.schema_version !== 1 || handoff.producer !== 'exploratory-testgen' || handoff.run_id !== latest.run_id || !['verified', 'partial'].includes(handoff.source_status) || typeof handoff.exploration_scope !== 'string' || !Array.isArray(handoff.flows) || handoff.flows.length === 0) emit({ status: 'ignored', reason: 'handoff_schema_invalid', run_id: latest.run_id });
for (const flow of handoff.flows) {
  if (!flow || typeof flow.id !== 'string' || !flow.id || !['verified', 'partial', 'blocked', 'deferred'].includes(flow.result) || !Array.isArray(flow.actions) || !flow.actions.every(value => typeof value === 'string') || !Array.isArray(flow.artifacts) || !flow.artifacts.every(value => contained(runRoot, value)) || !Array.isArray(flow.observations) || !flow.observations.every(value => typeof value === 'string')) emit({ status: 'ignored', reason: 'handoff_flow_invalid', run_id: latest.run_id });
}
const requested = String(requestedScope || '').trim().toLowerCase();
const allFlows = handoff.flows;
const flows = requested ? allFlows.filter(flow => `${flow.id} ${handoff.exploration_scope} ${flow.actions.join(' ')}`.toLowerCase().includes(requested)) : allFlows;
if (!flows.length) emit({ status: 'ignored', reason: 'scope_mismatch', run_id: latest.run_id, requested_scope: requested || null });
const payload = { run_id: latest.run_id, exploration_scope: handoff.exploration_scope, accepted_flows: flows.map(flow => ({ id: flow.id, result: flow.result, actions: flow.actions, artifacts: flow.artifacts })), artifacts: [...new Set(flows.flatMap(flow => flow.artifacts))], recorded_at: handoff.captured_at || null, requested_scope: requested || null };
emit({ status: flows.length < allFlows.length ? 'partially_used' : 'used', ...payload });
NODE
}
