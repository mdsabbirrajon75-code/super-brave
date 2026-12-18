# Custom Termux Runtime Plan

## Identity

- Android application ID: `com.superbrave.app`
- Runtime prefix target: `/data/data/com.superbrave.app/files/usr`
- Runtime home target: `/data/data/com.superbrave.app/files/home`
- Initial ABI: `arm64-v8a`
- Bootstrap variant target: `apt-android-7`
- Official `com.termux` prebuilt packages are NOT assumed compatible. Rebuild packages against the custom prefix and verify their ELF interpreter, RPATH/RUNPATH, scripts, service paths, and package metadata.

## Architecture constraints

1. Keep Brave/Chromium's application target SDK. Do not lower target SDK merely to bypass Android executable restrictions.
2. Treat `system_linker_exec` as an experimental compatibility path, not a proven fix. Verify dynamic ELF binaries, shebang scripts, APT post-install hooks, Python, Git, and child processes on Android 10+ and the target Android release.
3. Preserve Termux Java package namespaces where upstream JNI bindings require them; Android application ID and Java package namespace are separate concepts. Audit all manifest authorities, provider authorities, BuildConfig references, intent actions, file-provider paths, and hard-coded `/data/data/com.termux` paths.
4. Initialize Termux only in the Chromium browser process. Never initialize it in Renderer, GPU, Utility, or isolated child processes.
5. Keep Termux HOME/PREFIX private to the app. Do not expose a JavaScript bridge from browser web content to Termux services.

## Required implementation and acceptance tests

- Build a custom bootstrap from the pinned `termux-packages` source using the custom app package/prefix configuration.
- Build a minimal custom package repository; verify package metadata and every installed file path.
- Verify shell startup, interactive sessions, process lifecycle, `apt update`, `apt install`, Python, Git, dynamic linking, executable scripts, and background jobs.
- Verify Brave menu placement and launching Termux without losing browser tabs.
- Verify Android manifest merger, minSdk, targetSdk, ABI splits, JNI packaging, signing, install, upgrade, and coexistence with the official Termux app.
- Publish only after the full acceptance suite passes and an APK artifact is produced and checksummed.

## Cloud workflow requirement

GitHub Actions jobs use separate virtual machines. Any job that needs upstream source trees must either run in the same job as acquisition or download an explicitly uploaded artifact. The current multi-job source-acquisition/preparation flow does not share its workspace and must be corrected before a full build can work.

## Current status

This document is an implementation contract, not evidence that the runtime has been integrated or tested. No APK is currently verified. Standard free GitHub-hosted runner resources previously measured in this repository did not meet the configured full-build gate. Do not bypass that gate or use paid runners without explicit approval.