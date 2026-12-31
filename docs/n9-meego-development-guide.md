# MeeGo 1.2 Harmattan (Nokia N9) — Development Guidelines & Toolchain (2026)

> Companion to `NOKIA-N9-2026-RESOURCES.md`. Everything below was checked live on 30 Dec 2026.
> Official docs are from 2012 (Developer Library v1.0.0.20120424), but they are fully mirrored and still the authoritative reference. Modern build tooling lives in the community repos listed in §4.

---

## 1. Start here — the documentation (all mirrored, all live)

| What | Link | Notes |
|---|---|---|
| **n9.mpw.sh developer archive** (best entry point) | https://n9.mpw.sh/developers/ | Portal: full dev docs, UX guidelines, CoreUI Toolkit 1.6, icon templates. Mirrored Oct 2025. |
| **Full Harmattan Developer Library** (mirror) | https://n9.mpw.sh/developers/html/guide/html/Developer_Library_MeeGo_1.2_Harmattan_Developer_Library.html | Every page Nokia published: overview, concepts, getting started, tools, security/Aegis, best practices, porting, packaging, Platform SDK, MADDE. |
| Developer Library (alternate mirror) | https://katastrophos.net/harmattan-dev/html/guide/html/Developer_Library_MeeGo_1.2_Harmattan_Developer_Library.html · https://n9.dy.fi/meego/html/guide/html/Developer_Library_MeeGo_1.2_Harmattan_Developer_Library.html | Same tree, handy if one host is down. |
| **MeeGo 1.2 Harmattan API reference** (Qt 4.7.4, Qt Mobility 1.2, Qt Quick Components, MeeGo Touch, QtWebKit, GStreamer, PulseAudio, Accounts, QmSystem…) | https://mirror.ott.net/meego/html/main.html · https://n9.dy.fi/meego/html/main.html · https://katastrophos.net/harmattan-dev/html/main.html | API topics + library index. |
| **Qt Quick Components docs** (`import com.nokia.meego 1.1`) | https://n9.mpw.sh/developers/html/qt-components/qt-components.html (tutorial: `…/qt-components-meego-simpletutorial.html`) | PageStackWindow, Page, ToolBarLayout, ToolIcon, dialogs, etc. |
| **Nokia N9 UX Guidelines** (2011) | https://n9.mpw.sh/developers/ux/ · https://n9.dy.fi/meego/UX/pages/Harmattan_UI.html · https://aresluna.org/ui-style-guides/Nokia/Nokia%20N9%20UX%20Guidelines%20(2011)/ | Swipe model, Home/Events/Open apps views, component library, motion, sound. |
| **CoreUI Toolkit 1.6** (buttons, indicators, controls) | https://n9.mpw.sh/developers/ux/NokiaN9_CoreUI_Toolkit_1.6.zip | Original Nokia developer UI kit. |
| **Launcher icon templates + icon guidelines** | https://n9.mpw.sh/developers/ux/NokiaN9_Icon_Templates.zip | Photoshop templates + icon spec. |
| Qt SDK 1.2 docs (Qt Creator, Qt Simulator, Qt 4.7 era) | https://doc.qt.io/archives/sdk-1.2/index.html | For the Qt side of the SDK. |
| MeeGo/Maemo channel (Telegram, app + dev drops) | https://t.me/maemomeegoapps · community chat: https://t.me/meefamily | Where new N9 tooling gets announced. |

Key pages you will keep coming back to:
- Developing for Harmattan (index): `…/guide/html/Developer_Library_Developing_for_Harmattan.html`
- Application development framework (UI framework choice): `…/guide/html/Developer_Library_Essential_concepts_for_Harmattan_developers_Application_development_framework.html`
- Developer tools (on-device + emulators): `…/guide/html/Developer_Library_Developing_for_Harmattan_Developer_tools.html`
- Harmattan security / Aegis: `…/guide/html/Developer_Library_Developing_for_Harmattan_Harmattan_security.html` (+ `…_Security_guide.html`)
- Harmattan Appendix to the Debian Policy Manual: `…/guide/html/Developer_Library_Reference_documentation_Harmattan_Appendix_to_the_Debian_Policy_Manual.html`
- Packaging your application: `…/guide/html/Developer_Library_Publishing_Packaging_your_application.html`
- Porting applications to Harmattan: `…/guide/html/Developer_Library_Reference_documentation_Porting_applications_to_Harmattan.html`
- UI design in Harmattan apps: `…/guide/html/Developer_Library_Developing_for_Harmattan_UI_design_in_Harmattan_applications.html`
- Creating daemons: `…/guide/html/Developer_Library_Developing_for_Harmattan_Creating_daemons.html`
- MADDE terminal guide: `…/guide/html/Developer_Library_Alternative_development_environments_MADDE_terminal_user_guide.html`
- Platform SDK (Scratchbox) guide: `…/guide/html/Developer_Library_Alternative_development_environments_Platform_SDK_user_guide.html`
- Getting started with Qt SDK: `…/guide/html/Developer_Library_Getting_started_with_Harmattan_using_Qt_SDK.html`

