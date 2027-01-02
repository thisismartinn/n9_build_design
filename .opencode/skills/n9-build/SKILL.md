---
name: N9 Harmattan Build (Qt 5 + TLS 1.3)
description: Use when building, packaging, deploying or troubleshooting apps for the Nokia N9 / N950 (MeeGo 1.2 Harmattan PR1.3) — especially Qt 5.15 Harmattan (zsavajji/qt5-harmattan), com.nokia.meego 2.0, mt-components, testing under qemu without a phone, Go or Rust static helper services, system notifications, modern web content (WebMee), armel .deb packaging, Aegis credentials/manifests, SDK/Docker setup, SSH deploy, TLS 1.3 (OpenSSL 3.5) networking, or the legacy Qt 4 / TLS 1.2 fallback.
metadata:
  version: "1.9.0"
---

# Building apps for the Nokia N9 (MeeGo Harmattan PR1.3)

Default target for new work: **Qt 5.15 on stock Harmattan** via
[`zsavajji/qt5-harmattan`](https://github.com/zsavajji/qt5-harmattan) — Qt Quick 2, the
`com.nokia.meego 2.0` components, and **QtNetwork with OpenSSL 3.5 / TLS 1.3** built in.
Qt 4.7.4 + `com.nokia.meego 1.1` is only a legacy fallback.

## Every app with a status bar: the clock stands still

**Seen on a real N9:** with `com.nokia.meego` on the Qt 5 runtime the status bar keeps the time from app
start. **Every app that shows the bar needs the workaround** (confirmed working on a phone): call the
bar item's private `queryPixmap` slot when the app becomes active, just after each minute while active
and when the bar reappears. Cause, C++ example and what to re-check after a runtime update:
`references/status-bar-clock.md`.

## Read these first

| File | What it covers |
|---|---|
| `references/qt5-harmattan-developing.md` | Verbatim official app-developer guide (`docs/developing.md` of qt5-harmattan, upstream commit `be68696e`, 20 Oct 2026; synced & hash-checked 31 Dec 2026): SDK, runtime debs, modules, build, run, package, Aegis credentials. Authoritative — re-check it when in doubt. |
| `references/tls.md` | TLS 1.3 in Qt 5 (no bundling needed), optional device-side TLS 1.2 patch (Qt 4/curl/apt), Qt 4 bundling fallback. |
| `references/best-practices.md` | **Nokia Best Practices for application development** distilled: power (wake-ups, heartbeat, dark colours, sensors), performance (measure-first, no memory copies/floats, IPC table), QML performance (minimal JS, Loader, `cacheBuffer`, actual-size images, compiled QML), shaders, GStreamer, settings/Control Panel/GConf → Qt 5 QSettings, accounts, font line heights, app startup (no boosters → launch image + single instance) + **full Developer Library section map**. |
| `references/api-map.md` | **API Topics & API Libraries** parsed from `treedata.js`: all 8 topics + 25 libraries (MeeGo API 9 / Nokia-specific 17), per-library descriptions, page URLs, and a **Qt 4 API → Qt 5.15 Harmattan availability matrix** (what the qt5-harmattan runtime ships vs what is Qt 4-only + fallbacks). |
| `references/mt-components.md` | **Meltemi components (`zsavajji/mt-components` v0.7)**: repo layout & modules, build (`QT5=<sdk> VERSION=0.7 scripts/package.sh`), phone install (`mt-showcase_0.7_armel.deb`, qt5 runtime ≥ 5.15.19-9), how to vendor `imports/` into your own app (addImportPath or qrc), SGX530/Qt 5.15 gotchas (`QSG_ATLAS_SIZE_LIMIT=1`, `qt.qml.connections=false`, D-Bus single instance), testing, Nokia copyright note. |
| `references/webmee.md` | **Modern web engine for the N9 (`zsavajji/webmee`)**: WPE WebKit 2.44.4 + Cairo + GPU compositing in a Qt 4.7.4/QML1 shell (`WebMee_0.3.1_armel.deb`), two-process/two-toolchain architecture + line protocol, device limits (SGX530, landscape framebuffer), state & known gaps (JS off by default, address-only tabs, single web process), build order + traps, packaging/Aegis/invoker, and **how apps can use it for web access** (standalone browser, URL hand-off, or reuse the engine protocol in your own shell — not a Qt 5 WebView). |
| `references/rust-on-harmattan.md` | **Rust on the N9**: why static `musl` (`armv7-unknown-linux-musleabihf`, `-C target-cpu=cortex-a8`) instead of glibc 2.10, musl.cc toolchain + `libatomic` recipe, published apps and what their authors say about phones, Qt UI ↔ Rust service over stdin/stdout lines or `127.0.0.1`, packaging/Aegis, limits of in-process Qt+Rust and pure-Rust GUI. |
| `references/pocketjs.md` | **PocketJS on the N9 (status)**: Rust `no_std` core + QuickJS UI runtime, what the closed PR #300 N9 port built (Qt 4 MeeGo Touch + GLES2, custom `armv7-nokia-n9-eabihf` target, ARMEL `.deb`), offline checks vs. missing hardware validation, why main's `linux-kms`/fbdev host doesn't fit Harmattan, and options to revive it or port to Qt 5.15. |
| `references/testing-without-a-phone.md` | **What can be checked without a device, and what cannot**: evidence levels and a verification record, faithful stand-ins, compiling every page against the real `com.nokia.meego` under qemu, driving taps and popups in a turned window, ARM unit tests, an old-kernel substitute, flood tests, a log a phone user can send, a self-test bundle for the phone. |
| `references/helper-process.md` | **A helper process behind the Qt UI**: Go 1.22.x on kernel 2.6.32, HTTP tunnelled through Qt, line-protocol robustness, plaintext sweep, size and memory budgets, crypto times on a real N9 (Go, Rust, ring, OpenSSL). |
| `references/status-bar-clock.md` | **The status bar clock stands still**: symptom, cause in the runtime source, workaround with a C++ example. |
| `references/audio.md` | Ogg/Opus voice messages: static decoder-only libopus, own Ogg reader, limits. |
| `references/notifications.md` | System notification with banner, sound and action through the session bus (`dbus-send`), seen on a real N9; own sound and silent profile (not verified). |
| `references/network-and-storage.md` | Qt re-sends POST/PUT by itself; what to keep queued; bounded sync responses; flash write rates; telling Wi-Fi from mobile data; shortening a user's wait on slow round trips. |
| `references/toolchain-and-packaging.md` | SDK build traps on Ubuntu 24.04, headless Nokia SDK install, `-lrt`, checking ARM packages from x86, stripping, `~test` versions. |
| `scripts/check-qml-qemu.sh` | Compiles QML files against the real `com.nokia.meego` under `qemu-arm-static` and flags name clashes. |
| `templates/hello-qt5/` | Minimal working qmake Qt 5 app (QML + `com.nokia.meego 2.0`, icon, `.desktop`, `.aegis`, `.pro`). Copy and rename. |
| `scripts/package-deb.sh` | Builds a gzip-compressed armel `.deb` with `digsigsums` and optional `_aegis`, exactly per the official recipe. |

Bundled repo extras: legacy Qt 4 TLS bundling guide = `references/qt4-tls12-bundling-guide.md`;
broader context = `docs/n9-meego-development-guide.md`, `docs/n9-2026-resources.md`,
`docs/meego-bb7-porting-prompt.md` (repo root `docs/`).

## Pitfalls that cost a phone round trip (read before coding)

Each was seen on a real N9 or reproduced under qemu, except item 5, which names its own source.
Details and fixes are in the references.

1. **An app `Theme` or `PageHeader` type is shadowed by the module's** — black screen. Prefix app
   types (`n9-design` → `references/qml-pitfalls.md` §1).
2. **One wrong property blanks the page**: `Page` has no `title`; `InfoBanner` and `Switch` have no
   `clicked`. Desktop tests cannot see it; run `scripts/check-qml-qemu.sh`.
3. **Invisible popups take taps**: a never-opened `QueryDialog` can fire `onAccepted`. Give dialogs
   `visible: status !== DialogStatus.Closed` and `InfoBanner` `visible: scale > 0`; never declare them
   inside a `Column`.
4. **Qt sends a POST or PUT again** when the connection drops; use a body device whose `reset()`
   returns false (`references/network-and-storage.md` §1).
5. **Go 1.24+ needs Linux 3.2**; the N9 runs 2.6.32. Pin 1.22.x (`references/helper-process.md` §1).
   From the Go release notes (`qemu-user` cannot test this); a 1.22.12 helper has run on a real N9.
6. **Host tests passing says nothing about the phone.** State the evidence level
   (`references/testing-without-a-phone.md` §1).
7. **The status bar clock stands still** in every app until refreshed (`references/status-bar-clock.md`).
8. **Ogg/Opus does not play** with the phone's decoders (likely: none for Opus); decode in the app
   (`references/audio.md`).

## 1. Non-negotiable facts

- Device: Nokia N9 (RM-696) / N950 (RM-680), **PR1.3** (40.2012.21-3), 1 GHz Cortex-A8, 1 GB RAM,
  **PowerVR SGX530 (OpenGL ES 2.0 only — no Qt 6/RHI, no WebGL2)**, 480×854 AMOLED.
- Qt 5 lives in **`/opt/qt5`** beside system Qt 4.7.4; it never replaces Nokia's packages.
  Runtime debs: `qt5-harmattan`, `qt5-meego-components`, `qt5-meego-inputcontext`
  (`qt5-harmattan` 5.15.19-9+ per mt-components; sample depends ≥ 5.15.19-6), optional `qt5-sample`.
- App QML imports: `import QtQuick 2.0`, `import com.nokia.meego 2.0` (PageStackWindow, Page,
  ToolBarLayout, ToolIcon, Label, TextField, Button, Switch, InfoBanner, Menu, MenuLayout,
  MenuItem, Dialog, QueryDialog, SelectionDialog, Sheet, PageHeader, ButtonRow, ButtonColumn,
  ScrollDecorator, Slider, ProgressBar, BusyIndicator…). `Page` has **no** `title`, and `CommonDialog`,
  `TabBar` and `ButtonLayout` are **not** types of this module. Meltemi extras: `mt-components` (`import QtQuickComponents.Mt 1.0`, `…Mt.Theme 1.0`,
  `import Savvy`, `import SPhone`).
- Available Qt 5 modules: QtQuick/QtQuickControls2, QtNetwork (OpenSSL 3.5, TLS 1.3), QtSensors,
  QtMultimedia (GStreamer 0.10; video/camera need `GRP::video`), QtGraphicalEffects, QtWebSockets,
  QtFeedback (ThemeEffect), QtPositioning (`Location`), QtBluetooth (classic, BlueZ 4 — no BLE),
  QtContacts read-only (`TrackerReadAccess`), QtDocGallery (`TrackerReadAccess`), image formats
  WebP/GIF/SVG/TIFF/TGA/ICO/ICNS/WBMP.
- **Not available in the Qt 5 runtime:** QtWebEngine/QtWebKit, Qt Location (maps), BLE, contact
  writes, WPA3 Wi-Fi. **Modern web content:** use **WebMee** (`zsavajji/webmee`) — WPE WebKit
  2.44.4 (Cairo/JIT/GPU compositing) wrapped in a Qt 4.7.4/QML1 shell that looks like the stock
  browser and renders flexbox/CSS grid/custom properties; it is a standalone browser app (no
  library/D-Bus/CLI URL API) — for embedded web reuse its engine protocol in your own shell;
  see `references/webmee.md`.
- **Rust:** static `musl` programs built with 1.100.1 run on a real N9 (1 Jan 2027); build a
  **static `musl` helper service** behind a Qt/QML UI
  (glibc 2.10.1 can't run stock dynamically linked Rust binaries); keep Rust in a separate
  process over stdin/stdout or `127.0.0.1` — see `references/rust-on-harmattan.md`.
  **PocketJS** (Rust + QuickJS UI runtime) has **no supported N9 target**: the N9 port
  PR #300 was built offline but closed unmerged and never tested on hardware — see
  `references/pocketjs.md`.
- **Go:** a static Go helper (`CGO_ENABLED=0 GOARCH=arm GOARM=7`) built with **1.22.12** runs on a
  real N9. Go 1.23 is the last release supporting kernel 2.6.32 — see
  `references/helper-process.md`.
- **System notifications:** the session-bus service `com.meego.core.MNotificationManager` showed a
  banner with sound on a real N9, called from an SSH shell; sending from an app is not tested — see
  `references/notifications.md`.
- **No applauncherd boosters / `invoker`** for Qt 5 apps (boosters preload Qt 4): the `.desktop`
  `Exec=` runs the binary directly. Cold starts are slower — accepted.
- Every app binary must be a real file under `/opt/<app>/…`; package is **armel**, **gzip**
  members (phone dpkg is 1.15), with `DEBIAN/digsigsums` and, when credentials are needed,
  an `_aegis` member.
- Aegis credentials (`name` → when): `GRP::video` (video playback via DSP, camera),
  `Location` (Qt Positioning), `TrackerReadAccess` (Contacts read, Document Gallery).
  Request only what you use; closed-mode phones + credentials are untested in the Qt 5 port.
- **API reference:** the Developer Library's **API Topics / API Libraries** trees live in
  <https://n9.mpw.sh/developers/html/treedata.js> (every leaf page resolves under
  `https://n9.mpw.sh/developers/html/…`; the tree root `main.html` is 404 there — use
  <https://mirror.ott.net/meego/html/main.html> or <https://n9.dy.fi/meego/html/main.html>).
  Full topic/library inventory + per-API Qt 4→Qt 5 availability: `references/api-map.md`.
- Never claim a path or flag that you have not seen in the references; verify against
  `references/qt5-harmattan-developing.md` or the repo.

## 2. Environment setup (cloud / Linux host)

Host requirements for the prebuilt SDK: **Linux x86-64, glibc ≥ 2.43 (built on Ubuntu 26.04)**,
`make rsync perl xz dpkg-deb ≥ 1.19 bash git curl` (plus `cmake ≥ 3.16` for CMake builds).

1. **Nokia Qt SDK 1.2.1 with Harmattan target (MADDE)** — always required (sysroot +
   `gendigsigsums`), normally `~/QtSDK` (or set `QT_SDK_PATH`; `MADDE_SYSROOT` separately).
   - Linux x86_64 offline installer mirrors:
     `https://n9.dy.fi/wp-content/uploads/2015/08/QtSdk-offline-linux-x86_64-v1.2.1.zip`
     or `https://katastrophos.net/symbian/mirrors/delight/SDKs/QtSdk-offline-linux-x86_64-v1.2.1.run`
     (more: `https://mrrosset.github.io/Symbian-Archive/SDKs-Langs.html`,
     Internet Archive `nokia_sdks_n_dev_tools`).
   - Install with only the Harmattan target. Validate:
     `ls ~/QtSDK/Madde/bin/mad ~/QtSDK/Madde/sysroots/harmattan_sysroot_10.2011.34-1_slim`.
2. **Qt 5 Harmattan SDK** from `https://github.com/zsavajji/qt5-harmattan/releases`
   (`qt5-harmattan-sdk-<ver>-linux-x86_64.tar.xz`). If no release asset is published, build it
   from source (needs `harmattan-toolchain` beside the checkout or `HARMATTAN_TOOLCHAIN`, and
   `git perl python3 pkg-config flex bison gperf meson ninja cmake rsync curl`):
   ```sh
   git clone https://github.com/zsavajji/qt5-harmattan
   git clone https://github.com/zsavajji/harmattan-toolchain   # next to it
   cd qt5-harmattan
   . scripts/env.sh
   scripts/fetch-sources.sh && scripts/build-toolchain.sh && scripts/build-deps.sh \
     && scripts/build-qt.sh && scripts/package.sh && scripts/package-sdk.sh
   ```
   (Long build; keep logs. `scripts/package.sh` also emits the phone runtime debs.)
3. **Unpack the Qt 5 SDK** and build its sysroot:
   ```sh
   tar xJf qt5-harmattan-sdk-<ver>-linux-x86_64.tar.xz
   qt5-harmattan-sdk-<ver>-linux-x86_64/scripts/setup-sysroot.sh   # ≈1.2 GB sysroot/
   ```
4. **Every build shell** must source the env: `. <sdk>/scripts/env.sh` — sets `WORK`, cross
   compiler, pkg-config. `WORK` unset ⇒ qmake prints `/sysroot` paths, CMake stops with
   "WORK is not set".
5. **Phone runtime (once):** copy `phone/*.deb` (or `deb/*.deb`) and install in ONE dpkg call:
   ```sh
   scp <sdk>/phone/*.deb user@<phone>:/home/user/MyDocs/qt5-debs/
   ssh user@<phone>   # then: devel-su  (default root password: rootme)
   dpkg -i /home/user/MyDocs/qt5-debs/*.deb
   dpkg -l 'qt5-*'    # expect ii; open "Qt 5 Sample" to verify keyboard/rotation/swipe
   ```
6. **Optional emulator/legacy path:** Qt 4 Qt SDK Simulator, `mpwsh/n9-build` Docker (Qt 4 only),
   `YZune/harmattan-qemu`. Do not use the Qt 4 Docker image to build Qt 5 apps.

## 3. Create the app skeleton

Copy `templates/hello-qt5/` to the project and rename (`hello-qt5` → app id, lowercase, no
underscores). Minimum pieces:

```
<app>/
├── <app>.pro            # or CMakeLists.txt — see templates
├── main.cpp             # QGuiApplication + QQuickView, showFullScreen()
├── main.qml             # PageStackWindow { ... } — qrc:/main.qml
├── qml.qrc              # resources, prefix "/"
├── <app>.desktop        # Exec=/opt/<app>/bin/<app>  (direct, not invoker)
├── <app>80.png          # 80×80 icon → /usr/share/icons/hicolor/80x80/apps/
└── <app>.aegis          # only if credentials needed (else omit or empty)
```

- QML is compiled into the binary: `CONFIG += qtquickcompiler` + `RESOURCES += qml.qrc`
  (qmake) or `find_package(Qt5 5.15 REQUIRED COMPONENTS Quick QuickCompiler)` +
  `qtquick_compiler_add_resources` (CMake). **Always** compile QML — runtime compilation
  takes seconds on the phone and writes to flash.
- `main.cpp`: `QGuiApplication app(argc, argv); QQuickView view;
  view.setSource(QUrl(QStringLiteral("qrc:/main.qml"))); view.showFullScreen(); return app.exec();`
  (set `view.setResizeMode(QQuickView::SizeRootObjectToView)` only if you need it; the sample
  does not). `showFullScreen()` is mandatory: Harmattan apps own the whole screen and
  `PageStackWindow` draws the status bar.
- Qt 5 qmake `.pro`:
  ```qmake
  TEMPLATE = app
  TARGET = <app>
  QT += quick
  QT += network          # only if networking / TLS
  CONFIG += qtquickcompiler c++17
  SOURCES += main.cpp
  RESOURCES += qml.qrc
  target.path = /opt/<app>/bin
  INSTALLS += target
  ```
- Optional Meltemi UI (`zsavajji/mt-components` v0.7): it is a showcase + **vendored QML module
  library**, not a runtime deb. Copy the needed `imports/` modules, add the import path
  (`view.engine()->addImportPath(appDir + "/../imports")`, like the showcase) and
  `import QtQuickComponents.Mt 1.0` (+ `.Style`/`.Theme`); runtime deps stay
  `qt5-harmattan`/`qt5-meego-components`/`qt5-meego-inputcontext` **≥ 5.15.19-9**. Copy the
  showcase's SGX530/Qt 5.15 flags (`QSG_ATLAS_SIZE_LIMIT=1`, `qt.qml.connections=false`,
  D-Bus single-instance) and keep Nokia's copyright headers. Full guide:
  `references/mt-components.md`.
- CMake toolchain: `-DCMAKE_TOOLCHAIN_FILE=$WORK/cmake/harmattan-qt5.cmake`.

## 4. Build

```sh
. <sdk>/scripts/env.sh
$WORK/host/bin/qmake <app>.pro && make -j$(nproc)        # qmake
# or
cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE=$WORK/cmake/harmattan-qt5.cmake && cmake --build build
```
Output: hard-float Cortex-A8 binary with `DT_RPATH=/opt/qt5/lib` and `/lib/ld-linux.so.3`.
Prebuilt SDK needs host glibc ≥ 2.43; on older hosts build the SDK from source.

## 5. Run on the phone

```sh
scp <app> user@<phone>:/home/user/
ssh user@<phone> '. /tmp/session_bus_address.user; DISPLAY=:0 /home/user/<app>'
```
The session-bus address is what lets the app reach the **stock keyboard** (Maliit input context).
For iterative dev, `scripts/deploy-dev.sh` / `scripts/run-page.sh` style flows or `mt-components`'
`scripts/deploy.sh` (→ `/home/user/mtc`, `scripts/run.sh …`) are good models.

### Without a phone

```sh
scripts/check-qml-qemu.sh <sdk> qml/pages/*.qml     # real com.nokia.meego under qemu-arm-static
```

It catches unknown types and properties and type-name clashes, not behaviour. For taps, popups and
page transitions drive the pages with `qmltestrunner` under qemu:
`references/testing-without-a-phone.md`.

## 6. Package (Debian `.deb`)

Use `scripts/package-deb.sh` (see `--help`) or follow the official recipe:

```sh
APP=<app> VERSION=1.0.0
S=$(mktemp -d)/$APP
install -D -m755 build/$APP                     "$S/opt/$APP/bin/$APP"
install -D -m644 $APP.desktop                   "$S/usr/share/applications/$APP.desktop"
install -D -m644 ${APP}80.png                   "$S/usr/share/icons/hicolor/80x80/apps/${APP}80.png"
mkdir -p "$S/DEBIAN"
cat > "$S/DEBIAN/control" <<EOF
Package: $APP
Version: $VERSION
Architecture: armel
Maintainer: Your Name <you@example.com>
Installed-Size: $(du -sk --exclude=DEBIAN "$S" | cut -f1)
Section: user/other
Priority: optional
Depends: qt5-harmattan (>= 5.15.19-6), qt5-meego-components (>= 5.15.19-6), qt5-meego-inputcontext (>= 5.15.19-6)
Description: One-line summary
 A longer description, each line indented by one space.
EOF
# closed-mode phones check the origin signature sums (MADDE tool):
perl "$QT_SDK_PATH/Madde/madbin/gendigsigsums" -o com.nokia.maemo "$S.digsigsums" "$S"
mv "$S.digsigsums" "$S/DEBIAN/digsigsums"
dpkg-deb --root-owner-group -Zgzip --build "$S" ${APP}_${VERSION}_armel.deb
# Aegis credentials, only if the app requests some:
cp $APP.aegis _aegis && ar q ${APP}_${VERSION}_armel.deb _aegis
```
- `Depends` must be raised to `5.15.19-9` when using features/runtime that require it (mt-components
  docs) — check the installed runtime version.
- `.desktop` (direct Exec, no invoker):
  ```ini
  [Desktop Entry]
  Type=Application
  Name=<Pretty Name>
  Exec=/opt/<app>/bin/<app>
  Icon=/usr/share/icons/hicolor/80x80/apps/<app>80.png
  X-Window-Icon=
  X-HildonDesk-ShowInToolbar=true
  X-Osso-Type=application/x-executable
  ```
- Aegis manifest format (copied to `_aegis`; binary path must match):
  ```xml
  <aegis>
    <request>
      <credential name="GRP::video" />
      <for path="/opt/<app>/bin/<app>" />
    </request>
  </aegis>
  ```
  If both `GRP::video` and others are needed, add one `<credential …/>` per credential in the same
  `<request>`.
- **Install app:** copy `.deb` to phone, `devel-su`, then `dpkg -i <app>_<ver>_armel.deb`
  (open/developer-mode phone). If Aegis rejects credentials, use the Aegis-install hack
  (`aegis-dpkg -i …`) — see `docs/n9-2026-resources.md` (bundled in this repo).
- Exact reference implementation of packaging (including video-app Aegis example):
  `references/qt5-harmattan-developing.md` §7.

## 7. TLS

### Qt 5 app — TLS 1.3 is built in (primary path)
`qt5-harmattan`'s QtNetwork uses **OpenSSL 3.5 with TLS 1.3**; certificates are verified against
current Mozilla roots in **`/opt/qt5/ssl/certs`**, then the phone's own store.
- Add `QT += network` (qmake) / `find_package(Qt5 5.15 REQUIRED COMPONENTS Network)` (CMake);
  QML: `import QtNetwork 5.15` if needed.
- Use `QNetworkAccessManager` / `QSslSocket` normally. **Do not** bundle OpenSSL 1.0.2u or copy
  `libQtNetwork.so.4` into a Qt 5 app, and do not apply the Qt 4 TLS bundling guide to Qt 5.
- Log/inspect at startup: `qDebug() << QSslSocket::sslLibraryVersionString();` and after a
  request `reply->sslConfiguration().sessionProtocol()`; verify TLS 1.2/1.3 works with a small
  diagnostic to e.g. `https://example.com` (expect HTTP 200, `TlsV1_3` or `TlsV1_2`).
- Certificate errors: inspect `QSslError`; do not disable verification in shipped code. See
  `references/tls.md` for snippets and a checklist.

### Optional device-side TLS 1.2 patch (system Qt 4 / libcurl3 / apt-get only)
Only if the user wants system-level TLS 1.2 (or a Qt 4 app needs it). It is **orthogonal** to Qt 5.
- Tarball: `https://wunderwungiel.pl/MeeGo/files/TLS%201.2%20for%20N9.tar.gz`
  — **21,317,056 bytes**, sha256 `6881bd4e1b899d8fbf37407e234dc1479c81db908d6a8381ede46efd298358a6`.
- Requires **PR 1.3**. Order matters: 1) `wunderw-perl-opt_5.38.0-1_armel.deb`
  2) `openssl-local_1.0.2u_armel.deb` (OpenSSL 1.0.2u → `/usr/local/ssl`) 3) all `packages/*.deb`
  (rebuilt `libqt4-network`, `libcurl3`, `libsasl2*`, `libcryptsetup*`, `libaccounts-glib*`,
  `libsignoncrypto-qt`, `aegis-*`) 4) reboot. Install with `aegis-dpkg -i` or
  `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i` (never plain `dpkg -i` on stock Aegis).
