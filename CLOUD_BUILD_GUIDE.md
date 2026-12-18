# Cloud-Only Build Guide (Free-First Policy)

## Local Laptop Protection
All Chromium, Brave, NDK, and Gradle builds are prohibited locally. The local machine manages only documentation, JSON manifests, lightweight Java hooks, and GitHub Actions YAML.

## Modular CI Pipeline (`.github/workflows/super-brave-ci.yml`)
1. **`preflight` (`scripts/cloud/preflight_check.sh`):** Checks CPU cores, RAM, and free SSD on `ubuntu-latest` against `config/integration-config.json` (`>= 220 GB` free SSD, `>= 32 GB` RAM, `>= 8` vCPUs). If insufficient, `feasible=false` aborts downstream heavy stages cleanly.
2. **`acquire-sources` (`01_acquire_sources.sh`):** Clones pinned upstream SHAs and verifies Termux `bootstrap-aarch64.zip` SHA-256.
3. **`prepare-dependencies` (`02_prepare_deps.sh`):** Runs `pnpm run init` and Chromium's `install-build-deps.sh --android`.
4. **`integrate-and-build` (`03_integrate_modules.sh`, `04_build_and_package.sh`):** Applies integration hooks, compiles Termux AARs + Brave APK, and signs via GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
5. **`package-and-release`:** Publishes verified APK to GitHub Releases only if compilation succeeds.
6. **`cleanup` (`05_cleanup.sh`):** Runs `if: always()` to remove temporary sources and caches.

## Free Runner Limitations & Legitimate Free Alternatives
- **GitHub Free `ubuntu-latest`:** Provides ~14 GB SSD and 4 vCPUs / 16 GB RAM (public repos) or 2 vCPUs / 8 GB RAM (private repos), which cannot hold the ~150 GB Chromium + Brave Android checkout/output tree.
- **Legitimate Free/Zero-Cost Alternatives to Evaluate:**
  1. **Oracle Cloud Infrastructure (OCI) Always Free Ampere A1 VM** (up to 4 ARM64 OCPUs, 24 GB RAM, 200 GB boot volume — note: Chromium Android builds officially target Linux x86_64 hosts, so x86_64 host tooling compatibility must be checked).
  2. **Self-Hosted GitHub Actions Runner on Existing User/University/Research x86_64 Linux Hardware** (with ≥220 GB SSD and ≥32 GB RAM) registered to this repo at zero GitHub billing cost.
  3. **Prebuilt Engine Split:** If a temporary free-tier/grant x86_64 VM builds `brave-core` AARs/native `.so` artifacts once, subsequent Termux + menu integration builds can run inside standard free `ubuntu-latest` runners (under 14 GB disk).
