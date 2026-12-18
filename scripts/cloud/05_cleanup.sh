#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${RUNNER_TEMP:-/tmp}/super-brave-work"
echo "Cleaning temporary cloud build directories and caches..."
rm -rf "$WORKDIR" "${HOME}/.cache/pnpm" "${HOME}/.gradle/caches" || true
df -h .
