#!/bin/bash
set -euo pipefail

plugin_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
readers=(
  "$plugin_root/skills/test-suite-builder/scripts/inspect-exploration-handoff.sh"
  "$plugin_root/skills/dynamic-mocker/scripts/inspect-exploration-handoff.sh"
  "$plugin_root/skills/a11y-sentinel/scripts/inspect-exploration-handoff.sh"
  "$plugin_root/skills/visual-guard/scripts/inspect-exploration-handoff.sh"
)
fixture="$(mktemp -d "${TMPDIR:-/tmp}/handoff-contract.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT

make_fixture() {
  local case_name="$1"
  node - "$fixture" "$case_name" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [root, caseName] = process.argv.slice(2);
const target = path.join(root, 'target');
const runId = '20260905T000000Z-contract';
const runRoot = path.join(target, 'docs/testing/runs', runId);
fs.mkdirSync(path.join(runRoot, 'artifacts'), { recursive: true });
fs.writeFileSync(path.join(runRoot, 'artifacts/evidence.txt'), 'evidence');
const state = {
  skill: 'exploratory-testgen', status: caseName === 'nonterminal' ? 'running' : 'complete', run_id: runId,
  target_project: target, scope: { name: 'contract', flows: [] }
};
const flow = { id: 'login', result: 'verified', actions: ['login'], artifacts: ['artifacts/evidence.txt'], observations: ['Observed login'] };
const handoff = {
  schema_version: 1, producer: 'exploratory-testgen', run_id: runId, captured_at: '2026-09-05T00:00:00.000Z',
  target_project: target, exploration_scope: 'contract', source_status: 'verified', flows: [flow, { ...flow, id: 'mobile', actions: ['open mobile'] }]
};
state.scope.flows = [{ flow_id: 'login', action: 'login', result: 'verified', artifact: 'artifacts/evidence.txt' }];
fs.mkdirSync(path.dirname(path.join(target, 'docs/testing/latest.json')), { recursive: true });
fs.writeFileSync(path.join(target, 'docs/testing/latest.json'), JSON.stringify({ run_id: runId }, null, 2));
fs.writeFileSync(path.join(runRoot, 'state.json'), JSON.stringify(state, null, 2));
fs.writeFileSync(path.join(runRoot, 'handoff.json'), JSON.stringify(handoff, null, 2));
if (caseName === 'missing-latest') fs.rmSync(path.join(target, 'docs/testing/latest.json'));
if (caseName === 'missing-handoff') fs.rmSync(path.join(runRoot, 'handoff.json'));
if (caseName === 'state-target-mismatch') state.target_project = path.join(root, 'other');
if (caseName === 'handoff-target-mismatch') handoff.target_project = path.join(root, 'other');
if (caseName === 'run-mismatch') handoff.run_id = 'different-run';
if (caseName === 'bad-schema') handoff.schema_version = 2;
if (caseName === 'missing-artifact') handoff.flows[0].artifacts = ['artifacts/missing.txt'];
if (caseName === 'outside-artifact') handoff.flows[0].artifacts = ['../outside.txt'];
if (caseName === 'bad-flow') handoff.flows[0].observations = 'not-an-array';
if (caseName === 'corrupt-json') fs.writeFileSync(path.join(runRoot, 'handoff.json'), '{');
if (caseName !== 'missing-latest' && caseName !== 'missing-handoff' && caseName !== 'corrupt-json') {
  fs.writeFileSync(path.join(runRoot, 'state.json'), JSON.stringify(state, null, 2));
  fs.writeFileSync(path.join(runRoot, 'handoff.json'), JSON.stringify(handoff, null, 2));
}
NODE
}

run_case() {
  local case_name="$1" expected="$2" request_scope="${3:-contract}"
  make_fixture "$case_name"
  for reader in "${readers[@]}"; do
    local output exit_code actual
    set +e
    output="$(bash "$reader" "$fixture/target" "$request_scope")"
    exit_code=$?
    set -e
    actual="$(printf '%s' "$output" | node -e "let s='';process.stdin.on('data',d=>s+=d).on('end',()=>console.log(JSON.parse(s).status))")"
    [[ "$actual" == "$expected" && "$exit_code" -eq 0 ]] || { echo "FAIL $case_name $(basename "$(dirname "$reader")") status=$actual exit=$exit_code" >&2; exit 1; }
  done
  rm -rf "$fixture/target"
  echo "PASS $case_name -> $expected"
}

run_case valid used
run_case partial-scope partially_used mobile
run_case missing-latest not_found
run_case missing-handoff ignored
run_case nonterminal ignored
run_case state-target-mismatch ignored
run_case handoff-target-mismatch ignored
run_case run-mismatch ignored
run_case bad-schema ignored
run_case missing-artifact ignored
run_case outside-artifact ignored
run_case bad-flow ignored
run_case corrupt-json ignored
