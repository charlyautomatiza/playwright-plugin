#!/bin/bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh"; run="${1:-}"; request="${2:-}"; ui="${3:-}"; need run-root "$run"; need request-evidence "$request"; need ui-evidence "$ui"; node - "$run" "$request" "$ui" <<'NODE'
const path = require('node:path');
for (const value of process.argv.slice(3)) {
	if (value.includes('undefined') || path.resolve(value).includes(`${path.sep}undefined${path.sep}`)) process.exit(5);
}
NODE
mock_state exercise "$run" "$request" "$ui"