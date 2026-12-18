# Architecture Overview

## Logical Structure
- **Primary UI:** Brave Browser (`BraveActivity`, `BraveTabbedAppMenuPropertiesDelegate`).
- **Menu Integration:** Adds `Termux` immediately below `Settings` in Brave's three-dot menu via `BraveTabbedAppMenuPropertiesDelegate.java` and `BraveActivity.onMenuOrKeyboardAction(...)`, launching `com.termux.app.TermuxActivity` via `BraveTermuxMenuHook` without restarting Chromium.
- **Process Isolation:** `TermuxProcessGuard` restricts Termux initialization (`TermuxApplication` setup) to `SplitCompatApplication.isBrowserProcess()`, preventing Chromium's isolated Renderer/GPU/Utility processes from touching Termux files or sockets.
- **Module Registry:** `ModuleManager` (`modules/module-manager`) registers `brave-browser` and `termux-terminal` implementing `SuperAppModule`.
- **Storage Separation:** Chromium profile/cache remain under Chromium's internal app directories; Termux `$PREFIX` and `$HOME` remain under `<app_data_dir>/files/usr` and `<app_data_dir>/files/home`.

## Verified Blockers Requiring Resolution Before Full Build
1. **Chromium `minSdkVersion` vs. Termux `targetSdkVersion`:** Chromium `160.0.8195.60` (`build/config/android/config.gni`) sets `default_min_sdk_version = 29` and `default_target_sdk_version = "37"`, whereas Termux requires `targetSdkVersion = 28` to allow `execve()` on `$PREFIX/bin` under Android 10+ W^X enforcement.
2. **Hardcoded `com.termux` Prefix:** `termux-packages` binaries hardcode `/data/data/com.termux/files/usr`. Using any other `applicationId` requires recompiling `termux-packages`, custom bootstraps, and a dedicated APT repository.
