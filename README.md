# Super Brave

**A cloud-first Android project combining the genuine Brave browser with a genuine Termux terminal environment.**

Super Brave is intended to deliver one Android application in which Brave remains the primary browser and a Termux entry is available from Brave's application menu. The terminal must be a real Termux-derived runtime—not a WebView imitation, mock shell, or remote terminal screen. The long-term goal is to preserve a usable local shell, sessions, APT, Python, Git, and the supported Termux package ecosystem, subject to the compatibility and security work described below.

> **Project status — 18 December 2026:** The repository contains feasibility research, pinned upstream references, integration planning, cloud workflow scaffolding, and a Colab-based workflow launcher. A complete Brave–Termux integration has **not** been implemented. No verified Super Brave APK has been built or tested. Build scripts that are still placeholders must not be treated as working build steps.

## 1. Project objectives

- Use the genuine Brave/Chromium Android browser as the primary application experience.
- Add a clearly labelled **Termux** item to Brave's three-dot menu, immediately below Settings, where the upstream menu structure permits it.
- Launch a genuine, integrated Termux-derived environment with its own terminal UI and runtime.
- Preserve the normal browser experience and avoid exposing terminal capabilities to web pages.
- Keep the project reproducible, auditable, modular, and maintainable across upstream updates.
- Perform source acquisition, dependency preparation, integration, compilation, testing, signing, and packaging on cloud compute. A contributor's personal laptop must not be required to compile Chromium.
- Allow contributors to use the cloud provider and workflow interface that suit them, provided the runner meets the documented technical, security, and artifact requirements.

## 2. What this project is—and is not

Super Brave is an Android source-integration and build project. It is not a browser theme, a website that imitates a terminal, or a launcher that simply opens the separately installed `com.termux` app. The intended deliverable is one installable Android APK with the browser and terminal components integrated under the chosen application identity.

A cloud launcher and a cloud build runner are different things. A launcher submits a build request, monitors it, and retrieves its output. The actual compilation must run on a compatible Linux cloud worker with sufficient CPU, RAM, disk, network access, and execution time. Google Colab, Kaggle, or another notebook can act as a controller; it only acts as the build runner if its allocated runtime is deliberately used for the complete build and satisfies every requirement. A notebook session is not automatically a durable or suitable Chromium build service.

## 3. Current repository status

| Area | Status |
|---|---|
| Upstream source/version manifest | Pinned references are present; updates require review |
| Integration configuration | Initial app ID, package paths, ABI and compatibility policy recorded |
| Brave menu integration | Source location identified; production patch and click handling remain pending |
| Termux runtime integration | Architecture documented; application/lifecycle/native integration remains pending |
| Custom Termux package/bootstrap ecosystem | Rebuild and compatibility work remains pending |
| Cloud preflight | Initial GitHub Actions preflight exists; it is not proof that a build can complete |
| Integration script (`03_integrate_modules.sh`) | Not yet a verified implementation |
| Build/package script (`04_build_and_package.sh`) | Not yet a verified implementation |
| APK build and device tests | Not completed; no verified APK exists |
| Colab launcher | Controller script exists; it stops safely while required scripts are incomplete |
| Other cloud-provider adapters | Design requirements are documented here; adapters are not yet implemented or certified |

A green preflight or a successful workflow run that only executes preflight checks is **not** an APK build. A build is successful only when the APK is produced, passes the verification gates, is uploaded as an artifact, and can be independently downloaded and checked.

## 4. Architecture

The intended build pipeline is provider-neutral and divided into these stages:

1. **Request and validation:** accept a pinned source manifest, build variant, ABI, version, and release intent. Reject unreviewed source refs and invalid configuration.
2. **Runner preflight:** identify OS/architecture, CPU count, available RAM, free disk, available time, network access, required tools, and cache/artifact capacity. Fail early with a readable reason if any mandatory requirement is unmet.
3. **Source acquisition:** fetch only the pinned Brave browser, Brave Core/Chromium, Termux app, Termux packages, and required dependencies. Verify commit IDs, archive hashes, signatures where available, and manifest consistency.
4. **Dependency preparation:** provision the exact Java, Android SDK/NDK, Node/pnpm, Python, GN/Ninja, compiler, and other versions required by the pinned upstream revisions. Do not guess versions or silently use latest releases.
5. **Integration:** apply reviewed patches, register Java/Kotlin/native/resource/build files, merge Android manifest components, set the custom package identity, and prepare the custom Termux prefix/bootstrap/package metadata.
6. **Build:** compile the browser and terminal integration for the explicitly selected Android ABI and build variant. Build steps must run in the same workspace or exchange explicit, checksum-verified artifacts between jobs.
7. **Verification:** run static checks, build-system checks, unit/instrumentation tests where available, manifest/package inspection, APK signature verification, ABI checks, and runtime acceptance tests on an Android emulator or device farm.
8. **Packaging:** create a versioned APK and a machine-readable build manifest containing source commits, toolchain versions, build options, test results, APK SHA-256, and signing status.
9. **Artifact publication:** upload the APK and build manifest to the selected provider's artifact store. Keep build and public release as separate permissions/actions.
10. **Cleanup:** remove temporary source/build directories and credentials from the ephemeral runner, while retaining only approved caches and build artifacts.