---

## 2. Platform baseline — what you are targeting

| Area | Harmattan (N9/N950, PR1.3) |
|---|---|
| OS | MeeGo 1.2 Harmattan, kernel 2.6.32, glibc 2.10.1, GCC 4.4 (EABI `arm-none-linux-gnueabi`, ARMv7-A, NEON, hard-float) |
| Primary framework | **Qt 4.7.4** (+ Qt Quick 1.1 / QML, QtDeclarative) |
| Recommended UI | **Qt Quick Components** (`com.nokia.meego 1.1`) — native Harmattan look; alternative: **MeeGo Touch** (`libmeegotouch`, C++ on QGraphicsView); also QtWebKit (HTML apps), OpenGL ES 2.0 |
| Discouraged | QWidget (too small for touch), plain Qt Quick or QGraphicsView without a wrapper — default orientation is landscape, portrait requires full-screen (no status bar), virtual keyboard is landscape-only |
| Mobile APIs | **Qt Mobility 1.2** (location/maps, camera, sensors, system info, NFC, messaging, contacts, multimedia) |
| Other stable APIs (MeeGo API) | QtWebKit 2.1, GStreamer 0.10 + GLib, PulseAudio, Telepathy-Qt4, EGL 1.4, OpenGL ES 1.1/2.0 |
| Nokia-specific APIs | Qt Quick Components (+ Extras), MeeGo Touch, QmSystem (battery/display/sensors/device mode), QtGames API, Accounts-Qt, SignOn, Events Feed, Notification API, NDEF push, Transfer UI, QtSparql |
| API stability | "MeeGo API" subset is binary-compatible across Harmattan updates. "Platform API" (incl. MeeGo Touch) may change between updates. `libmeegotouch` is in the Harmattan source release / `nemomobile-graveyard/libmeegotouch`. |
| Hardware | 1 GHz TI OMAP3630 (Cortex-A8), 1 GB RAM, PowerVR SGX530 (GLES 2.0), 480×854 AMOLED, no JVM (J2ME via phoneME) |

**Porting tip (from the docs):** rather than porting a UI, reimplement it with Qt Quick Components. Keep the C++ logic; expose it to QML via `QDeclarativeContext`/QML plugins. Touch targets ≥ 70 px; design for swipe navigation.

---

## 3. Harmattan UI & interaction rules (must-know guidelines)

From UI design guide + Nokia N9 UX Guidelines:

- **Screen layout**: Status Bar (off-limits to apps) → optional Header Bar → content area → Bottom Toolbar (Back bottom-left, Menu bottom-right when present). Portrait is 480×854; apps handle rotation automatically when using Qt Quick Components.
- **The Swipe**: a swipe from **any screen edge** returns to Home / the previous home view (Events, Applications, Open Applications). Therefore **never use edge-swipe/drag-from-edge gestures** in your app — use **flick** inside the content instead. Games can disable swipe via **swipe lock**, but must then provide an on-screen close/minimise control.
- **No close buttons**: apps are closed by swipe-down or from the task switcher (Open Applications view).
- **Home = three views**: Events (notifications + event feed with deep links), Applications (4-column icon grid, long-press to rearrange), Open Applications (thumbnails, 3×3 or 2×2 pinch, long-press to remove).
- **Not a spec**: the UX guidelines describe intent; accessibility = general rules (contrast, font size).
- **Events feed**: push events to the Events view via the Events Feed API — they must deep-link into the app and the user must be able to remove them manually.
- **Rotation**: control via Qt Quick Components (`Screen` orientation), `QmSystem`/MeeGo Touch or `QOrientationSensor`; see "Controlling rotation".
- **Themes/icons**: launcher icon spec + icon templates; theme architecture supports custom icon sets.
- **Resource Policy Framework**: declare your **resource application class** (call, camera, media player, navigator, game) so the device gives your app the right resources/mode.
- **Localisation**: `Name[xx]`, `XSBC-Maemo-Display-Name-xx_XX`, `XB-Description-xx_XX` in `.desktop` / `control`.

