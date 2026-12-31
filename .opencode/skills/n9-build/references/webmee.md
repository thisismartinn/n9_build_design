# WebMee — modern web engine on the N9 (WPE WebKit 2.44.4)

Source: <https://github.com/zsavajji/webmee> — checked 31 Dec 2026: created 19 Sep 2026, last
push 21 Sep 2026 (8 commits, default branch `master`), **no releases, no tags, no LICENSE file,
no repo description**. Built by the same author as `qt5-harmattan` / `mt-components`.

> For N9 apps that need **real, modern web content** (OAuth pages, dashboards, web apps, flexbox
> / CSS grid / custom-property layouts) neither the 2011 QtWebKit 2.2 nor the Qt 5 Harmattan
> runtime (no WebEngine/QtWebKit) can render it. WebMee is the community answer: a standalone
> browser built on **WPE WebKit 2.44.4** (JIT + GPU compositing) in a Qt 4.7.4/QML1 shell styled
> like the stock Harmattan browser. It is **an app, not a Qt 5 library** — see "using it from an
> app" below.

## 1. Architecture (two processes, two toolchains — forced, not optional)

```
┌──────────────────────────┐        ┌────────────────────────────┐
│ WebMee (shell)           │        │ webmee-engine              │
│ Qt 4.7.4 / QML1 (meego 1.1)│ stdio │ WPE WebKit 2.44.4 (+ JIT) │
│ GCC 4.4 (Harmattan SDK)  │◄──────►│ GCC 14.2 (cross)           │
│ draws the page as a      │ pipe   │  ├─ WPEWebProcess          │
│ GLES2 texture            │        │  └─ WPENetworkProcess      │
└──────────┬───────────────┘        └────────────┬───────────────┘
           │  XComposite: engine's X window redirected & sampled  │
           └─────────────────────────────────────────────────────┘
```

- **Shell** (`/opt/n9browser/bin/WebMee`): Qt 4.7.4 + QtDeclarative + QtOpenGL, built with the
  SDK's **GCC 4.4** through `mad` qmake (`shell/build-shell.sh`). QML pages in `shell/qml/`
  (`main`, `BrowserPage`, `TabsSheet`, `BookmarksPage`, `DownloadsPage`, `SettingsPage`), stores
  for bookmarks/history/downloads/passwords, memory watcher, custom `WebView` texture item.
- **Engine** (`/opt/n9browser/bin/webmee-engine`): C (`app/n9engine.c`) loading WPE WebKit
  2.44.4 + GLib + libsoup3, built with **GCC 14.2** (`~/cross/arm-harmattan`); WebKit forks
  `WPEWebProcess` and `WPENetworkProcess`; backend `backend/n9-wpe-backend.c` implements raw
  X11/EGL (renderer host, view backend, EGL/offscreen target, pasteboard).
- They talk over **stdin/stdout, one line per message** (`docs/protocol.md` is normative; stderr
  is diagnostics only; never trim trailing spaces — `text ` with one space is the space bar).
- **Why 2.44.4:** last WPE release where **Cairo** is the rasteriser (2.46+ moved to Skia, which
  the SGX530 cannot handle: GLES2, 64 fragment uniform vectors, shader compiler segfaults on
  dynamic uniform array indexing). Cairo/pixman/FreeType/HarfBuzz/fontconfig all cross-build
  against glibc 2.10. Chromium is ruled out (kernel 2.6.32 has no seccomp-bpf/userns, glibc
  2.10.1, ~150 MB free RAM, 32-bit armv7 Linux not a supported config).
- **Device facts it is built around** (`docs/device.md`): 985 MB RAM (~120–350 MB free),
  255 MB ramzswap, **one CPU core**, glibc 2.10.1, framebuffer always **854×480 landscape** —
  portrait exists only inside Qt's rotated scene graph; GLES2 limits (MAX_TEXTURE_SIZE 2048 caps
  pinch at 3×; no pbuffer configs — a real X window is needed for any GL context); `WPEWebProcess`
  peaks ~116–127 MB.

## 2. State: what works / what doesn't

Working and verified on device (README): flexbox / CSS grid / custom properties, **JIT**, GPU
compositing in portrait, **HTTPS** (with current CA bundle), disk cache, touch input with
drag-to-scroll, pinch magnification (render scale, max 3×), favourites, downloads, history
suggestions, memory-pressure cache shedding, password storage via **signond**, HTTP basic/digest
auth.

