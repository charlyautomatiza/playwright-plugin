#!/bin/bash
set -euo pipefail
run_root="${1:-}"; source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/run-state.sh"; require_value run-id "$run_root"
node - "$run_root" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(process.argv[2]);
const statePath = path.join(root, 'state.json');
const reportPath = path.join(root, 'report.md');
const state = JSON.parse(fs.readFileSync(statePath, 'utf8'));
const flows = Array.isArray(state.scope && state.scope.flows) ? state.scope.flows : [];
const allowedResults = new Set(['verified', 'blocked', 'deferred']);
const invalid = flows.filter(flow =>
	!flow || !allowedResults.has(flow.result) || typeof flow.flow_id !== 'string' ||
	typeof flow.artifact !== 'string' || !isContainedFile(flow.artifact)
);

function isContainedFile(relativePath) {
	const resolved = path.resolve(root, relativePath);
	return resolved.startsWith(`${root}${path.sep}`) && fs.existsSync(resolved);
}

function writeState(status, nextAction) {
	state.status = status;
	state.next_action = nextAction;
	state.updated_at = new Date().toISOString();
	fs.writeFileSync(statePath, `${JSON.stringify(state, null, 2)}\n`);
}

if (!flows.length || invalid.length) {
	writeState('failed', 'Record terminal flow results with current-run evidence');
	process.exit(1);
}

if (!fs.existsSync(reportPath)) {
	writeState('blocked', 'Write report.md with links to every recorded artifact');
	process.exit(2);
}

const report = fs.readFileSync(reportPath, 'utf8');
const reportRows = [...report.matchAll(/^\|\s*([^|]+)\s*\|\s*([^|]+)\s*\|\s*([^|]+)\s*\|\s*$/gm)]
	.map(match => ({ label: match[1].trim(), result: match[2].trim(), observation: match[3].trim() }))
	.filter(row => !/^flujo$/i.test(row.label) && !/^---/.test(row.label));
const normalize = value => String(value).toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
const aliases = {
	acceso: ['acceso', 'sesion', 'contador'],
	lectura: ['lectura', 'panel', 'notificacion'],
	marcado: ['marcado'],
	accesibilidad: ['teclado', 'movil', 'viewport', 'foco'],
	errores: ['error', '503', 'fallback']
};
const reportImages = [...report.matchAll(/!\[([^\]]*)\]\(([^)]+)\)/g)]
	.map(match => ({ alt: normalize(match[1]), artifact: match[2].split('#')[0] }))
	.filter(image => isContainedFile(image.artifact));
const resultFor = value => {
	const normalized = normalize(value);
	if (/\bpartial\b|\bparcial\b/i.test(normalized)) return 'partial';
	if (/\bblocked\b|\bbloqueado\b/i.test(normalized)) return 'blocked';
	if (/\bdeferred\b|\baplazado\b/i.test(normalized)) return 'deferred';
	return 'verified';
};
const findReportRow = flow => {
	const flowText = normalize(`${flow.flow_id} ${flow.action}`);
	const candidates = reportRows.map(row => {
		const rowText = normalize(`${row.label} ${row.observation}`);
		const tokens = (aliases[flow.flow_id.split('-')[0]] || flow.flow_id.split('-')).filter(token => rowText.includes(token));
		const actionTokens = flowText.split(/[^a-z0-9]+/).filter(token => token.length > 3 && rowText.includes(token));
		return { row, score: new Set([...tokens, ...actionTokens]).size };
	}).sort((left, right) => right.score - left.score);
	return candidates[0] && candidates[0].score > 0 ? candidates[0].row : null;
};
const findReportImages = flow => {
	const prefix = flow.flow_id.split('-')[0];
	const terms = aliases[prefix] || flow.flow_id.split('-');
	return reportImages.filter(image => terms.some(term => image.alt.includes(term))).map(image => image.artifact);
};

const grouped = new Map();
for (const flow of flows) {
	if (!grouped.has(flow.flow_id)) grouped.set(flow.flow_id, []);
	grouped.get(flow.flow_id).push(flow);
}
const handoffFlows = [...grouped.entries()].map(([id, entries]) => {
	const reportRow = findReportRow(entries[0]);
	const result = reportRow ? resultFor(reportRow.result) : entries.some(flow => flow.result === 'deferred') ? 'deferred' : entries.some(flow => flow.result === 'blocked') ? 'blocked' : 'verified';
	return {
		id,
		result,
		actions: [...new Set(entries.map(flow => flow.action))],
		artifacts: [...new Set([entries[0].artifact, ...findReportImages(entries[0])].filter(isContainedFile))],
		observations: reportRow ? [reportRow.observation] : []
	};
});
const sourceStatus = reportRows.some(row => resultFor(row.result) !== 'verified') ? 'partial' : 'verified';
const handoff = {
	schema_version: 1,
	producer: 'exploratory-testgen',
	run_id: state.run_id,
	captured_at: state.updated_at,
	target_project: path.resolve(state.target_project),
	exploration_scope: state.scope.name,
	source_status: sourceStatus,
	flows: handoffFlows
};
const handoffPath = path.join(root, 'handoff.json');
const temporaryPath = `${handoffPath}.tmp-${process.pid}`;
fs.writeFileSync(temporaryPath, `${JSON.stringify(handoff, null, 2)}\n`);
const parsedHandoff = JSON.parse(fs.readFileSync(temporaryPath, 'utf8'));
if (parsedHandoff.run_id !== state.run_id || !parsedHandoff.flows.length || parsedHandoff.flows.some(flow =>
	!flow.id || !['verified', 'partial', 'blocked', 'deferred'].includes(flow.result) ||
	!Array.isArray(flow.actions) || !Array.isArray(flow.artifacts) || !Array.isArray(flow.observations) ||
	flow.artifacts.some(artifact => !isContainedFile(artifact))
)) {
	fs.unlinkSync(temporaryPath);
	writeState('failed', 'Repair generated handoff contract before delivery');
	process.exit(1);
}
fs.renameSync(temporaryPath, handoffPath);
state.status = 'verified';
state.cleanup.status = 'complete';
state.next_action = 'Handoff recorded and available as secondary evidence';
state.updated_at = new Date().toISOString();
fs.writeFileSync(statePath, `${JSON.stringify(state, null, 2)}\n`);
NODE
result=$(node -e "const h=require('$run_root/handoff.json');process.stdout.write(h.source_status)")
"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/complete-plan.sh" "$run_root" "$result" "runs/${run_root##*/}/handoff.json"