---

## 4. Toolchains — pick one of these four paths

### A. Classic Qt SDK 1.2.1 with Harmattan target (what the docs describe)
- Component chain: **Qt Creator** IDE + **MADDE** backend (cross-compiler wrappers, sysroot, device/QEMU runtimes) + **Qt Simulator** (host) + Harmattan **QEMU emulator** target + **SDK Connectivity** on the phone.
- Sysroot path in examples: `~/QtSDK/Madde/sysroots/harmattan_sysroot_10.2011.34-1_slim`.
- Offline installers (Linux x86_64 / Windows x86; Mac dmg exists too). The Linux x86_64 zip is
  788,370,426 bytes (about 788 MB), sha256
  `7025d1d6e7d83b5ded610290519b0fae2fc825dcb1fb86790266bd4a2313a99b` (checked 1 Jan 2027; other
  sizes not checked):
  - Write-up + links: https://n9.dy.fi/2015/08/install-qtsdk-1-2-1-with-the-offline-installer/
  - Direct (n9.dy.fi copies): `https://n9.dy.fi/wp-content/uploads/2015/08/QtSdk-offline-linux-x86_64-v1.2.1.zip` · `https://n9.dy.fi/wp-content/uploads/2015/08/QtSdk-offline-win-x86-v1_2_1.zip`
  - Other mirrors: https://katastrophos.net/symbian/mirrors/delight/SDKs/ (Mac dmg, Linux run, Win exe) · https://mrrosset.github.io/Symbian-Archive/SDKs-Langs.html · Internet Archive `nokia_sdks_n_dev_tools`.
- Connect to device: Developer mode → **SDK Connectivity** shows IP + password → Qt Creator `Tools → Options → Linux Devices` → add "Device with MADDE support" → generate SSH key, upload with the deploy password.
- Qt Creator project layout: `qtc_packaging/debian_harmattan/{control,changelog,compat,rules,copyright,manifest.aegis,<app>.desktop}`.
- Alternative old-school: **Harmattan Platform SDK** (Scratchbox, `create-project`, Xephyr `480x854x16`) or MADDE CLI (`mad pscreate -t simple hello`, `mad` build, `dpkg-buildpackage -rfakeroot`). See the Platform SDK / MADDE guides.

### B. Modern Docker build (recommended in 2026) — `mpwsh/n9-build`
- Repo: https://github.com/mpwsh/n9-build · image: https://hub.docker.com/r/mpwsh/n9-build (`qtsdk-1.2.1`, ~800 MB, Ubuntu 20.04 + Qt SDK 1.2.1 + MADDE target `/opt/QtSDK`)
- Site/guides: https://n9.mpw.sh/ · example project: https://github.com/mpwsh/n9-sensorscope (complete GitHub Actions release workflow)
- One script `n9` handles build + deploy:
  ```bash
  sudo install -m 0755 n9.sh /usr/local/bin/n9
  n9 setup --device 192.168.2.15     # copies dev key (USB IP usually 192.168.2.15; Wi-Fi varies)
  n9 build --path .                  # .deb -> build/<app>_<version>_armel.deb (Docker or local /opt/QtSDK)
  n9 send  --path . --device 192.168.2.15
  n9 run   --path . --device 192.168.2.15
  n9 ssh   --device 192.168.2.15
  ```
- Expected project: `<app>.pro`, `main.cpp`, `qtc_packaging/debian_harmattan/{control,changelog,rules,compat,copyright,manifest.aegis,<app>.desktop}`.
- CI: `docker run --rm -v "$PWD:/work" -w /work mpwsh/n9-build n9 build --path /work`.
- Caveat: packages requesting Aegis capabilities (sensors, location, network, cellular) only install fully on **Aegis Open Mode** / with the Aegis hack — see §5.