- **JavaScript is OFF by default**: one core — scripts starve the frame loop. Settings → JavaScript
  turns it on and persists. "Off" strips scripts at parse time (`enable-javascript-markup`) so the
  browser's own injected scripts still run. Measured: **3.6× more frames with JS off**; JIT gives
  3.6× faster JS when on; `JSC_useConcurrentJIT=false` is set by the engine (single-core
  benchmark 3198 vs 3948 ms total).
- **Known gaps** (end of `docs/architecture.md`, 2026-09): tabs are **addresses, not live
  pages** (switching reloads; one shared back/forward history; no thumbnails); **one web process
  for every site** (process-swap-on-navigation patched off — four live web processes against
  ~100 MB free stalled the browser; deliberate trade-off of site isolation); no HTML-form
  password save/fill UI (HTTP auth uses the store); no AIA certificate fetching (servers missing
  an intermediate cert fail); images saved to `Downloads` don't show in the Gallery (Tracker not
  notified); page `zoom` unused; **scrolling inside touch-consuming page elements (cookie
  banners/modals) does not work** (`axis` command broken).

## 3. Build, package, deploy

Prerequisites (`docs/building.md`): GCC 14.2 cross at `~/cross/arm-harmattan` (armv7-a/neon/
hard-float, sysroot = Madde Harmattan sysroot); Harmattan SDK `~/QtSDK/Madde` target
`harmattan_10.2011.34-1_rt1.2` (GCC 4.4 + Qt 4.7.4); host tools `ninja`/`meson` in `.venv/bin`,
`ruby`, `unifdef`, `gperf`, **host `libglib2.0-dev-bin`** (for `glib-compile-resources`),
`dpkg-deb`, `fakeroot`.

```sh
deps/build-icu.sh            # first — many things link it
deps/build-glib.sh
deps/build-graphics.sh       # cairo, freetype, harfbuzz, fontconfig, libpng…
deps/build-net.sh            # openssl, libpsl, nghttp2, libsoup3, glib-networking
deps/build-webkit-deps.sh
deps/build-webkit.sh         # CONFIGURES ONLY (cmake)
ninja -C build-wpe -j5 && DESTDIR=out/arm/stage ninja -C build-wpe install
backend/build-backend.sh
app/build-app.sh             # webmee-engine
shell/build-shell.sh         # Qt shell through `mad` (GCC 4.4)
./package.sh                 # rebuilds + wraps out/WebMee_0.3.1_armel.deb
deps/check-deps.sh           # audit PIC / shared-static policy / one GType registry
```

Build traps worth knowing before starting (all from `docs/building.md`):

- `deps/build-webkit.sh` only runs `cmake` — the actual compile is the separate `ninja` step.
- Build with **`-j5`, not `-j6`**: WebCore unified sources take 2–3 GB each; the host OOM-kills
  `cc1plus` (`fatal error: Killed signal terminated program cc1plus`).
- Changing `LDFLAGS` (incl. `rpath`/`DEVPREFIX`) makes the flags stamp **delete the build
  directory** → full ~2 h rebuild. Pass new linker flags via `-DCMAKE_SHARED_LINKER_FLAGS` /
  `-DCMAKE_EXE_LINKER_FLAGS` instead.
- Install prefix stays **`/opt/n9browser`** even though the app is WebMee: WebKit bakes
  `PKGLIBEXECDIR` at compile time and `WEBKIT_EXEC_PATH` is compiled out of release builds.
- Preserve the **`lib/wpe-webkit-2.0/`** directory level — WebKit `dlopen`s the injected bundle
  by absolute path; flattening it causes mysterious "web process crashed" later.
