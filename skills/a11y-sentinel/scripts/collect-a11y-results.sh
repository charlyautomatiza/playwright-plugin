#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "${1:-}";need findings-json "${2:-}";node -e 'const x=JSON.parse(process.argv[1]);if(!Array.isArray(x)||x.some(v=>!v.route||!v.rule||!v.impact||!v.target))process.exit(5)' "$2";a11y results "$1" "$2"