### C. Modern C++ (GCC 14) cross toolchain — `zsavajji/harmattan-toolchain`
- Repo: https://github.com/zsavajji/harmattan-toolchain (Sep 2026, MIT): **GCC 14.2.0 + binutils 2.42**, `arm-none-linux-gnueabi`, ARMv7-A + NEON, hard-float. Gives C++17/20 on the N9 instead of Nokia's GCC 4.4.
- Needs **Nokia's Qt SDK 1.2.1 sysroot** (`~/QtSDK/Madde/sysroots/harmattan_sysroot_10.2011.34-1_slim`; `sysroot.sh` builds a patched copy).
- Usage:
  ```sh
  cmake -S myapp -B build -DCMAKE_TOOLCHAIN_FILE=<toolchain>/harmattan.cmake
  cmake --build build
  # manual:
  <toolchain>/cross/bin/arm-none-linux-gnueabi-g++ --sysroot=<toolchain>/sysroot \
    -march=armv7-a -mtune=cortex-a8 -mfpu=neon -mfloat-abi=hard -mthumb \
    -Wl,--dynamic-linker,/lib/ld-linux.so.3 -o hello hello.cpp
  ```
- Gotchas: phone only has `/lib/ld-linux.so.3` (pass `--dynamic-linker`); phone `libstdc++` is GCC 4.4's → link `-static-libstdc++ -static-libgcc` or ship newer `libstdc++.so.6`/`libgcc_s.so.1` with RPATH; glibc is 2.10.1 (e.g. `accept4()` fails with ENOSYS).

### D. Real-world community patterns (copy these repos)
- **smatkovi** (most prolific 2025/26 Harmattan dev) — typical anatomy:
  - Qt 4.7 / QML 1 UI (`com.nokia.meego`) + **static Rust/musl helper daemon** speaking HTTP on `127.0.0.1` for anything needing modern TLS, crypto, heavy parsing (e.g. `n9-osmkarte`: QML UI ↔ `osm-dienst` over stdin/stdout lines; `fluesterwind`, `harbour-briar`, `harbour-whatsapp-meego`).
  - Repo conventions: `tools/cross.env` (cross settings), `tools/build-deb.sh`, `tools/build-meego.sh`, `tools/install-meego.sh` (deploys via `N9_HOST=…`, runs **`aegis-dpkg -i`**), `N9_JUMP` for ssh jump host.
  - Key repos: https://github.com/smatkovi/n9-osmkarte · https://github.com/smatkovi/fluesterwind · https://github.com/smatkovi/harbour-briar · https://github.com/smatkovi/harbour-whatsapp-meego · https://github.com/smatkovi/n9-nightcam · https://github.com/smatkovi/n9-fotoschliff · https://github.com/smatkovi/wget-n950
- **IarChep** — CMake + Conan builds on the same Qt SDK; `./configure n9 && make -C build-n9`; bundles modern OpenSSL 3 under `/opt/<app>`:
  - https://github.com/IarChep/MeeTube (`CLAUDE.md` + `debian/` + `configure`), https://github.com/IarChep/MeeShopGUI, https://github.com/IarChep/innertube-cpp, https://github.com/IarChep/baileys-cpp
- **WunderWungiel** — modern opt-prefixed base packages (`WunderN9` repo), `Package-Manager-Hack`, `phoneMECreator`, TLS patch. https://github.com/WunderWungiel
- **ReN9-MeeGo** — building Harmattan rootfs/arm64 packages & reconstructions for newer phones: https://github.com/ReN9-MeeGo/meego-rootfs-builder
- **harmattan org** (old collaboration): https://github.com/harmattan

**TLS reality check**: stock OpenSSL is 0.9.8 / Qt 4.7 TLS is obsolete. Modern apps must either bundle a modern TLS stack (OpenSSL 3 in `/opt/<app>`, Rust `rustls`/`native-tls` in a static daemon) or rely on WunderWungiel's TLS 1.2 patch + WunderN9 OpenSSL 1.1.1w for the system. Pattern to copy: small static helper daemon with its own TLS + CA bundle, UI talks to it over localhost/stdin. With Qt 5 the helper needs no TLS of its own: Qt can do the HTTPS for it (`.opencode/skills/n9-build/references/helper-process.md`).

---

## 5. Packaging, Aegis, and installing on the phone

