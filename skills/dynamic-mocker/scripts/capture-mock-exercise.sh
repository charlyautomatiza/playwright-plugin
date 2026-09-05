#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh"; need run-root "${1:-}";need request-evidence "${2:-}";need ui-evidence "${3:-}";mock_state exercise "$1" "$2" "$3"