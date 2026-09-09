#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "${1:-}";need cleanup-proof "${2:-}";mock_state cleanup "$1" "$2"||exit 4;mock_state status "$1" verified 'Record handoff and mark complete'
node - "$1" "$2" <<'NODE'
const fs=require('node:fs'),path=require('node:path');const [run,proof]=process.argv.slice(2);const state=JSON.parse(fs.readFileSync(path.join(run,'state.json')));const file=path.resolve(run,'..','..',state.plan_ref);if(!fs.existsSync(file))process.exit(4);const plan=JSON.parse(fs.readFileSync(file));plan.mocking.cleanup_contract.evidence=proof;plan.mocking.cleanup_contract.status='complete';fs.writeFileSync(file,JSON.stringify(plan,null,2));fs.appendFileSync(path.join(path.dirname(file),plan.document||'plan.md'),`\n- Cleanup evidence: ${proof}\n`);
NODE
printf '%s\n' "execution_mode=$(node -e "const s=require('$1/state.json');process.stdout.write(s.execution_mode||'manual')")" "cleanup=verified"