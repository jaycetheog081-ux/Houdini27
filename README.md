# Houdini27

<p align="center">
  <b>Houdini-styled iOS 27 semi-jailbreak toolbox — all of lara-f2's features in a legacy semi-jailbreak UI.</b><br>
  iOS 27.0 – 27.2.1 · universal signed profiles · Tweak Loader · MilkyWay Mac-style windows
</p>

Houdini27 is a fork of the profile-driven lara-f2 customization toolbox rebuilt around the
visual language of the classic **Houdini semi-jailbreak**: a deep violet gradient, glowing
magenta and cyan accents, rounded glass cards, bold rounded headings and an old-school
semi-jailbreak dashboard. Every feature from lara-f2 is still present — only the presentation
has changed, plus a working declarative Tweak Loader and a new **MilkyWay** port.

> **Experimental research build.** Houdini27 performs data-only kernel reads/writes over the
> signed ANE/socket carrier and can cause SpringBoard resprings, app crashes, freezes or
> reboots. Use it on a device you own and can restore. Read the credits and licenses before
> redistributing.

---

## What changed in this fork

### Houdini semi-jailbreak UI

- The **Applying** tab is now a Houdini-style dashboard: wand-and-stars logo, device/status
  pills, a primary glowing **Run Exploit** action, grouped glass cards for kernel access,
  system initialization, RemoteCall, actions and logs.
- The **Tweaks** tab uses violet glass sections with the Houdini logo, tinted icon tiles and
  clear enabled/disabled states while keeping every existing tool and Cyanide port.
- Navigation bars, tab bar, switches, sliders, segmented controls, section headers and the
  Tweak Loader use one coordinated dark violet theme.
- The app display name is **Houdini27** and the release IPA is published as
  `Houdini27-<version>.ipa`.

### Tweak Loader: recipes that actually change SpringBoard

The built-in Tweak Loader recipes now apply to the live Home Screen instead of stopping at
the in-app preview:

| Recipe | What it changes on SpringBoard |
| --- | --- |
| **IconShapes** | Live Home/Dock icon corner radius (new), icon size (`IconImageInfo`) and Home label visibility. Turning it off restores the stock radius scaled to the current icon size. |
| **Snow** | Snow emitter overlay on the Home window with flake count, speed and color controls. |
| **Gravity** | Live additive icon animation driven by drop distance and tilt. |
| **Cylinder** | Static curved-column transform on Home icons with direction control. |
| **IconBounce** | Continuous staggered bounce/wiggle animations on Home and Dock icons. |
| **MilkyWay** | Mac-style floating app windows over SpringBoard (see below). |
| **MobileGoose** | A walking goose emoji with periodic HONK bubbles on a transparent SpringBoard overlay. |

Recipes still preview safely offline, keep draft changes until **Apply Changes**, and roll
back through the original Lara preference/ownership rules. The Tweak Loader's existing
SnowBoard Lite themes and imports are unchanged.

### MobileGoose port

**MobileGoose** is a RemoteCall port of pixelomer's walking-goose overlay. Enable the
`lara.mobilegoose` recipe in Tweak Loader to spawn a transparent SpringBoard overlay window
with a goose emoji walking a randomized closed loop and a pulsing **HONK!** bubble. Goose
speed (0.25–3×) and size (30–80 pt) are recipe controls; turning the recipe off removes the
overlay. The walk and bubble timing use Core Animation keyframes hosted in SpringBoard, so
no app-side timer or dylib injection is needed.

### MilkyWay port

**MilkyWay** — originally MilkyWay2 by akusio, continued as MilkyWayReborn by 34306 — lets
an iPhone or iPad show app scenes as floating Mac-style windows instead of one full-screen app.
Houdini27 adds a RemoteCall-only port as a Tweak Loader recipe (`lara.milkyway`):

- Up to **four app windows** arranged in a 2×2 desktop grid (a single app is centered).
- Windows use a proper root view controller and key-window presentation, and teardown detaches hosted scenes before releasing the windows (fixes the previous blank/crash behaviour).
- Each window is a real titled SpringBoard `UIWindow` with a rounded purple-glass title bar
  and a close button; closing a window hides that hosted app scene.
