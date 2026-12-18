# Super Brave (Cloud-Only Integration Project)

Super Brave aims to integrate the genuine **Brave Browser** (`brave-core` + Chromium) and the genuine **Termux** terminal and Linux environment (`termux-app` + `termux-packages`) into a single Android APK, with **all source acquisition, compilation, and packaging executed strictly in cloud CI runners** so lightweight development laptops remain untouched.

## Current Status
- **Stage:** Phase 1 Feasibility Audit & Lightweight Cloud CI Scaffolding Complete (No APK built yet).
- **Local Footprint:** Contains only lightweight configuration, integration contracts, cloud scripts, GitHub Actions workflows, and documentation.

## Repository Layout
- `config/`: Pinned upstream commits (`upstream-manifest.json`) and cloud/SDK thresholds (`integration-config.json`).
- `modules/`: Lightweight Java integration contracts (`module-api`, `module-manager`, `brave/menu`, `termux/integration`).
- `scripts/cloud/`: Modular cloud build & preflight scripts (`preflight_check.sh`, `01_acquire_sources.sh` .. `05_cleanup.sh`).
- `.github/workflows/super-brave-ci.yml`: Modular CI pipeline with a mandatory **Free-First Resource Preflight Gate**.

See [DEVELOPMENT_STATUS.md](DEVELOPMENT_STATUS.md) and [CLOUD_BUILD_GUIDE.md](CLOUD_BUILD_GUIDE.md) for verified capabilities, runner measurements, and remaining technical blockers.
### Automated Build & Maintenance

The project is designed for cloud-only builds. Contributors should need only a GitHub account and a workflow dispatch; the workflow is responsible for provisioning the pinned toolchain, acquiring upstream sources, verifying checksums, integrating the modules, running tests, and uploading an APK only after all release gates pass.

- Read [Automated Build & Upstream Update Policy](docs/AUTOMATED_BUILD_AND_UPSTREAM_UPDATE.md).
- Read [Contributing Guide](CONTRIBUTING.md) before opening a pull request.
- Build and release are separate actions. A release is never published from an unverified or missing APK.
- Upstream updates are proposed and tested as versioned changes; the workflow must not silently consume arbitrary latest packages.
- No local Brave/Chromium compilation is required or supported for this project.

**Important:** The automated pipeline is not yet a completed APK builder. The Brave/Termux integration and packaging scripts remain implementation blockers. Current CI scaffolding validates configuration and runner capacity; it does not yet produce an APK.

## Google Colab cloud-build launcher

A Colab launcher is provided at [`colab/Super_Brave_Colab_Launcher.py`](colab/Super_Brave_Colab_Launcher.py). Open the raw Python file, copy its contents into one Google Colab code cell, and run it. It requests a GitHub token privately with `getpass`; use a fine-scoped token with repository access and Actions workflow permission. Do not paste tokens into source code or commit them.

The launcher checks the integration/build scripts before dispatching the GitHub Actions workflow, waits for the cloud run, and downloads the verified APK artifact if one is produced. The build itself runs on the repository's configured GitHub Actions runner, not on the user's laptop and not on Colab's CPU. It does not publish a GitHub Release automatically.

**Current limitation:** the Brave + Termux integration and APK build scripts are not implemented yet. The launcher deliberately stops before dispatch while those scripts contain placeholder/blocked code. Even after implementation, the current workflow resource gate requires at least 8 CPU cores, 32 GB RAM, and 220 GB free disk; the standard GitHub-hosted runner tested so far does not meet those requirements. No APK currently exists. Do not treat a successful preflight as a successful APK build.