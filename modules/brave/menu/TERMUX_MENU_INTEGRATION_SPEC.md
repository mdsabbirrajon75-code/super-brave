# Brave Three-Dot Menu Integration Specification

## Verified Upstream Integration Points (`brave/brave-core` @ `3f172dd66474552acb7a9d1f7d910b47cae07f06`)

1. **Menu Model Builder:**
   `android/java/org/chromium/chrome/browser/tabbed_mode/BraveTabbedAppMenuPropertiesDelegate.java`
   - Inject a `Termux` menu item (`R.id.termux_menu_id`) immediately below `R.id.preferences_id` (Settings) using Brave's `MVCListAdapter.ModelList` conventions so typography, icon size, padding, light/dark themes, and touch targets match Brave's native three-dot menu.
2. **Menu Click Handler:**
   `android/java/org/chromium/chrome/browser/app/BraveActivity.java` -> `onMenuOrKeyboardAction(...)`
   - Intercept `id == R.id.termux_menu_id` and delegate to `BraveTermuxMenuHook.openIntegratedTermux(BraveActivity.this)`.
   - Uses `FLAG_ACTIVITY_REORDER_TO_FRONT` with `TermuxActivity` (`launchMode="singleTask"`) so `BraveActivity` tabs and Chromium processes remain alive in memory without restarting Chromium.
