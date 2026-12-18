# Automated Build & Upstream Update Policy

## Goal
Super Brave is intended to build in GitHub Actions cloud runners. A contributor should only need to fork the repository and dispatch the workflow; Android SDK/NDK, Java, Node/pnpm, Chromium tooling, Termux bootstrap inputs, compilation and packaging should be prepared by CI, not installed on a personal laptop. This is the target design, not a claim that the current pipeline is complete.

## Intended automated stages
1. Preflight validates configuration, immutable source pins, workflow permissions, runner capacity and required secrets before large downloads.
2. Provision installs/caches exact toolchain versions required by the pinned upstream revisions.
3. Acquire fetches Brave, brave-core/Chromium, termux-app and termux-packages at immutable commits/tags; all downloaded archives and bootstrap packages are checksum-verified.
4. Prepare initializes the Android Chromium checkout using upstream-supported scripts.
5. Integrate applies maintained Super Brave patches, adds the Termux menu entry and packages a real custom-prefix Termux runtime. Validate manifest, providers, JNI, ABI and process boundaries.
6. Build compiles in cloud. Source acquisition, preparation, integration and build must share one workspace or transfer explicit checksum-verified artifacts.
7. Test runs static checks, unit/instrumentation tests, APK/manifest checks, signature checks and Android runtime acceptance tests.
8. Upload APK, SHA-256 checksum, source manifest and provenance only after all required tests pass.
9. Publish a GitHub Release only through an explicit action using that exact verified artifact.

## Upstream update automation
- Maintain a lock manifest of repository URLs, exact commits/tags, toolchain versions, bootstrap versions, checksums and compatibility metadata.
- A scheduled updater may detect new upstream releases, but must open a pull request; it must not silently replace pins on the default branch.
- The PR must update checksums, include compatibility/security/license reports and run the complete build/test matrix.
- Promote an update only after all required checks pass and maintainer approval is satisfied. Never download floating `latest` binaries at build time.
- If an update fails or is incompatible, retain last-known-good pins and report the blocker.
- Review automation periodically. GitHub Actions, runner images, upstream projects and Android policy change; no workflow can be guaranteed to work unchanged for five years without maintenance.

## Reproducibility and security
- Pin third-party Actions to reviewed immutable commit SHAs before production release.
- Key caches by OS, architecture, toolchain versions and upstream commits. Cache only reproducible dependencies, never credentials, signing keys or unverified executables.
- Cache misses must use deterministic downloads and checksum verification.
- Keep signing secrets only in GitHub Actions Secrets/protected environments. Never commit keystores, passwords, tokens or private keys.
- Release jobs use minimum permissions and require a verified build artifact.

## Resource and cost policy
- Prefer free GitHub-hosted runners when they meet documented requirements. Preflight stops before huge downloads if capacity is insufficient.
- A future force option may bypass only a soft resource threshold after explicit manual confirmation; it must never bypass configuration, integrity, security, timeout, test or release gates.
- Do not enable paid runners, cloud VMs, external build services or billing without repository-owner approval.
- No local Brave/Chromium compilation is required.

## Verified status (2026-12-18)
The tested standard runner had 4 CPU cores, about 15 GB RAM and about 86 GB free disk, below the configured 8 CPU / 32 GB RAM / 220 GB disk thresholds. CI stopped before large source downloads. Integration and APK packaging scripts remain stubs; no Super Brave APK has been built or verified. Custom Termux runtime execution remains experimental and needs implementation and Android-device validation.

## Definition of done
A clean fork must be able to dispatch CI without manual tool installation; CI provisions the toolchain, acquires verified pinned sources, builds the integrated APK, passes acceptance tests, generates checksums/provenance and uploads a usable artifact. A separate explicit action may publish it. A green preflight alone is not a successful app build.
