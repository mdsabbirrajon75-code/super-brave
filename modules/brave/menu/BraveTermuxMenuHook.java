package com.superbrave.brave.menu;

import android.content.Context;
import android.content.Intent;

/**
 * Lightweight integration hook called from BraveActivity.onMenuOrKeyboardAction
 * when the user taps the "Termux" entry below Settings in Brave's three-dot menu.
 */
public final class BraveTermuxMenuHook {
    public static final String TERMUX_ACTIVITY_CLASS = "com.termux.app.TermuxActivity";

    private BraveTermuxMenuHook() {}

    public static boolean openIntegratedTermux(Context context) {
        try {
            Class<?> termuxActivity = Class.forName(TERMUX_ACTIVITY_CLASS);
            Intent intent = new Intent(context, termuxActivity);
            intent.addFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
            context.startActivity(intent);
            return true;
        } catch (ClassNotFoundException e) {
            return false;
        }
    }
}