- **Never run this on a phone without explicit user approval**; verify hash first; document the
  README.txt uninstall steps. Details in `references/tls.md`.

### Qt 4 legacy fallback only
Qt 4.7.4 + `com.nokia.meego 1.1` needs the bundling approach in
`references/qt4-tls12-bundling-guide.md` (OpenSSL 1.0.2u + patched `libQtNetwork.so.4.7.4` +
`cacert.pem` under `/opt/<app>/lib`, RPATH, `postinst` symlink, `ldd` verification).

## 8. Performance, power and startup (Nokia Best Practices — full detail in `references/best-practices.md`)

- **Power:** no busy-polling — wait for events; only work when strictly necessary; stop timers
  when not visible; minimise **wake-ups** (merge timers, align to system heartbeat, longest
  intervals); batch network sessions (more conservative on 3G, handle offline); prefer **dark
  colours** (AMOLED); sensors at minimum service level, off when not needed. Tools: Energy
  Profiler, PowerTOP.
- **Performance:** measure first, realistic test cases, one change at a time, measure after.
  Avoid memory copies (slow on OMAP3), floats in hot loops, heavy JS per frame, deep QML
  hierarchies, multiple views/engines, unused imports, `qDebug`/regex construction in hot paths.
  Minimal IPC (table + rules in the reference: point-to-point for one consumer, pass a path to
  a temp file for many, no big D-Bus arrays).
