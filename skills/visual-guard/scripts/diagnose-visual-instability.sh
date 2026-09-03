#!/bin/bash
set -euo pipefail
run="${1:-}";source "$(cd "$(dirname "${BASH_SOURCE[0]}")"&&pwd)/lib/runtime.sh";need run-root "$run";visual status "$run" failed 'Inspect readiness, animation, font, viewport, artifact, or runner evidence; stabilize then rerun the recorded selection';echo execution_error