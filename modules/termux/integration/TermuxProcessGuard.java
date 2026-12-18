package com.superbrave.termux.integration;

import android.app.Application;

/**
 * Ensures Termux runtime initialization executes ONLY in Chromium's main browser process
 * (never in isolated Renderer, GPU, or Utility child processes) and supports lazy startup.
 */
public final class TermuxProcessGuard {
    private static volatile boolean initialized = false;

    private TermuxProcessGuard() {}

    public static synchronized void initializeIfBrowserProcess(
            Application app, boolean isBrowserProcess, Runnable termuxInitAction) {
        if (!isBrowserProcess || initialized) {
            return;
        }
        termuxInitAction.run();
        initialized = true;
    }

    public static boolean isInitialized() {
        return initialized;
    }
}
