# Harmattan Best Practices + Developer Library map

Sources (mirrors, live 30 Dec 2026):
- Developer Library index: <https://n9.mpw.sh/developers/html/guide/html/Developer_Library_MeeGo_1.2_Harmattan_Developer_Library.html>
- **Best practices for application development** index:
  <https://n9.mpw.sh/developers/html/guide/html/Developer_Library_Best_practices_for_application_development.html>
- Sub-pages (all prefixed
  `Developer_Library_Best_practices_for_application_development_` under the same directory):
  `Optimising_power_consumption`, `Performance_management`,
  `Inter-process_communication_guidelines`, `QML_performance_tips_and_tricks`, `Using_Shaders`,
  `Using_GStreamer`, `Storing_and_managing_application_settings`,
  `Imagination_Technologies_graphics_tools_and_samples`,
  `Integrating_account_management_to_applications`,
  `Font_sizes_in_different_Harmattan_releases`.
- **Mirror gap:** "Optimising application startup" is listed in the index but its link points to
  `main.html` (placeholder); the page text itself is missing. Index description: dedicated
  boosters, splash screen, single-instance process.

Most pages are written for Qt 4.7/Qt Quick Components (`QDeclarativeView`, Platform API). The
principles carry over to Qt 5.15 Harmattan; the "Qt 5 translation" notes below say what to use
instead.

---

## 1. Optimising power consumption

- **Never busy-wait or poll** — wait for events/signals; timers/sleeps only *slightly* reduce
  consumption compared with a loop. Only execute code when strictly necessary.
- **Avoid unnecessary work:** don't recompute when source data is unchanged; don't poll a server
  in flight mode/with radios off; don't update the display when it is blanked; stop timers when
  the app is not visible and restart on visibility notifications.
- **Minimise wake-ups** — the *number of wake-ups* matters more than the number of timers.
  Merge timers; align with the **system heartbeat** (`QSystemAlignedTimer` / heartbeat) so
  periodic work happens together with other apps; use timers only when events can't do the job;
  use the longest acceptable interval.
- **Efficient algorithms/data structures** — speed and power go together.
- **Minimise network sessions** (not just bytes): batch transfers, sync to the heartbeat,
  monitor connection type (be more conservative on 3G), handle no-network gracefully.
- **Prefer dark colours** — AMOLED: large light areas cost more power; inverted theme helps.
- **Avoid unnecessary sensors** — pick the minimum service level, stop GPS/sensors when not
  needed (e.g. GPS off until accelerometer shows movement), don't use in background, keep
  reporting thresholds sensible.
- **APIs named (Qt 4):** `platformWindow` (visibility/active/view mode),
  `Qt.application.active`, QmSystem `QmDisplayState`/`QmActivity`/`QmBattery`/`QmHeartBeat`,
  Qt Mobility `QSystemBatteryInfo`/`QSystemAlignedTimer`, Synchronization Framework (scheduled
  background work — often better than an always-running daemon).
- **Tools:** Energy Profiler, PowerTOP.
- **Qt 5 translation:** `Qt.application.active`, QML `Window` visibility/`QQuickView`
  active state, `QtSensors` with start/stop on active-state changes, timers only when needed,
  batch network requests, offer inverted theme. `QmSystem`/Qt Mobility are Qt 4 APIs — not
  available in qt5-harmattan.

## 2. Performance management

- Performance = speed + latency + power + throughput + resource use + stability. Causes of poor
  performance: crashes/leaks, wrong algorithms/data structures, OOM, nearly-full disk, **memory
  copies (slow on OMAP3)**, heavy loops, **floating point (much slower than integers)**.
- **Optimisation process:** measure/analyse first; use realistic test cases; measure after every
  change; change **one thing at a time** (bottlenecks move); watch for side effects.
- **IPC performance table** (latency / throughput): Signal — low / n.a.; Socket — moderate /
  moderate (only cross-machine option); D-Bus — high latency / high throughput (easy to use);
  Shared memory — n.a. / high (can be swapped); Mapped files — n.a. / high (persist across
  boots); Message queue — low / moderate.
- **IPC guidelines:** use as little IPC as possible; cache locally; profile with `strace`.
  Large data: one consumer → point-to-point (D-Bus/sockets/`sendfile`); multiple consumers → pass
  a key/path to a temp file instead of D-Bus arrays/avatars; batch messages (watch latency);
  avoid broadcasting (swap thrash); tune buffers; signal handlers must not allocate
  (write to pipe/flag, handle in main loop); no `mlock` unless required.
