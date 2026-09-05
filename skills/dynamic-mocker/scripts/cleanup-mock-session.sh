#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "${1:-}";need cleanup-proof "${2:-}";mock_state cleanup "$1" "$2"||exit 4;mock_state status "$1" verified 'Record handoff and mark complete'