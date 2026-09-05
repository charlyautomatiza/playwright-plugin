#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$root/lib/runtime.sh"
run="${1:-}"; layer="${2:-}"; files="${3:-}"; coverage="${4:-}"; selection="${5:-}"
need run-root "$run"; need layer "$layer"; need files-json "$files"; need coverage-json "$coverage"; need selection "$selection"
node - "$run" "$files" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [r,raw]=process.argv.slice(2),s=JSON.parse(fs.readFileSync(path.join(r,'state.json')));for(const f of JSON.parse(raw)){const p=path.resolve(s.target_project,f);if(!p.startsWith(s.target_project+path.sep)||!fs.existsSync(p))process.exit(1)}
NODE
state change "$run" "$layer" "$files" "$coverage" "$selection"