- **Tools:** strace, `sp-memusage`, `sp-smaps`, `sp-endurance`, xrestop, OProfile, swaplogger,
  xresponse, htop, Energy Profiler, PowerTOP (install bundles from Developer mode on device).

## 3. QML performance tips and tricks

- Keep **JavaScript minimal**; put logic/performance-critical code in C++ (or `WorkerScript`);
  "if you end up doing a lot of JavaScript, you are doing something wrong." Avoid complex JS
  per frame; for >2 ms work use threads (`QRunnable`+`QThreadPool`/`QFuture`; Qt 5:
  `QtConcurrent`/`QThread`).
- Split UI into **logical QML files**; avoid one giant QML file — easier to load/unload.
- **`Loader` for lazy loading** and memory segmentation; load the minimum at startup; heavy
  first views may show a launch image/skeleton. Note the trade-off: loading on navigation can
  make transitions slower.
- **`ListView`: set `cacheBuffer`** for smooth scrolling.
- **Images at actual size** — scaling is expensive; use `sourceSize`/pre-sized assets.
  Two-step downscale trick: if image > 4× destination, fast-scale to 2× destination, then smooth
  to destination (≈5× faster, quality preserved) — for big images only.
- Keep QML hierarchy **shallow and simple**; avoid layering many `Item`/`Rectangle`s.
- Avoid multiple JS/QML engines/views; every QML **import is parsed at startup** — import only
  what you need.
- Don't stack many transparency layers — pre-render to PNG/bitmap.
- Use `qsTr()` for i18n; create `QServiceManager` during idle time (40–50 ms at launch, Qt 4).
- Define states in an inner wrapper item (not top-level reusable component) / use `StateGroup`.
- Avoid `Qt::SmoothTransformation` on large images without the trick above.
- Watch out for `QRegExp` construction (construct once), `qDebug()` in hot paths, accidental
  container copies, and connecting to `QGraphicsScene::changed()`.
- **Qt 5 translation:** same rules with `QtQuick 2` — compiled QML (`qtquickcompiler`), `Loader`,
  `ListView.cacheBuffer`, `sourceSize`, keep JS thin, C++ models (`QAbstractListModel`) instead
  of JS arrays, async via `QThread`/`QtConcurrent`/`WorkerScript`.

## 4. Using Shaders (OpenGL ES 2.0)

- Qt 4: `ShaderEffectSource` + `ShaderEffectItem`, `fragmentShader`/`vertexShader` (GLES2);
  add `QT += opengl`, use a `QGLWidget` viewport with multisampling off and swap interval 1.
- **Qt 5:** `ShaderEffect` / `ShaderEffectSource` from `QtQuick` (GLES2). On the SGX530 keep
  shaders small, avoid full-screen shaders over moving content, cache static `ShaderEffectSource`s
  and prefer `QtGraphicalEffects` with `cached: true` for static blurs/shadows.

## 5. Using GStreamer

- GStreamer 0.10 is the multimedia backend (Qt 5 Multimedia uses it underneath).
- Qt 4 qmake: `CONFIG += link_pkgconfig` + `PKGCONFIG += gstreamer-0.10`; `#include <gst/gst.h>`;
  `gst_init(NULL,NULL)`; build pipeline (e.g. `videotestsrc` → `autovideosink`), `gst_bin_add_many`,
  `gst_element_link_many`, `gst_element_set_state(bin, GST_STATE_PLAYING)`.
- Prefer Qt Multimedia/QML `MediaPlayer`/`VideoOutput`/`Camera` on Qt 5; video/camera need
  `GRP::video` Aegis credential for DSP zero-copy playback.

## 6. Storing and managing application settings

- **Control Panel applet** = declarative settings page visible in system Settings:
  `.desktop` in `/usr/share/duicontrolpanel/desktops/` + XML UI description in
  `/usr/share/duicontrolpanel/uidescriptions/` (`libduicontrolpanel`, Platform API); values
  auto-stored in **GConf** (recommended; included in system backup), read via `libgq-gconf`.