- Window size (`mwScale`, 45–95%) and corner radius (`mwRadius`, 8–30 pt) are recipe controls.
- App selection lives in **Tweak Loader → Host Controls → MilkyWay → Choose MilkyWay apps**;
  if none are chosen, Safari, Messages and Notes are used as defaults.
- The app scene is hosted through the same FBScene foreground/live-rendering path that powers
  StageStrip and Pullover Lite, so no dylib injection or SpringBoard hooks are required.
- Requires a live SpringBoard RemoteCall session. Apply/reapply from Host Controls after
  changing the app list; disable the MilkyWay recipe (then **Apply**) to remove the windows.

---

## Included features (everything from lara-f2)

- **Run Exploit** — Run Exploit loads the signed profile, runs KASLR slide pin/leak, ANE
  client hash walk, `proc`/`proc_ro`/`ucred`/`vm_map`/`pmap` validation, socket carrier setup
  and the kernel R/W self-test.
- **Initialize System** — Hybrid VFS + sandbox escape by default, plus separate VFS-only and
  SBX modes in Settings.
- **RemoteCall** — SpringBoard RemoteCall with compile-clone transport selection from the
  signed profile, lifecycle handling and fault recovery.
- **Post-exploit tools** — VFS overwrite, File Manager (vfs namecache), APFS chown/mode,
  App Decrypt, OTA/ScreenTime, 3 App Bypass, JIT Enabler, Font/Card/SystemColor overwrites,
  dirtyZero, MobileGestalt, Show Hidden Icons, System Tweaks, Feature Flags, VarClean,
  Custom Overwrite, Extra Tools.
- **Cyanide / Fluidity / Cylinder ports** — Home/SpringBoard/Lock Screen tweaks, status and
  Theming tweaks, tools and JS tweaks, Pullover Lite, Axon Lite, Dynamic Lite, App Switcher
  Grid, iPad Dock, Liquid Glass previews, dirtyZero collection, Cylinder effects and Fluidity
  animation speed.
- **Tweak Loader** — declarative recipes, custom recipe creation/import/export, SnowBoard
  2.0 options and PNG theme import, Home preview, Host Controls and rollback.
- **Localization** — English, Simplified Chinese and Traditional Chinese UI strings.

---

## Supported iOS and profiles

| | |
|---|---|
| **Supported iOS** | iOS 27.0 – 27.2.1 (24A/24B builds, including 27.0 beta 1 `24A5355q`) |
| **Profile source** | Signed Ed25519 profiles from `https://lara-f2.pages.dev/v1/profile/<device>/<build>.json`, cached locally |
| **Primitive** | Data-only arbitrary 64-bit kernel read/write (no kernel code execution, no persistence) |
| **Unknown builds** | Fail closed; add support by generating signed profiles in `Ping-2o/ios-offsets-db` |

The app fetches and verifies the signed profile for the exact `hw.machine` + `kern.osversion`,
with local cache and ETag revalidation. There are no hardcoded per-build offset tables.

---

## Install and build

### Prebuilt IPA