The browser must remain the primary UI. Termux initialization must be limited to the intended browser/application process; it must never be initialized in Chromium renderer, GPU, utility, or other isolated child processes. No website JavaScript bridge may provide access to the terminal, shell, filesystem, or Termux services. Exported Android components, permissions, content-provider authorities, intent filters, and inter-process boundaries must be reviewed for the final package ID.

## 5. Cloud build: provider-neutral requirements

Contributors may choose any cloud provider or orchestration system. The project should not depend on Colab or GitHub Actions as its only possible route. A provider is suitable only if it can supply the capabilities below.

### 5.1 Supported integration patterns

The following are intended integration targets, not a claim that ready-made adapters currently exist:

- **GitHub Actions:** workflow dispatch, ephemeral Linux runner, job artifacts, and optional release publication.
- **GitLab CI:** pipeline/manual jobs, Linux runners, caches, and job artifacts.
- **Google Cloud Build:** build triggers or manual builds, worker pools with sufficient capacity, and Cloud Storage artifacts.
- **AWS CodeBuild:** a suitably sized Linux environment, build project, cache, and S3 artifacts.
- **Azure Pipelines:** a Linux agent with sufficient resources, pipeline artifacts, and protected service connections.
- **Buildkite or similar CI platforms:** an ephemeral or isolated Linux agent with artifact upload support.
- **Self-managed cloud VMs, Kubernetes jobs, or container platforms:** a disposable Linux worker with the required hardware and controlled storage/network access.
- **Notebook environments such as Google Colab or Kaggle:** acceptable as a user interface or controller. They may be used as the actual runner only when the session's limits, persistence, disk, RAM, CPU, and execution duration meet the full build contract. Do not assume this by default.

A new provider adapter should call the same provider-independent build entry point and use the same manifest, validation rules, stages, exit codes, and artifact contract. Provider-specific YAML should remain thin orchestration glue rather than duplicate build logic.

### 5.2 Minimum runner capacity

The current repository configuration records an initial planning threshold of **8 CPU cores, 32 GB RAM, and 220 GB free disk** for the full Chromium/Brave build. These are preliminary guardrails, not a guarantee that every source revision or build mode will fit. Actual requirements must be measured and updated from successful cloud runs. More capacity may be required for parallel builds, debug symbols, multiple ABIs, or retained intermediate outputs.

The runner must also provide:

- A supported 64-bit Linux environment and required virtualization/emulation capability if tests need it.
- Sufficient ephemeral storage for source checkouts, Chromium output directories, SDK/NDK, caches, and final artifacts.
- A build time limit long enough for dependency preparation and Chromium compilation.
- Reliable outbound access to pinned upstream sources and dependency registries.
- Secure secret injection, restricted job permissions, logs, and artifact retention controls.
- A way to export artifacts before ephemeral worker deletion.

If a provider cannot meet these conditions on its free tier, the pipeline must stop and explain the shortfall. It must not silently switch to paid compute, enable billing, create a paid VM, or incur additional charges. A human owner must explicitly approve any paid runner, storage, or service before it is used.

### 5.3 Provider adapter contract

Every provider adapter must:

- Check out a specific commit of this repository and validate the source manifest.
- Invoke the canonical build entry point with explicit options; never rely on a developer's local machine state.
- Pass secrets only through the provider's protected secret mechanism or short-lived identity federation. Never put tokens, keystore passwords, or private keys in source files, command-line arguments, logs, artifacts, or cache keys.
- Preserve required files between stages using the same workspace or explicit artifacts with checksums. CI jobs must not assume that separate ephemeral jobs share a filesystem.
- Return a non-zero exit status on any failed required stage.
- Upload artifacts only after all required verification checks pass.
- Record provider, runner image, resource measurements, source commit, toolchain, and artifact digest in the build manifest.
- Run cleanup even after failure or cancellation where the provider supports it.

