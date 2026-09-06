#!/bin/bash
set -euo pipefail

# approve-exploration-plan.sh
# Approve a prepared exploration plan to proceed with execution
# Usage: approve-exploration-plan.sh <run-root> [approval-note]

run_root="${1:?Missing run root path}"
approval_note="${2:-User approved}"

# Ensure plan exists in the run state
state_file="$run_root/state.json"
if [ ! -f "$state_file" ]; then
  echo "ERROR: No state.json found at $run_root" >&2
  exit 2
fi

# Verify current state is 'planned'
current_state=$(jq -r '.state' "$state_file" 2>/dev/null || echo "missing")
if [ "$current_state" != "planned" ]; then
  echo "ERROR: Exploration is not in 'planned' state; current state: $current_state" >&2
  exit 3
fi

# Update plan state to approved
jq \
  --arg note "$approval_note" \
  --arg approved_at "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)" \
  '.approved = true | .approved_at = $approved_at | .approval_note = $note | .state = "approved"' \
  "$state_file" > "$state_file.tmp" && \
  mv "$state_file.tmp" "$state_file"

echo "Exploration plan approved at $run_root"
echo "Approval note: $approval_note"
echo ""
echo "Updated state:"
jq . "$state_file"
exit 0
