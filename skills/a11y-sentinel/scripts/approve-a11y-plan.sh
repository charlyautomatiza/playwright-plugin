#!/bin/bash
set -euo pipefail

# approve-a11y-plan.sh
# Approve a prepared accessibility audit plan to proceed with execution
# Usage: approve-a11y-plan.sh <run-root> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

# Ensure plan exists
if [ ! -f "$run_root/plan.json" ]; then
  echo "ERROR: No plan.json found at $run_root" >&2
  exit 2
fi

# Verify current state is 'planned'
current_state=$(jq -r '.state' "$run_root/plan.json" 2>/dev/null || echo "missing")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: A11y audit is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

# Update plan state to approved
jq \
  --arg note "$approval_note" \
  --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" \
  '.approved = true | .approved_at = $approved_at | .approval_note = $note | .state = "approved"' \
  "$run_root/plan.json" > "$run_root/plan.json.tmp" && \
  mv "$run_root/plan.json.tmp" "$run_root/plan.json"

echo "Accessibility audit plan approved at $run_root"
echo "Approval note: $approval_note"
echo ""
echo "Updated plan:"
jq . "$run_root/plan.json"
exit 0
