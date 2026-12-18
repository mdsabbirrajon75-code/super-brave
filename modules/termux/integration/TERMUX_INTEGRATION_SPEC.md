# Termux Integration Specification

## Verified Upstream Integration Points (`termux/termux-app` @ `e2b18af452cd4a67e349e85a2de74b226613717b`)

1. **Application Process Isolation:**
   - Chromium spawns isolated Renderer/GPU/Utility processes that all run `Application.onCreate()`.
   - `TermuxApplication` setup (`TermuxCrashUtils`, `TermuxBootstrap`, `TermuxAppSharedProperties`, `TermuxShellManager`, `TermuxAmSocketServer`, `TermuxShellEnvironment`) MUST be gated by `SplitCompatApplication.isBrowserProcess()` via `TermuxProcessGuard`.
2. **JNI & Bootstrap Preservation:**
   - `app/src/main/cpp/termux-bootstrap.c` exposes `Java_com_termux_app_TermuxInstaller_getZip` from `.incbin "bootstrap-<arch>.zip"` in `termux-bootstrap-zip.S`.
   - `terminal-emulator/src/main/jni/termux.c` binds to `com.termux.terminal.JNI`.
   - Keeping `com.termux.app.TermuxInstaller` and `com.termux.terminal.JNI` under their original package names preserves native ABI and bootstrap extraction intact.
3. **Storage & Security Separation:**
   - Browser profile/cache remain in Chromium's isolated `app_chrome` / cache directories.
   - Termux `$PREFIX` and `$HOME` remain under `<app_data_dir>/files/usr` and `<app_data_dir>/files/home`.
   - Web content has zero direct bridge to `TermuxService` or `RunCommandService`.