- **QML:** thin JavaScript, logic in C++/`WorkerScript`; **compile QML**
  (`qtquickcompiler`); `Loader` for lazy pages; `ListView.cacheBuffer`; images at actual size
  (`sourceSize`); split QML per logical screen; keep startup imports minimal.
- **Startup:** Qt 5 apps **cannot use applauncherd boosters** — compiled QML + light first page
  + launch-image skeleton (see `n9-design`) + **single-instance** enforcement (`QLocalServer`
  or D-Bus name: raise the existing window on second launch, then exit).
- **APIs that are Qt 4-only:** QmSystem/Qt Mobility heartbeat & battery, Control Panel applets
  (libduicontrolpanel)/GConf, Accounts-Qt/SignOn, Transfer UI, Events Feed, Qt Location, Qt
  WebKit (for a system notification over D-Bus see `references/notifications.md`). On Qt 5 use the runtime's documented modules (`qt5-harmattan` guide) and in-app
  fallbacks: `Qt.application.active`, QtSensors start/stop, `QSettings`/JSON/SQLite, app-private
  sign-in, in-app progress/cancel.

## 9. Verification checklist (run before reporting done)

- [ ] `qmake`/`cmake` build exits 0; QML compiled in (`qtquickcompiler` / `QuickCompiler`).
- [ ] `dpkg-deb -c` shows `/opt/<app>/bin/<app>`, `/usr/share/applications/<app>.desktop`,
      `/usr/share/icons/hicolor/80x80/apps/<app>80.png`; `_aegis` is present when needed
      (`ar t <deb>` lists `_aegis`, `dpkg-deb -I` shows `Package`/`Depends`).
