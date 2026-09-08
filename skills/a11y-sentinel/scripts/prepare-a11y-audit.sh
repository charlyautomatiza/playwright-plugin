#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need target "${1:-}";need scope "${2:-}";need routes-json "${3:-}";need rules-json "${4:-}";mode="${5:-axe-only}";[[ "$mode" == axe-only || "$mode" == full ]] || exit 5;a11y init "$1" "$2" "$3" "$4" "$mode"