#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${RUNNER_TEMP:-/tmp}/super-brave-work"
cd "$WORKDIR/brave-browser"

echo "Initializing Chromium + brave-core Android checkout in cloud..."
pnpm install --frozen-lockfile
pnpm run init -- --target_os=android --target_arch=arm64

echo "Installing Chromium Android build dependencies..."
./src/build/install-build-deps.sh --android --no-prompt
