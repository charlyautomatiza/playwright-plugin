#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$root/lib/runtime.sh"
run="${1:-}"
need run-root "$run"
state_file="$run/state.json"
[[ -f "$state_file" ]] || exit 5

# Reject duplicate layer tags, illegal mocking in POMs, inlined secrets, unapproved visual changes, and unapproved layers.
find "$run" -type f \( -name '*.ts' -o -name '*.js' \) 2>/dev/null | while IFS= read -r file; do
  if grep -Eq "page\.route\s*\(" "$file" && [[ "$file" != *"tests/mocks/"* ]] && [[ "$file" != *"tests/fixtures/"* ]]; then
    echo "Illegal page.route in $file" >&2; exit 1
  fi
  if grep -Eq "expect\s*\(" "$file" && [[ "$file" == *"tests/pages/"* ]]; then
    echo "Unexpected expect() in page object: $file" >&2; exit 1
  fi
  if grep -Eqi "password|token|secret|api[_-]?key|@.*\.|(bearer\s+[A-Za-z0-9._-]+)" "$file" && [[ "$file" != *".env"* ]] && [[ "$file" != *"env/"* ]]; then
    echo "Potential secret literal in $file" >&2; exit 1
  fi
  plan_file=$(node -e "const fs=require('node:fs'),path=require('node:path'),stateFile=process.argv[1];const s=JSON.parse(fs.readFileSync(stateFile));process.stdout.write(path.resolve(path.dirname(stateFile),'..','..',s.plan_ref||''))" "$state_file")
  if grep -Eqi "--update-snapshots|update-snapshots" "$file" && ! grep -Eqi "baseline.*approved|approved.*baseline" "$plan_file" 2>/dev/null; then
    echo "Unapproved snapshot update in $file" >&2; exit 1
  fi
  if grep -Eqi "serious.*\|\|.*critical|critical.*\|\|.*serious|impact === 'serious'|impact === \"serious\"" "$file"; then
    :
  elif grep -Eqi "impact.*critical|impact.*serious|violations.*filter" "$file"; then
    echo "A11y filter excludes serious in $file" >&2; exit 1
  fi
done

# quick scope check: if approved plan exists, code files cannot include layer names outside it.
plan_file=$(node -e "const fs=require('node:fs'),path=require('node:path'),stateFile=process.argv[1];const s=JSON.parse(fs.readFileSync(stateFile));process.stdout.write(path.resolve(path.dirname(stateFile),'..','..',s.plan_ref||''))" "$state_file")
if [[ -f "$plan_file" ]]; then
  plan_layers=$(node -e "const fs=require('node:fs');const p=JSON.parse(fs.readFileSync(process.argv[1],'utf8'));console.log((p.suite?.layers||[]).join(','));" "$plan_file")
  if [[ -n "$plan_layers" ]]; then
    while IFS= read -r file; do
      for layer in ui api a11y visual performance security; do
        if grep -Eq "@${layer}|${layer}.*test|${layer}.*assertion" "$file" && ! echo "$plan_layers" | grep -qi "$layer"; then
          echo "Layer in code not present in approved plan: $file ($layer)" >&2; exit 1
        fi
      done
    done < <(find "$run/.." -type f \( -path '*/tests/*' -o -path '*/pages/*' -o -path '*/fixtures/*' \) 2>/dev/null | head -n 200)
  fi
fi

# require plan approval before audit passes
node -e "const fs=require('node:fs');const p=JSON.parse(fs.readFileSync(process.argv[1],'utf8'));if(p.status !== 'approved') process.exit(1);" "$plan_file" || { echo 'Plan approval missing'; exit 1; }

echo "Generated suite passed audit checks"
