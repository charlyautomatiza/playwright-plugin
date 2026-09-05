#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$root/lib/runtime.sh"

plan_id="${2:-}"
target="${1:-}"
scope="${3:-suite}"
layers="${4:-[] }"
data_strategy="${5:-real-data}"

need target-project "$target"
need plan-id "$plan_id"
need requested-layers "$layers"
[[ -d "$target" ]] || exit 2
run=$(state init "$target" "$scope" docs/testing/suite-builder) || exit $?
state plan "$run" "$plan_id" "$scope" "$layers" "$data_strategy"
state status "$run" planned 'Await explicit user approval before writing suite files'
cat <<EOF
## Suite Plan
- Flow(s): $scope
- Layers proposed: ${layers}
- Layers excluded: none
- Data strategy: ${data_strategy}
- Files to create/modify: pending approval
- Open questions: none
EOF
