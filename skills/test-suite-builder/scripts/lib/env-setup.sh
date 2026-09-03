#!/bin/bash
# Checks required CLI tools are available. No state, no persistence — every run is independent.

check_tool() {
  if ! command -v "$1" &> /dev/null; then
    echo "ERROR: Required tool '$1' not found"
    return 1
  fi
  return 0
}
