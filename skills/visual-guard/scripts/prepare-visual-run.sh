#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need target "${1:-}";need scope "${2:-}";need routes-json "${3:-}";need viewports-json "${4:-}";need baseline-policy "${5:-}";visual init "$1" "$2" "$3" "$4" "$5"