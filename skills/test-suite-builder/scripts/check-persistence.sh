#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
run="${1:-}"; need run-root "$run"
node - "$run" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const [run] = process.argv.slice(2);
const state = JSON.parse(fs.readFileSync(path.join(run, 'state.json'), 'utf8'));
const files = [...new Set(state.scope.coverage.flatMap(entry => entry.files))];
if (!files.length) process.exit(5);
const result = require('node:child_process').spawnSync('git', ['-C', state.target_project, 'status', '--porcelain', '--', ...files], { encoding: 'utf8' });
if (result.status !== 0 || !result.stdout.trim()) process.exit(1);
process.stdout.write(result.stdout);
NODE