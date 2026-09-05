#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$root/lib/runtime.sh"
run="${1:-}"
approval_record="${2:-}"
need run-root "$run"
if [[ -n "$approval_record" ]]; then
  state approve "$run" "$approval_record"
else
  state approve "$run" '{"approved_by":"user","approved_at":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"}'
fi
state status "$run" approved 'Plan approved; suite generation may proceed'
