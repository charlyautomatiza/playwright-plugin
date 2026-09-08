#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$root/lib/runtime.sh"
run="${1:-}"
need run-root "$run"

target=$(node -e "console.log(require(process.argv[1]+'/state.json').target_project)" "$run")
node - "$target" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');

const target = process.argv[2];
const files = [];
const spanishTokens = /\b(derivaci[oó]n|derivaciones|inicio|iniciar|correo|contrase[nñ]a|accesibilidad|p[aá]gina|formulario|nueva|tiene|sin|violaciones|cr[ií]ticas|bot[oó]n|guardar|cancelar)\b/iu;

function walk(directory) {
	if (!fs.existsSync(directory)) return;
	for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
		const file = path.join(directory, entry.name);
		if (entry.isDirectory()) walk(file);
		else if (/\.(spec|test)\.[cm]?[jt]s$/.test(entry.name)) files.push(file);
	}
}
walk(path.join(target, 'tests'));

for (const file of files) {
	const source = fs.readFileSync(file, 'utf8');
	const relative = path.relative(target, file);
	const titles = [...source.matchAll(/(?:test|describe)\s*\(\s*(['"`])([\s\S]*?)\1/g)];
	if (spanishTokens.test(path.basename(file)) || titles.some(match => spanishTokens.test(match[2]))) {
		console.error(`Non-English spec filename or title: ${relative}`);
		process.exit(1);
	}
	if (/docs\/a11y\/(?:runs|plans)\/\d{8}-/.test(source)) {
		console.error(`Run-specific a11y path hardcoded in: ${relative}`);
		process.exit(1);
	}
	if (/\.fill\(\s*['"`][^'"`]+['"`]\s*\)/.test(source) && /(?:email|correo|password|contrase|token)/iu.test(source)) {
		console.error(`Credential literal in spec: ${relative}`);
		process.exit(1);
	}
	if (/body\s*:\s*JSON\.stringify\s*\(\s*\{[^{}]*\w+\s*:[^{}]*,\s*\w+\s*:/s.test(source)) {
		console.error(`Non-trivial mock payload inline in spec: ${relative}`);
		process.exit(1);
	}
}
NODE

script=$(node -e "const s=require(process.argv[1]+'/package.json').scripts||{};console.log(s.lint?'lint':s.typecheck?'typecheck':'')" "$target") || exit 2
[[ -n "$script" ]] || exit 2
(cd "$target"&&npm run "$script") >"$run/commands/quality.log" 2>&1||{ a11y status "$run" failed 'Fix accessibility test quality failure';exit 1; }