- `dpkg-deb -Zgzip` is mandatory (Harmattan dpkg 2011 can't read zstd/xz); `gio-querymodules` runs
  on-device in `postinst`; ship current CA bundle (2011 store lacks ISRG Root X1);
  `glib-networking` GIO module must be shipped for HTTPS; `libstdc++`/`libatomic` from GCC 14
  bundled in `/opt/n9browser/lib`.

**Package:** `package.sh` → `out/WebMee_<VERSION>_armel.deb` (default 0.3.1). `Depends`:
`libqt4-declarative, libqt4-opengl, libxcomposite1, libsignon-qt0, applauncherd-invoker,
applauncherd-launcher` (checked with `dpkg -S` on device); everything else bundled under
`/opt/n9browser`. `.desktop` runs
`Exec=/usr/bin/invoker --single-instance --type=d /opt/n9browser/bin/WebMee` — **invoker is
required here** (Qt 4 app: applauncherd registers the window with the compositor; without it the
status bar renders black on black). Aegis manifest `debian/webmee.aegis` requests `UID::user` +
`GID::users` for both `/opt/n9browser/bin/WebMee` and `/opt/n9browser/bin/webmee-engine` (no
capability tokens; applauncherd-launcher grant deliberately absent; signond credential for saved
passwords isn't auto-generatable — test on a closed-mode phone per comments in the file).

**Dev deploy:** `deploy.sh` pushes the tree to `/home/user/n9browser` by default (`HOST=user@n9`,
`DEST=/opt/n9browser`); `STAGE_ONLY=1` stages only. `N9_ENGINE=/home/user/webmee-engine` runs a
freshly built engine against the installed tree; `DT_RPATH` is searched before `LD_LIBRARY_PATH`
(backend/WebKit only testable by installing); kill a running binary before `scp` ("text file busy").

## 4. Using WebMee for web access from your app

WebMee has **no library API, no D-Bus service and no CLI URL argument** (`shell/main.cpp`
doesn't parse argv; single instance is handled by `invoker --single-instance`). So:

| Need | What to do |
|---|---|
| User needs to open arbitrary modern web pages | Ship/point users to **WebMee** (`WebMee_0.3.1_armel.deb`) as the browser. It renders what the stock browser can't; JavaScript off by default (Settings → JavaScript). |
| A link in your app should open in a browser | `QDesktopServices::openUrl(url)` / open-in-browser → the **stock Harmattan browser** (which needs the device TLS 1.2 patch for modern HTTPS; see `references/tls.md`). WebMee can't be target-addressed by URL today. |
| Your app needs **embedded** web content (WebView) | There is no drop-in component. Practical route: **reuse WebMee's engine design/protocol**: build `webmee-engine` + `n9-wpe-backend` and the bundled WPE/WebKit tree (`deps/`, `app/`, `backend/`), spawn the engine as a child, send its line protocol over stdin (`load <url>`, `geometry x y w h`, `scale <n>`, `touch down|motion|up <slot> <x> <y>`, `text <utf8>`, `set javascript|images 0|1`, `layoutwidth <css px>`, `renderscale <n>`, `useragent <str>`, `back/forward/reload/stop`, …; read events on stdout), and composite the engine's X window into your QML scene with XComposite → GLES2 texture exactly as `shell/webviewitem.cpp` does. **This is a Qt 4.7.4/QML1 shell integration** (GCC 4.4); porting the same approach to a Qt 5.15 app is not provided or tested (X11/XComposite + GLES2 are shared, but expect real work). Budget for the memory/CPU cost (one core, ~120–127 MB web process, JS off). |
| App just needs data from an HTTP(S) API / JSON | Don't embed a browser — use `QNetworkAccessManager` (Qt 5 runtime already has OpenSSL 3.5 / TLS 1.3, cf. `references/tls.md`) or a helper daemon. |
| Web-based admin/help/OAuth page | Best served by WebMee (user-facing browser) or rewritten as native QML; QtWebKit/QtWebEngine on N9 won't handle contemporary JS/CSS reliably. |

Reference docs in the repo (read before relying on details): `docs/architecture.md` (why WPE
2.44.4, compositing, viewport, memory, storage, known gaps), `docs/device.md` (measured hardware,
GL limits), `docs/protocol.md` (complete shell↔engine protocol), `docs/building.md` (toolchains,
build order, traps), `docs/gotchas.md` (everything that cost time), `docs/performance.md` (JIT,
JS-off, render scale, harnesses), `docs/qml-components.md` (probed QML types — 271 of 470
candidates exist; e.g. `SelectionListItem` is not a Harmattan type), `docs/process-swap.md`,
`docs/debugging.md` (probes, crash capture, host tests).

## 5. Cautions

- No LICENSE file in the repo — check with the author before redistributing binaries/code; WebKit
  and WPE carry their own licences (WebKit LGPL/BSD, WPE MIT) and the bundled deps have theirs.
- The app is a Qt 4 / GCC 4.4 shell on purpose; do **not** "modernise" it to Qt 5 without
  re-solving the WPE/Qt ABI split and the XComposite texture path.
- Verified working state = the single Sep 2026 push; treat unverified features (embedded use in
  other apps, package on closed-mode phones) as experiments and test on device.
