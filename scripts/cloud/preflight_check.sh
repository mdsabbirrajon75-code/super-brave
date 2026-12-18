#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="config/integration-config.json"
MANIFEST_FILE="config/upstream-manifest.json"

echo "=== Super Brave Cloud Runner Preflight Check ==="

CPU_CORES=$(nproc)
RAM_MB=$(free -m | awk '/^Mem:/ {print $2}')
RAM_GB=$((RAM_MB / 1024))
FREE_DISK_GB=$(df -BG --output=avail . | tail -n 1 | tr -dc '0-9')

MIN_DISK_GB=$(jq -r '.cloudPreflightThresholds.minFreeDiskGb' "$CONFIG_FILE")
MIN_RAM_GB=$(jq -r '.cloudPreflightThresholds.minRamGb' "$CONFIG_FILE")
MIN_CPUS=$(jq -r '.cloudPreflightThresholds.minCpuCores' "$CONFIG_FILE")

echo "Detected CPU cores : ${CPU_CORES} (required >= ${MIN_CPUS})"
echo "Detected RAM       : ${RAM_GB} GB / ${RAM_MB} MB (required >= ${MIN_RAM_GB} GB)"
echo "Detected Free Disk : ${FREE_DISK_GB} GB (required >= ${MIN_DISK_GB} GB)"

echo "Validating configuration manifests..."
jq empty "$CONFIG_FILE"
jq empty "$MANIFEST_FILE"

echo "Validating cloud script syntax..."
for f in scripts/cloud/*.sh; do
  bash -n "$f"
done

FEASIBLE="true"
REASONS=()

if [ "$FREE_DISK_GB" -lt "$MIN_DISK_GB" ]; then
  FEASIBLE="false"
  REASONS+=("Free disk ${FREE_DISK_GB} GB is below required ${MIN_DISK_GB} GB for Chromium + Brave + Termux checkout/build.")
fi

if [ "$RAM_GB" -lt "$MIN_RAM_GB" ]; then
  FEASIBLE="false"
  REASONS+=("RAM ${RAM_GB} GB is below recommended ${MIN_RAM_GB} GB for Chromium LLD linking + Android lint (-Xmx10G).")
fi

if [ "$CPU_CORES" -lt "$MIN_CPUS" ]; then
  FEASIBLE="false"
  REASONS+=("CPU cores ${CPU_CORES} is below minimum ${MIN_CPUS} vCPUs for practical Chromium compilation within CI time limits.")
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "feasible=${FEASIBLE}" >> "$GITHUB_OUTPUT"
  echo "cpu_cores=${CPU_CORES}" >> "$GITHUB_OUTPUT"
  echo "ram_gb=${RAM_GB}" >> "$GITHUB_OUTPUT"
  echo "free_disk_gb=${FREE_DISK_GB}" >> "$GITHUB_OUTPUT"
fi

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "## Super Brave Cloud Preflight Resource Report"
    echo ""
    echo "| Metric | Detected on Runner | Required for Full Build | Status |"
    echo "| :--- | :--- | :--- | :--- |"
    echo "| **CPU Cores** | ${CPU_CORES} vCPUs | >= ${MIN_CPUS} vCPUs | $([ "$CPU_CORES" -ge "$MIN_CPUS" ] && echo PASS || echo INSUFFICIENT) |"
    echo "| **System RAM** | ${RAM_GB} GB (${RAM_MB} MB) | >= ${MIN_RAM_GB} GB | $([ "$RAM_GB" -ge "$MIN_RAM_GB" ] && echo PASS || echo INSUFFICIENT) |"
    echo "| **Free SSD** | ${FREE_DISK_GB} GB | >= ${MIN_DISK_GB} GB | $([ "$FREE_DISK_GB" -ge "$MIN_DISK_GB" ] && echo PASS || echo INSUFFICIENT) |"
    echo ""
    echo "**Full Chromium+Brave+Termux Build Feasible on This Runner:** \`${FEASIBLE}\`"
    if [ "${#REASONS[@]}" -gt 0 ]; then
      echo ""
      echo "### Resource Gate Triggered (Heavy Build Skipped)"
      for r in "${REASONS[@]}"; do
        echo "- ${r}"
      done
    fi
  } >> "$GITHUB_STEP_SUMMARY"
fi

if [ "$FEASIBLE" != "true" ]; then
  echo "PREFLIGHT GATE: Runner resources are insufficient for full Chromium/Brave compilation."
  echo "Aborting before downloading large upstream sources, per Free-First policy."
fi
