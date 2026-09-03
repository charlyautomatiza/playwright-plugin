#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";a11y status "$run" failed 'Inspect dependency, route, fixture, configuration, or scanner log then rerun';echo execution_error