**Debian package layout** (Qt Creator / n9-build convention):
```
your-project/
├── your-project.pro  (or CMakeLists.txt)
└── qtc_packaging/debian_harmattan/
    ├── control            # metadata (see below)
    ├── changelog          # sets version
    ├── compat / rules / copyright
    ├── manifest.aegis     # copied to debian/<pkg>.aegis → packed as _aegis (4th member of .deb)
    └── your-app.desktop   # installed to /usr/share/applications/
```
- Executables → `/opt/<app>/bin/`, QML → `/opt/<app>/qml/`.
- **Mandatory/important control fields** (Harmattan Appendix to Debian Policy):
  - `XSBC-Maemo-Display-Name:` pretty name in Package Manager
  - `XB-Maemo-Icon-26:` base64 icon (Package Manager)
  - `XB-Maemo-Flags: visible` — makes the package visible to the Package Manager
  - `XB-Description-xx_XX:`, `XSBC-Maemo-Display-Name-xx_XX:` localisation
  - `MeeGo-Desktop-Entry-Filename:` / `MeeGo-Desktop-Entry:` link package ↔ launcher entry
  - `Package:` lowercase, no underscores; avoid Debian revision if publishing (historical Nokia Store rule)
- **.desktop**: `Type=Application`, `Name`, `Exec=/usr/bin/...` or `/opt/...`, `Icon`, `Name[xx]`. `X-Maemo-Service=` / `X-Maemo-Object-Path=` for D-Bus services; `X-Maemo-Background=true` for background apps.
- **Aegis manifest** (`manifest.aegis` → `_aegis` in deb). Declare only the credentials you need:
  ```xml
  <aegis>
    <request>
      <credential name="Location" />
      <for path="/usr/bin/MyApp1" />
    </request>
    <request> <!-- daemon runs as user -->
      <credential name="UID::user" />
      <credential name="GID::users" />
      <for path="/opt/exampleapp/bin/exampleappd" />
    </request>
  </aegis>
  ```
  Common tokens: `Location`, `Cellular`, `Internet`/`Network`-related, `TrackerWriteAccess`, etc. The SDK auto-generates most from QML imports / headers, but manual edits are common. Without the manifest entry the app cannot use the protected resource.