## 6. Canonical build interface

The repository should maintain one provider-independent entry point (planned: `scripts/cloud/build.sh`) and small provider adapters that call it. The canonical interface should support options equivalent to:

```bash
bash scripts/cloud/build.sh \
  --manifest config/upstream-manifest.json \
  --config config/integration-config.json \
  --abi arm64-v8a \
  --variant release \
  --output "$PWD/dist"
```

The command above documents the intended interface; it must not be considered available until the script is implemented and tested. The canonical entry point should validate arguments, call the numbered stage scripts, preserve a clear stage log, and write a final build manifest. It should support a preflight-only mode that does not download or compile large source trees.

Expected stage responsibilities:

| Script | Responsibility |
|---|---|
| `preflight_check.sh` | Validate configuration, runner resources, tool availability and cost policy |
| `01_acquire_sources.sh` | Fetch pinned sources and verify revisions/checksums |
| `02_prepare_deps.sh` | Install/provision pinned toolchains and dependencies |
| `03_integrate_modules.sh` | Apply real Brave/Termux integration and validate patch application |
| `04_build_and_package.sh` | Run GN/Ninja/Android build, tests, signing policy, APK inspection and manifest generation |
| `05_cleanup.sh` | Safely remove temporary files and credentials without deleting published artifacts |

Scripts must be idempotent where practical, fail closed, quote paths, avoid unsafe wildcard deletion, and print actionable diagnostics. Do not hide failed commands with `|| true` or unconditional success messages.

## 7. Reproducibility and upstream updates

- Treat `config/upstream-manifest.json` as the authoritative record of upstream commits, release versions, and expected checksums.
- Do not build from floating branches such as `main`, `master`, or `latest` for release artifacts.
- Update one or more upstream pins only through a reviewed change that records compatibility findings and test evidence.
- Cache immutable downloads and toolchains using keys that include OS, architecture, tool versions, and source revision. Never let a cache override checksum verification.
- Keep source acquisition, integration, and build outputs traceable to the exact repository commit and upstream revisions.
- If upstream APIs or build files change, stop and update the integration patch rather than applying a best-effort textual substitution that may corrupt source.

## 8. Termux-specific compatibility requirements

The selected application identity is `com.superbrave.app`. The Termux-derived runtime is intended to use a matching custom package identity and custom prefix/home paths. This means official prebuilt `com.termux` packages and assumptions must not be presumed compatible. The Termux app, bootstrap, package repository metadata, native binaries, and packages need a coherent custom rebuild and verification strategy.

The current configuration records `arm64-v8a` as the initial target and `apt-android-7` as the intended bootstrap variant. These values must be checked against the exact pinned Termux source and build system before being treated as final.

A critical open issue is Android executable compatibility. Chromium's target SDK policy must not be lowered casually to work around Termux execution constraints. The proposed experimental execution strategy is not proven. Any approach must be validated on supported Android versions, preserve platform security boundaries, and be documented with test evidence. Do not claim that APT, shell commands, Python, Git, or arbitrary Termux packages work until they have been tested in the integrated APK.

The custom package repository URL in configuration is a planned value, not evidence that a live package repository currently exists. Package signing, repository hosting, key rotation, package rebuilds, and update policy remain separate release engineering tasks.

## 9. Security and signing

- Never commit Android signing keystores, passwords, API tokens, cloud credentials, or private keys.
- Use protected CI secrets or short-lived workload identity. Apply least privilege and restrict release permissions to a separate release job.
- Do not publish a debug-signed or unsigned APK as a production release. Clearly label development/test artifacts.
- Verify the final APK signature, package ID, version, ABI contents, manifest declarations, and SHA-256 digest.
- Generate a Software Bill of Materials (SBOM) and preserve license notices for upstream components before public distribution.
- Review Brave, Chromium, Termux, and dependency licenses and trademark/branding requirements. Do not imply official Brave or Termux endorsement.
- Keep the terminal isolated from browser content. Review every exported component and permission, and test that untrusted web content cannot invoke shell commands or access terminal files.
- Public releases should be created only from a protected, reviewed commit after all required checks pass.

## 10. Release acceptance checklist

An APK is eligible for release only when all applicable checks pass:

