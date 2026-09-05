#!/bin/bash
set -euo pipefail
TARGET="${1:-}"
SCOPE="${2:-}"
if [[ -z "$TARGET" || ! -d "$TARGET" ]]; then
  echo '{"status":"invalid_usage","reason":"missing_or_invalid_target"}'
  exit 5
fi
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/inspect-handoff.sh"
inspect_handoff "$TARGET" "$SCOPE"
