#!/usr/bin/env bash
set -euo pipefail

MANIFEST="config/upstream-manifest.json"
WORKDIR="${RUNNER_TEMP:-/tmp}/super-brave-work"
mkdir -p "$WORKDIR"

BRAVE_BROWSER_URL=$(jq -r '.upstream.braveBrowser.repository' "$MANIFEST")
BRAVE_BROWSER_SHA=$(jq -r '.upstream.braveBrowser.commit' "$MANIFEST")
TERMUX_APP_URL=$(jq -r '.upstream.termuxApp.repository' "$MANIFEST")
TERMUX_APP_SHA=$(jq -r '.upstream.termuxApp.commit' "$MANIFEST")

echo "Cloning pinned brave-browser ($BRAVE_BROWSER_SHA)..."
git clone --filter=blob:none "$BRAVE_BROWSER_URL" "$WORKDIR/brave-browser"
git -C "$WORKDIR/brave-browser" checkout "$BRAVE_BROWSER_SHA"

echo "Cloning pinned termux-app ($TERMUX_APP_SHA)..."
git clone --filter=blob:none "$TERMUX_APP_URL" "$WORKDIR/termux-app"
git -C "$WORKDIR/termux-app" checkout "$TERMUX_APP_SHA"

echo "Downloading and verifying Termux aarch64 bootstrap..."
BOOTSTRAP_VER=$(jq -r '.upstream.termuxPackages.bootstrapVersion' "$MANIFEST")
EXPECTED_SHA=$(jq -r '.upstream.termuxPackages.bootstrapChecksumsSha256.aarch64' "$MANIFEST")
BOOTSTRAP_OUT="$WORKDIR/termux-app/app/src/main/cpp/bootstrap-aarch64.zip"
mkdir -p "$(dirname "$BOOTSTRAP_OUT")"
curl -fsSL "https://github.com/termux/termux-packages/releases/download/bootstrap-${BOOTSTRAP_VER//+/%2B}/bootstrap-aarch64.zip" -o "$BOOTSTRAP_OUT"
echo "${EXPECTED_SHA}  ${BOOTSTRAP_OUT}" | sha256sum -c -