Download the latest unsigned `Houdini27-*.ipa` from the
[Releases page](https://github.com/jaycetheog081-ux/Houdini27/releases), then sideload it with
Feather, Sideloadly, AltStore or TrollStore-compatible tooling (an appropriate signing
certificate is still required for standard sideloading).

### Build from source (macOS with Xcode)

```sh
# ldid is optional; the build script falls back to ad-hoc codesign when absent
./scripts/build_ipa.sh
# output: build/lara.ipa
```

The GitHub Actions workflow builds on a macOS runner, publishes the IPA and its `.sha256`
as a GitHub prerelease asset, and checks that the app links cleanly for `arm64e` iOS 16+.

Run the Tweak Loader package checks separately:

```sh
swift test --package-path TweakLoader
sh TweakLoader/Tests/LaraHost/run.sh
```

---

## Repository layout

```
lara/
  lara.swift                 SwiftUI app entry, tabs and Houdini theme setup
  views/other/HoudiniTheme.swift   Violet glass theme, cards, logo, Houdini backdrop
  views/app/ContentView.swift      Houdini-style Applying dashboard
  views/tweaks/              Tweaks hub and every tweak screen
  views/tweaks/TweakLoader/  Host integration for Tweak Loader + MilkyWay apps picker
  classes/cyanide_home/      Cyanide Home/SpringBoard ports, CHMilkyWay.m
  classes/cyanide_status/    Status/Cyanide ports, StageStrip/Pullover/MilkyWay scene hosting
  classes/tweaks/TweakLoader/LaraTweakHost.swift  Recipe host, ownership and rollback
  kexploit/                  Profile, ANE/socket KRW, post-exploit features
  zh-Hans.lproj / zh-Hant.lproj / en.lproj  Localizations
TweakLoader/                 Swift package: TweakCore recipes + TweakUI views + loader demo
tweaks/                      Visual helper libraries (Snow, IconBounce, Cylinder)
docs/                        Exploit, RemoteCall, post-exploit, profile and loader docs
scripts/, lara.xcodeproj     Build project and packaging scripts
```

---

## Credits & licenses

- **Houdini** — visual and conceptual inspiration: the classic legacy-iOS semi-jailbreak UI
  language (violet gradient, glass platters, magic-wand identity), recreated here with
  original SwiftUI code for Houdini27.
- **lara-f2 fork** — **Ping-2o**: signed profile-only offsets, libkrw F2 backend integration,
  wide-VA/MTE pointer handling, compiler-clone transport, lifecycle/respring fixes and
  localization.
- **Upstream lara** — **rooootdev/lara** and contributors: roooot, wh1te4ever, Duy Tran,
  AppInstalleriOS, jailbreak.party, lunginspector, Jurre, neon, Skadz, hxhlb, leminlimez,
  opa334 (ChOma/KPF), AlfieCG (`libgrabkernel2`), 0xjohnny and others. See the in-app Credits
  screen for the full list.
- **Terminus / Revealer team** — ANE exploit and carrier semantics, compiler-clone transport
  and RemoteCall foundation (GPL-3.0). Credits: 0xjohnny, ecc521, forcequit, htrowii,
  weezerOSINT/Zword, Alfie CG, opa334, wh1te4ever, Siguza (libkrw).
- **Cyanide** — feature/tweak logic and UI ports adapted from **kolbicz/Cyanide** (AGPL-3.0),
  with credits to opa334, wh1te4ever, rooootdev/lara, kolbicz, d1y, hxhlb, tomt000, rpetrich,
  Jurre, leminlimez and the Cyanide README credit list.
- **Cylinder-Reborn / Cylinder** — effects and bundled Lua scripts adapted from
  **ryannair05/Cylinder-Reborn** (MIT), originally **rweichler/Cylinder** (MIT), with
  embedded Lua 5.5.1 (MIT).
- **MilkyWay** — Mac-style multitasking windows port adapted from **34306/MilkyWayReborn**
  (iOS 17+) and the original **MilkyWay2** by **akusio**; thanks also to the community fixes
  that informed the scene-hosting and foreground-window behavior.
- **Tweak Loader** — recipe format and built-in visual helpers adapted from lara's declarative
  recipe system, Cyanide's `@param` convention and SparkDev's SnowBoard 2.0.6 icon format.

License copies remain in the repository: `LICENSE`, `lara/licenses/`,
`lara/classes/cylinder/LICENSE_Cylinder_MIT.txt`, `LICENSE_Lua_MIT.txt`, and the
Cyanide/Fluidity/Terminus license files under `lara/classes/` and `lara/kexploit/`.

---

## Disclaimer

Houdini27 is an autonomous research project for devices and firmware the owner controls. It
does not include kernel code execution, launchd persistence or read-only-zone writes. Do not
use it on a device you do not own or cannot restore. The authors and contributors are not
responsible for data loss, device instability, or violations of applicable terms.
