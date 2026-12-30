# Houdini27 {{VERSION}} Beta

**New in this Houdini27 build:** Polished legacy semi-jailbreak UI (softer indigo background, cleaner cards, normal iOS list hierarchy across all screens, restyled Tweaks hub and Tweak Loader). Fixed MilkyWay window lifecycle (root view controllers, key-window presentation, safe scene teardown order before window release). Added the MobileGoose Tweak Loader recipe (`lara.mobilegoose`) with walking goose and HONK bubbles.

**Previously in Houdini27 2.1.0:** Houdini-style lavender/violet semi-jailbreak UI across Applying, Tweaks, Settings, Logs, File Manager and Tweak Loader; live Home/Dock icon corner-radius support in IconShapes; new MilkyWay Tweak Loader recipe (Mac-style floating app windows, 1–4 apps, configurable size/corner radius, app picker in Host Controls); app display name and release IPA renamed Houdini27.

**Beta warning:** This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.

## New in {{VERSION}}

- DirtyZero "Hide Dock Background": unchanged from 2.0.4.2 (the iOS 27 glass-view replacement that keeps Dock apps visible). Reported working on iPhone 18,3 / iOS 27.
- Pullover Lite (reworked):
  - The app list still opens from the edge swipe (left edge, or right edge in left-handed mode).
  - Tapping an app now asks lara's background helper to host that app's real scene in a small floating window over the current app. It no longer calls `openApplicationWithBundleID:`, which was what launched the app full screen and froze SpringBoard for a moment.
  - If the app is not running, Pullover Lite tries a background (suspended) launch only. It does not fall back to a full-screen launch. If iOS refuses the background launch, the app does not open in the floating window.
  - The floating window has a close button. The app list panel can be opened again to switch to another chosen app.
  - While Pullover Lite runs, lara keeps its SpringBoard connection alive in the background. Stop Pullover Lite before force-quitting lara.
  - The thin edge strip can block that edge swipe in apps while Pullover Lite is active.
  - **Not tested on a device.**
- Gravity Lite (Tweak Loader): replaced the iOS 27 snapshot / `UIDynamicAnimator` path with a light additive icon-layer dip animation. It no longer snapshots icons, hides the real icons, or runs UIKit dynamics, so it should stop the missing-icons, lag, freeze, and reboot issue. **Not tested on a device.**
- Cylinder (Tweak Loader): tuned between the old too-strong curve and the 2.0.4.2 no-op curve (`scale >= 0.94`, stronger rotation and perspective). **Not tested on a device.**
- App Switcher Grid: the stock `switcherStyle` implementation is saved in SpringBoard memory, so Restore Stock Switcher still works after lara restarts.
- RemoteCall customizer Home Screen Grid: fixed the Dock model using the Home Screen row count. That put multiple rows into the Dock and made Dock icons overlap when you changed Home Screen columns/rows. The Dock now keeps its own one row and only takes the new column count.
- Ported useful fixes from Cyanide-terminus Beta 6 (version 2.0.8):
  - SBCustomizer Arrange Pages now removes empty pages left at the end of the Home Screen after a larger grid uses fewer pages. It leaves the first page, hidden pages, and Edit Pages mode alone.
  - Drag Coefficient now finds the setter inside SpringBoard with dlsym and moves the addresses by the SpringBoard slide before writing. This targets iPhone 18 (A20) devices where SpringBoard maps UIKit at a different slide.
  - Undo journal now keeps its entry when SpringBoard cannot be reached during undo, so undo can be tried again instead of being dropped.
  - SBCustomizer on iPad now skips the Dock icon count and Dock app steps, because the iPad Dock sizes itself.
- Not ported from Beta 6: new device profiles and Terminus kernel changes (lara already has the iPhone 18,3 / iOS 27.0.1 path), iPad landscape grid field, terminal-only file tools, and the iPad Double-Tap to Lock filler.
- App Switcher Grid: after Enable or Restore, lara asks the active switcher controller to rebuild its content view controller. On iOS 27 the grid modifier is chosen as soon as switcherStyle changes, but the old deck controller stayed in place, which could leave the switcher blank with no app cards.
- Version bump to 2.1.1 (build 60).

## Still not fixed / not confirmed

- Axon Lite: unchanged. Bar installs, but taps and notification grouping are still not fixed.
- Dynamic Stage Lite: unchanged. The stage engine and its snapshot path are still the same.
- Tweak Loader IconShapes: corner radius is still not applied in SpringBoard.
- App Switcher Grid: the content-view refresh fix is built but not yet confirmed on a device. If the grid still shows no app cards, tap Restore Stock Switcher, respring, then Enable Grid App Switcher again.
- Pullover Lite, Gravity Lite, the Cylinder tune, the App Switcher Grid refresh, and the Beta 6 ports were built but not tested on a device in this release.

## Build details

- Version: {{VERSION}}
- Build: {{BUILD}}
- Type: unsigned IPA (`arm64e`, entitlements embedded with ldid)
- Install: sideload with Feather, Sideloadly, or AltStore
- Base: lara-f2 v2.0.4-terminus beta

## Notes

- This is an unsigned experimental build for research. Bugs can happen, including SpringBoard resprings, app crashes, freezes, and random reboots. Do not use it on a daily-driver phone.
- Source changes in this fork are kept in the commit log.
