#!/bin/bash
set -euo pipefail

skills_root="${1:-}"
peer_skill="${2:-}"
[[ -n "$skills_root" && -n "$peer_skill" ]] || exit 2
[[ "$peer_skill" != */* && "$peer_skill" != .* ]] || exit 5

peer_file="$skills_root/$peer_skill/SKILL.md"
if [[ -f "$peer_file" ]]; then
  printf '%s\n' "$peer_file"
fi