- **Daemons**: Upstart job in `/etc/init/apps/<name>.conf` (`respawn`, `exec /usr/bin/aegis-exec -s -u user /opt/<app>/bin/<daemon>`), installed from `.pro` via `daemonconf.path = /etc/init/apps`, started in `postinst` with `initctl start apps/<name>`.
- **Installing on a real N9**:
  - With **Aegis hack** (CODeRUS, talk.maemo.org t=90750): `aegis-dpkg -i pkg_armel.deb`, deps via `aegis-apt-get install -y <pkg>`.
  - Without hack / stock Aegis (for packages with no privileged creds): `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i pkg_armel.deb` (the trick used by MeeTube's release notes).
  - Never plain `dpkg -i` for packages with privileged credentials — Aegis rejects or files land without registered checksums (“Operation not permitted”).
  - Plain `dpkg -i` works for apps only if Aegis Open Mode kernel is installed, or after the Aegis hack for most things.
  - Check contents: `dpkg --contents pkg.deb`; logs: `logread` / journal via `sysklogd`.
- **On-device developer packages**: `Settings → Security → Developer Mode → install` bundles: Debugging (gdb, maemo-debug-scripts), Networking (tcpdump), Resource usage (valgrind, sp-memusage, sp-endurance, sp-smaps, xrestop), Power (Energy Profiler, PowerTOP), Performance (OProfile, swaplogger, xresponse, htop), Tracing (strace, latrace, functracer, sp-rtrace, xtrace), Test automation (xnee, sp-stress), Utilities (wget, nano, x11-utils), Logging (sysklogd, sp-timestamp).
- **Debugging**: GDB on device; `gdbserver`; Valgrind; QML Viewer / Qt Simulator (host, Qt 4.7 + Qt Mobility only); QEMU Harmattan emulator (same ARM libs). SSH into phone (`ssh user@RM696` / IP); SDK Connectivity shows IP+password.

---

## 6. Best-practice checklist (from Nokia's docs + 2026 reality)

- Use **Qt Quick Components** for native look; wrap plain Qt Quick inside `Page`/`PageStackWindow`; wrap QGraphicsView in MeeGo Touch.
- Keep the **swipe model** intact: no edge swipes; use flick; provide swipe-lock only with on-screen close control.
- Handle **portrait/landscape** with `Screen` orientation (`Screen.orientationLock` / allowed orientations) — don't hard-code.
- Declare **resource application class**; respect device modes.
- Use **Events Feed** API for notifications with deep links; never auto-delete user events.
- **Power**: minimise wake-ups, release resources in background, use `QmSystem` battery/display APIs; read "Optimising power consumption" + "Performance management" in Best Practices.
- **Startup**: enable **boosting** (`Make application boostable` / `applauncherd`); `MDeclarativeCache` for QML apps.
- **Networking**: use Qt Mobility `QNetworkConfigurationManager` / `Bearer` management; honour offline state; note Harmattan may keep multiple connections (WLAN + cellular) — read "Network connectivity in Harmattan applications".
- **Launching other apps / opening URLs**: use `QDesktopServices` / `QtMobility` or `invoker` conventions from "Launching another application"; for WebView use QtWebKit or open in stock browser.
- **Camera**: `QCamera` via Qt Mobility (primary + secondary), see "Using the device camera".
- **Localisation**: Qt `qsTr()`/`.ts` files, plus the packaging metadata localisation above.
- **Security**: least privilege in `manifest.aegis`; run daemons as `user` via `aegis-exec`; never hard-code secrets; Aegis will kill unregistered binaries — install with Aegis tools.
- **Publishing**: Nokia Store is dead; distribute via **OpenRepos.net** (package + screenshot + changelog), WunderWungiel mirrors, or GitHub Releases with `.deb`.

---

## 7. Recommended learning projects (read the code)

1. **n9-sensorscope** — https://github.com/mpwsh/n9-sensorscope — full modern build+release workflow example (n9-build CI).
2. **MeeTube** — https://github.com/IarChep/MeeTube — CMake+Conan, QML UI, InnerTube, bundled OpenSSL 3, GStreamer→GL textures.
3. **n9-osmkarte** — https://github.com/smatkovi/n9-osmkarte — large QML map app + Rust helper service, offline data, build/install scripts.
4. **MeeShopGUI** — https://github.com/IarChep/MeeShopGUI — C++/Qt 4 commercial-style app with CMake.
5. **MeeGram** — https://github.com/qtinsider/meegram2 — Qt + TDLib on N9.
6. **Qt Quick Components Simple Tutorial** — https://n9.mpw.sh/developers/html/qt-components/qt-components-meego-simpletutorial.html — PageStackWindow/ToolBarLayout/dialogs basics.
7. **Hello World with Qt SDK** — `…/guide/html/Developer_Library_Getting_started_with_Harmattan_using_Qt_SDK_Creating_and_running_a_Hello_World_application_with_Qt_SDK.html`.
8. **Creating a client/server app (daemon + UI, manifest.aegis, Upstart)** — https://n9.dy.fi/2017/07/creating-a-client-server-app/ and `…/Developer_Library_Developing_for_Harmattan_Creating_daemons.html`.
9. **WunderWungiel/Package-Manager-Hack** — https://codeberg.org/WunderWungiel/Package-Manager-Hack — patching system internals.
10. **Porting guide** — `…/guide/html/Developer_Library_Reference_documentation_Porting_applications_to_Harmattan.html` (incl. "Changes since Fremantle").

---

## 8. Minimal modern workflow (copy-paste summary)

```bash
# Host: macOS/Linux with Docker
git clone https://github.com/mpwsh/n9-build && sudo install -m 0755 n9-build/n9.sh /usr/local/bin/n9

# Phone: Dev Mode on (N9RepoMirror + Settings→Security), IP shown in SDK Connection, password noted
n9 setup --device 192.168.2.15

# Project: Qt Quick Components app skeleton (qtc_packaging/debian_harmattan/...)
n9 build --path .            # -> build/<app>_<version>_armel.deb
n9 send  --path . --device 192.168.2.15   # scp + aegis/dpkg install (devel-su prompt)
n9 run   --path . --device 192.168.2.15   # install + launch
```
If the app needs Location/Sensors/Cellular credentials → install **Aegis hack** on the phone first (https://n9.mpw.sh/guides/install-aegis-hack, talk.maemo.org t=90750), or an open-mode kernel, and install with `aegis-dpkg -i`.

For a C++17/20 native binary: use `zsavajji/harmattan-toolchain` (§4C) on top of the Qt SDK sysroot.

---

## 9. Links that are dead or historical (avoid)

- `developer.nokia.com`, `harmattan-dev.nokia.com` (live docs), `repo.pub.meego.com`, Gitorious, Nokia Store / Ovi publishing portal, Nokia's Qt SDK downloads — all gone; use the mirrors above.
- Qt SDK **online** installer no longer works (needs Nokia servers) — use offline installers.
- Qt SDK 1.1.3-era docs mention Qt Simulator; the emulator target only comes with the online installer (offline installer gives Simulator + MADDE, no QEMU emulator). For emulation today use Qt SDK's Simulator or `YZune/harmattan-qemu` (see main resources file).
