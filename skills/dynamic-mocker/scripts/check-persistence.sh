#!/bin/bash
set -euo pipefail
run="${1:-}"; files_json="${2:-[]}"
[[ -n "$run" && -f "$run/state.json" ]] || exit 5
node - "$run" "$files_json" <<'NODE'
const fs = require('node:fs');
const { spawnSync } = require('node:child_process');
const path = require('node:path');
const [run, raw] = process.argv.slice(2);
const state = JSON.parse(fs.readFileSync(path.join(run, 'state.json'), 'utf8'));
const files = JSON.parse(raw);
if (!Array.isArray(files) || !files.length) process.exit(5);
const result = spawnSync('git', ['-C', state.target_project, 'status', '--porcelain', '--', ...files], { encoding: 'utf8' });
if (result.status !== 0 || !result.stdout.trim()) process.exit(1);
process.stdout.write(result.stdout);
NODE