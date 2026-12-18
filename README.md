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