- [ ] Pinned source commits and checksums match the manifest.
- [ ] Brave builds successfully for the declared Android ABI and variant.
- [ ] Termux-derived application/runtime is integrated under `com.superbrave.app`.
- [ ] Termux menu item appears immediately below Settings and launches the integrated terminal.
- [ ] Browser navigation, tabs, downloads, settings, and normal browser startup still work.
- [ ] Terminal opens, persists sessions as designed, and can execute the validated shell/runtime commands.
- [ ] APT repository metadata and package signatures validate; a controlled package install/update test passes.
- [ ] Python and Git smoke tests pass if they are included in the advertised milestone.
- [ ] No terminal capability is reachable from ordinary web-page JavaScript.
- [ ] Android manifest, exported components, permissions, provider authorities, and process behavior pass security review.
- [ ] APK installs, launches, upgrades where supported, and passes tests on declared Android versions/devices.
- [ ] APK signature and SHA-256 are verified; build manifest and SBOM are generated.
- [ ] Artifact is uploaded and independently downloadable.

A failed check blocks the release. A partial build may be retained as a clearly labelled diagnostic artifact, but it must never be presented as a verified release APK.

## 11. How contributors can build

1. Fork or clone this repository in the cloud environment of your choice.
2. Read this README, `docs/CUSTOM_TERMUX_RUNTIME_PLAN.md`, the upstream manifest, and the integration configuration.
3. Choose a runner that meets the resource and security requirements in Section 5. Start with a cost-free option if available.
4. Use the provider adapter for that environment, or implement a thin adapter that calls the canonical build entry point.
5. Run preflight first. If it fails, do not start source acquisition or compilation.
6. Run the full build only after the integration and build scripts are implemented and their tests pass.
7. Download the APK and build manifest from the provider's artifact store. Verify the digest and signing status locally on a suitable Android device; no local Chromium compilation is needed.
8. Publish a release only after the release acceptance checklist is complete and the repository owner approves publication.

### Google Colab

`colab/Super_Brave_Colab_Launcher.py` is a convenience controller for dispatching and monitoring the configured GitHub Actions workflow and retrieving its artifact. It is not a universal cloud build engine and, in its current form, safely refuses to dispatch while integration/build scripts remain incomplete. It does not compile on the Colab runtime and does not automatically publish a GitHub Release.

### GitHub Actions

`.github/workflows/super-brave-ci.yml` is the initial CI implementation. It currently includes a resource/configuration preflight and a gated build/release structure. The standard GitHub-hosted runner tested so far did not meet the project's preliminary resource thresholds. A successful preflight job alone does not mean the APK was built. Do not enable a paid runner without explicit approval from the repository owner.

## 12. Repository map

```text
config/                  Pinned upstream manifest and integration configuration
modules/                 Modular integration contracts and module code
scripts/cloud/           Preflight, acquisition, dependency, integration, build and cleanup scripts
.github/workflows/       Provider-specific GitHub Actions orchestration
colab/                   Optional Colab workflow controller
 docs/                   Architecture, compatibility and development notes
```

Provider-specific CI configuration should live in its normal location (for example `.gitlab-ci.yml`, `cloudbuild.yaml`, `buildspec.yml`, or `azure-pipelines.yml`) only when that adapter is implemented and tested. Avoid adding placeholder provider files that imply support which does not exist.

## 13. Contribution rules

- Make changes in focused branches and open a pull request with the reason, files changed, test evidence, and resource/cost impact.
- Do not change pinned upstream versions without documenting compatibility and test results.
- Do not weaken security checks, release gates, checksums, or resource safeguards just to make a workflow appear green.
- Do not use a paid cloud service, create billable infrastructure, or enable billing without explicit owner approval.
- Do not run Chromium/Brave compilation on low-resource personal laptops. Keep local work limited to lightweight editing, review, and small validation tasks.
- Never claim an APK is complete until a real artifact exists and passes the acceptance checklist.

## 14. Project documents

- [Custom Termux Runtime Integration Plan](docs/CUSTOM_TERMUX_RUNTIME_PLAN.md)
- [Automated Build and Upstream Update Policy](docs/AUTOMATED_BUILD_AND_UPSTREAM_UPDATE.md)
- [Colab Launcher](colab/Super_Brave_Colab_Launcher.py)
- [Upstream Manifest](config/upstream-manifest.json)
- [Integration Configuration](config/integration-config.json)
- [Cloud CI Workflow](.github/workflows/super-brave-ci.yml)

## Disclaimer

Super Brave is an independent community project. Brave, Chromium, Termux, and their respective names and marks belong to their respective owners. This repository does not claim endorsement by those projects. Distribution must comply with all applicable upstream licenses, notices, trademark policies, and platform requirements.