- [ ] `dpkg-deb -I` → `Architecture: armel`, `Depends` includes the three `qt5-*` runtime packages;
      members are gzip (no zstd/xz).
- [ ] No Qt 4 imports/libs in the app (`readelf -d` on the built binary: RPATH `/opt/qt5/lib`, no
      `NEEDED` `libQt*.so.4`; `ldd` cannot read ARM binaries on an x86 host).
- [ ] Every QML file passes `scripts/check-qml-qemu.sh`; static helpers show `statically linked` in
      `file` and are `-rwxr-xr-x` in `dpkg-deb -c`.
- [ ] QML imports only from the supported Qt 5 modules + `com.nokia.meego 2.0` (+ vendored Mt).
- [ ] TLS diagnostic logs OpenSSL 3.5 / TLS 1.2 or 1.3 and an HTTPS request succeeds.
- [ ] On device (if available): installs, launches from app grid, full-screen + status bar,
      keyboard works, rotates, swipe-to-home returns, closes from switcher; screenshot/exit status.
- [ ] If no device: say "not tested on device", say what was run on the host and under qemu, and give
      exact copy/install/run commands for the user.

## 10. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `WORK is not set`, qmake paths under `/sysroot` | Source `<sdk>/scripts/env.sh` in the shell. |
| `cmake` stops with "WORK is not set" | Same; or point `CMAKE_TOOLCHAIN_FILE=$WORK/cmake/harmattan-qt5.cmake`. |
| Prebuilt SDK won't run on host | Host glibc < 2.43 → build SDK from source (Ubuntu 26.04 recommended) or use a newer image. |
| `gendigsigsums` not found | `QT_SDK_PATH` unset/wrong; tool is `$QT_SDK_PATH/Madde/madbin/gendigsigsums`. |
| `.deb` install fails on phone | gzip members (`-Zgzip`), armel arch, Depends on qt5 runtime installed; on Aegis phones use `aegis-dpkg -i`. |
| App installed but won't start / "Operation not permitted" | Aegis: needs Aegis hack / `aegis-dpkg -i`, proper `_aegis` path `/opt/<app>/bin/<app>`. Closed-mode + credentials unsupported by port. |
| Black screen, theme values `undefined` | An app type has a module type's name (`Theme`, `PageHeader`): `n9-design` → `references/qml-pitfalls.md` §1. |
| Blank page; log says `non-existent property` or `is not a type` | Real component differs from the assumed or stand-in one: `scripts/check-qml-qemu.sh`; `qml-pitfalls.md` §2–5. |
| Taps trigger invisible actions, or rows overlap | Popups stay visible when closed or sit in a `Column`: `qml-pitfalls.md` §6–8. |
| Server receives uploads twice | Qt's automatic resend: `references/network-and-storage.md` §1. |
| Helper does not start on the phone | Not executable (`dpkg-deb -c`), not static, or a Go release newer than 1.23: `references/helper-process.md` §1. |
| `undefined reference to 'clock_gettime'` | Link `-lrt` (glibc 2.10): `references/toolchain-and-packaging.md` §3. |
| Keyboard doesn't appear | Launched without session bus aside: run `. /tmp/session_bus_address.user; DISPLAY=:0 /opt/<app>/bin/<app>`. |
| Slow first start | QML not compiled in — add `qtquickcompiler`, rebuild. Also expected: no Qt 5 boosters. |
| Camera/video fails to open | Missing `GRP::video` credential in `_aegis` (append with `ar q` after `dpkg-deb`). |
| Positioning returns `AccessError` | Missing `Location` credential. |
| Contacts read fails `PermissionsError` | Missing `TrackerReadAccess` credential. |
| Status bar clock does not move | `MWindowState::active()` is never set in the Qt 5 port: `references/status-bar-clock.md`. |
| Ogg/Opus audio does not play | No Opus decoder (likely): static libopus in the app, `references/audio.md`. |
| TLS error in Qt 5 app | Runtime not installed / `QT += network` missing / wrong Qt used; check `/opt/qt5/ssl/certs`; log `QSslSocket::sslLibraryVersionString()`. |
| App needs modern web content / a WebView | Qt 5 runtime has no WebView/QtWebKit/QtWebEngine. Use **WebMee** as the browser app, or reuse its engine protocol + XComposite→GLES2 texture approach in your own shell (`references/webmee.md`); simple links go to the stock browser (needs TLS 1.2 patch). Do not promise an embedded WebView in a Qt 5 app. |
| App cannot use maps/BLE | Not provided by this Qt 5 runtime — choose a QML tile view (e.g. `n9-osmkarte` approach); BLE is unsupported by BlueZ 4 (classic Bluetooth only). |
| Need Rust / crypto / protocol library in the app | Build a **static Rust helper** for `armv7-unknown-linux-musleabihf` (musl.cc cross toolchain for C deps, `-C target-cpu=cortex-a8`, link `libatomic` for OpenSSL 3) and talk to it from C++/QML via `QProcess` lines or `127.0.0.1`; do not use a stock dynamically linked rustup binary (glibc 2.10.1). Recipe: `references/rust-on-harmattan.md`. |
| Want PocketJS or a JS/TS UI runtime | Not supported on the N9: PocketJS PR #300 built offline but closed unmerged (never device-tested); no N9 host in main. Port/revive or stay on Qt 5.15 QML — details in `references/pocketjs.md`. |

## 11. Do not

- Do not use Qt 6, QML 2 imports, QtWebEngine, Qt Location, Qt Quick Controls 2 *for native look*
  (use `com.nokia.meego 2.0`; Controls 2 exists but doesn't match Harmattan), or widgets.
- Do not launch Qt 5 apps through `invoker` or expect applauncherd boosting.
- Do not bundle Qt 4 `libQtNetwork.so.4`/OpenSSL 1.0.2u into Qt 5 apps.
- Do not install the device TLS 1.2 patch, flash, or modify system packages without explicit consent.
- Do not copy Meltemi/Nokia artwork or QML without keeping Nokia's copyright/licence notices
  (mt-components `imports/` is Nokia's original material).
- Do not invent QML component names or members — check the module's `qmldir` and `.qml` files in the
  SDK sysroot (`opt/qt5/qml/com/nokia/meego/`) or mt-components' `qmldir` before using them.
- Do not report host or qemu results as phone results.
- Do not dynamically link a standard rustup GNU-target Rust binary on the N9 (glibc 2.10.1) —
  build static `musl` helpers (`references/rust-on-harmattan.md`).
- Do not present PocketJS as a ready N9 app framework — PR #300 is closed, unmerged and
  untested on hardware (`references/pocketjs.md`).
