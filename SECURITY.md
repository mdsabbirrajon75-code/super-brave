# Security Architecture

- **Secrets Management:** Signing keystores and passwords must be stored exclusively in GitHub Encrypted Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) and never committed or printed to CI logs.
- **Bootstrap Integrity:** `01_acquire_sources.sh` verifies SHA-256 digests from `config/upstream-manifest.json` before packaging any bootstrap archive.
- **Browser/Terminal Isolation:** Web content has no direct bridge to `TermuxService`, `RunCommandService`, or `$PREFIX`.
- **Android Sandboxing:** Termux files live strictly inside app-private storage (`files/usr`, `files/home`) isolated from browser cookies and profiles.