- Qt 4 `libmeegotouch`/`QSettings` also possible.
- **Qt 5:** `duicontrolpanel`/GConf are Qt 4 Platform APIs — not part of qt5-harmattan. Use an
  in-app settings page: `QSettings` (INI) or JSON/SQLite under app data; mirror the Harmattan
  rules from `n9-design` (`core-ui-framework.md`): settings apply in real time, no Save button,
  group with dividers, don't duplicate in-main-UI controls.

## 7. Imagination Technologies (PowerVR) graphics tools

- PowerVR Insider developer programme (tools/samples) + Nokia Developer OpenGL ES examples.
  SGX530 = GLES 2.0, no 3D performance headroom — prefer simple 2D/QML scenes.

## 8. Integrating account management

- Accounts framework: provider plugins + service plugins; define service types via `.service`
  XML installed to `/usr/share/accounts/`; types: `calendar`, `e-mail`, `IM`, `ovinotifications`,
  `sharing`, `social.service`; APIs: Accounts-Qt, libaccounts-glib; passwords stored encrypted.
- **Qt 5:** Accounts-Qt/SignOn are not in the qt5-harmattan module list — design app-private
  sign-in unless verified.

## 9. Font sizes in different Harmattan releases

- Nokia Pure Text line heights: 24 px font → 25 px line (PR1.0/1.1) vs **32 px (PR1.2+)**;
  32 px font → 33 px vs **42 px**. Compatible approach: `lineHeightMode: Text.FixedHeight` with
  `lineHeight: font.pixelSize * 1.3` for wrapped text. Full type scale in `n9-design` →
  `references/typography-and-visual.md`.

## 10. Optimising application startup (page missing in mirror — index summary + Qt 5 practice)

- Index promises: dedicated **boosters**, **splash screen**, **single instance**.
- Reality on Qt 5 Harmattan: **applauncherd boosters cannot be used** (they preload Qt 4).
  Instead: compile QML in (`qtquickcompiler`), keep the first page light, lazy-load secondary
  pages, avoid heavy imports/JS at startup, show a **launch image** (content-free skeleton of the
  landing page, see `n9-design` `patterns-and-copy.md` §6), and enforce **single instance**
  (e.g. `QLocalServer`/`QLocalSocket` or D-Bus name registration: if a second launch happens,
  ask the first instance to raise its window and exit). Qt 5 apps start slower than Qt 4 system
  apps — design for a short, useful loading path.

---

## Developer Library map — what exists and where

| Section | Pages | Status for this skill |
|---|---|---|
| Harmattan overview | platform summary, architecture | background |
| **Essential concepts** | Developer offering overview; Application development framework; Multimedia APIs overview; **Application lifecycle** (Active/Minimised behaviour); **Anatomy of an application**; **Data storage** | read framework/anatomy; lifecycle & data storage matter for power/state design — Qt 5 equivalents: `Page.status`/`QQuickView` active state; QSettings/SQLite |
| **Getting started with Qt SDK** | install Qt SDK 1.2.x; configure device/emulator; Hello World; checking QEMU | Qt 4 SDK — modern equivalent in `n9-build` SKILL.md |
| **Developing for Harmattan** | Activating developer mode; Selecting the resource application class; Application updatability; Developing plain Qt/WebKit apps; Developer tools; Harmattan security (Aegis); Integrating event feed; Launching another application; Network connectivity; UI design; Using the device camera; Enabling swipe lock; Controlling rotation; Creating daemons; Localising applications; Using location and maps | developer mode/security/tools/UI used; rest are Qt 4 APIs unless noted; Qt 5 runtime lacks Events Feed, Qt Location, Maps, WebKit |
| **Publishing** | Packaging your application; Meeting Nokia Store entry requirements; Submitting to Nokia Store | packaging metadata valid; Nokia Store is dead → distribute via OpenRepos / `.deb` |
| **Best practices** | power, performance, IPC, QML tricks, shaders, GStreamer, settings, PowerVR tools, accounts, font sizes, app startup | **this file** |
| **Reference documentation** | Porting applications to Harmattan; Flashing tools (OneClickFlasher N950); Harmattan appendix to Debian Policy; Changes since Fremantle; General links; Glossary | packaging appendix & porting used |
| **Alternative development environments** | Harmattan Platform SDK (Scratchbox); MADDE terminal | historical; Qt 5 SDK uses MADDE sysroot only |

Everything above was read for this skill except the pages marked missing/empty in the mirror.
