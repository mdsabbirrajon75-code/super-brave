# Contributing to Super Brave

Super Brave aims to combine the genuine Brave Browser and genuine Termux runtime in one Android app. Heavy compilation belongs in cloud CI, not contributors' personal computers.

## Before changing code
1. Read `README.md`, `ARCHITECTURE.md`, `docs/CUSTOM_TERMUX_RUNTIME_PLAN.md` and `docs/AUTOMATED_BUILD_AND_UPSTREAM_UPDATE.md`.
2. Check `DEVELOPMENT_STATUS.md` and `UPSTREAM_VERSIONS.md`; planned features are not necessarily implemented.
3. Keep upstream revisions pinned in `config/upstream-manifest.json`; do not use floating `latest` downloads.
4. Keep application ID `com.superbrave.app` unless a maintainer approves migration.
5. Preserve Brave's target SDK and security posture. Do not lower target SDK to bypass executable restrictions without security review.
6. Do not assume official `com.termux` binary packages work with Super Brave's custom identity/prefix.

## Build environment
- Use GitHub Actions cloud runners for Brave/Chromium compilation and packaging.
- Do not require local Chromium compilation or local Android SDK/NDK installation.
- Keep acquisition, preparation, integration and build in one runner workspace, or transfer checksum-verified artifacts.
- Run preflight before large downloads. Stop if minimum resources are unavailable.
- Do not introduce paid runners/services without explicit maintainer approval.

## Pull requests
- Explain upstream commits and changed files.
- Document Android manifest, providers, JNI, native binary, package path and process-boundary impacts.
- Add/update tests and documentation; verify shell syntax, JSON, workflow syntax and checksums.
- Never claim a build passed without a real APK and supporting logs.
- Never commit credentials, signing keys, keystores or local build outputs.

## Release policy
A release requires a successful cloud build, acceptance tests, APK structural/signature checks, checksum generation and explicit approval. Preflight success is not APK build success. Never publish placeholder or unverified APKs.

## Current limitation
As of 2026-12-18, integration and packaging are not implemented; this repository cannot yet produce a verified APK. Contributions completing those stages and tests are welcome.
