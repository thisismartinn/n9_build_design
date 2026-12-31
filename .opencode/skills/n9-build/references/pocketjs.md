# PocketJS on the Nokia N9 (status & port notes)

Checked 1 Jan 2027. **Verdict:** PocketJS is a real, MIT-licensed native UI
runtime for constrained devices, and an N9 port was attempted but **is not in
PocketJS main and was never validated on hardware**. Treat it as an experiment /
porting project, not a supported app stack. If you want JS/TS-style declarative
UI on the N9 today, the low-risk route is still Qt 5.15 QML.

## 1. What PocketJS is

- Source: <https://github.com/pocket-nexus/pocketjs> · docs: <https://pocketjs.dev> ·
  **MIT** licence (`Copyright (c) 2026 Yifeng "Evan" Wang`). Latest release
  checked: **v0.18.0** (21 Dec 2026); main pins Rust `1.98.1` + Bun tooling.
- Architecture: a **Rust `no_std` core** (`pocketjs-core`: retained tree, taffy
  flexbox, text, animation, 2D physics → flat `DrawList`) + **QuickJS** guest
  running the app/framework JS + a host program that owns I/O and a render
  backend (GLES2 on old Nokias, PSP GE, Vita GXM, wgpu, or the software
  rasterizer). No DOM, no CSS engine, no WebView.
- Apps are TypeScript/TSX with **SolidJS by default** (adapters for Vue Vapor,
  React 19, Svelte 5, Octane, Angular, Vanilla) and Tailwind-subset class strings
  compiled to static style tables. Fonts are baked into atlases at build time.
  The host contract (`pocket.host.json` / host config) is compiled into the host
  binary; the app ships as a `.pkb` bundle.
- It already boots on a **Nokia E7 (Symbian)** (`programs/nokia-e7` in main),
  PSP, PS Vita, iPhone/iPod touch, BlackBerry Classic, 3DS, ESP32-P4 and Mac —
  but **not the N9**.
- Main's Linux embedded host (`programs/linux-kms`, merged 2026) uses DRM/KMS
  dumb buffers or fbdev + evdev input + the CPU rasterizer. It is **not usable
  as a normal Harmattan app**: Harmattan's X / MeeGo Touch session owns the
  display and DRM master, there is no X11 host in PocketJS, and direct fbdev
  writes would fight the compositor. PocketJS on N9 needs a Qt/X host.

## 2. The N9 port attempt — PR #300 (closed, unmerged)

`pocket-nexus/pocketjs#300` — “feat(nokia-n9): run PocketJS Hero on Harmattan”
by HalfSweet, 18 Aug 2026; **closed 3 Dec 2026** with the note “conflicts with
`main` and is more than 340 commits behind it” (measured 404 commits behind on
3 Dec 2026). 43 files, +3643/−52. The head commit is still fetchable:

```sh
git fetch https://github.com/pocket-nexus/pocketjs.git refs/pull/300/head:n9-harmattan
```

What it built (read `docs/NOKIA_N9.md` on that branch for the operator runbook):

- Private Host ABI 9 `nokia-n9-dev` profile and a `nokia-n9-demo` Hero app.
- **Qt 4.7.4 / MeeGo Touch host**: qmake project with `CONFIG += release meegotouch`,
  `MWindow` lifecycle, `QGLWidget` GLES2 viewport (`-lGLESv2 -lEGL`), MeeGo Touch
  rotation, touch input, invoker launch. It shares the Qt 4 guest runtime with
  the Symbian E7 port (`programs/nokia-e7`) and adds N9 specifics: one-shot
  touch-hit facts, interval-1 60 Hz presentation, context recovery, status
  metrics, aligned `glReadPixels` captures.
- **Rust core + QuickJS** built inside a pinned Linux `amd64` Docker environment
  from the archived Qt SDK 1.2.1 (mirrored by n9.dy.fi), Clang for QuickJS
  (Atomics disabled), and a pinned `nightly-2026-07-02` Rust. Custom Rust target
  `armv7-nokia-n9-eabihf`: Cortex-A8, VFPv3, NEON, **hard-float**, `panic=abort`,
  linked as a static archive into the qmake Qt app (`-Wl,-u,ui_init
  -Wl,--whole-archive`).
- Rotation: stays in the native 854×480 GLES2 surface, rotates vertices in the
  shader and every scissor into physical coordinates for 480×854 portrait; keeps
  guest state/focus/timers across rotation; stops the frame pump while covered.
- Package: ARMEL `.deb` → `/opt/<package>/bin`, `.desktop`, 80×80 icon, launched
  through Harmattan's invoker. CLI helpers for `pair`, `doctor`, `build`, `deploy`,
  `launch`, `status`, `capture`, `accept`.
- **ABI finding:** the Harmattan SDK calls the architecture `armel`, but its Qt,
  MeeGo Touch and CRT objects carry the `Tag_ABI_VFP_args: VFP registers`
  attribute — so Rust/QuickJS had to be hard-float to link with the SDK libs.

Validation status from the PR:

| Checked offline | Not done |
|---|---|
| 429 unit tests, test stages; `cargo test` 11/11; 180-frame software oracle in 854×480 and 480×854 | Real device install / launch (the N9 stayed in USB Storage mode, not SDK Connectivity) |
| Probe + full app package built with real MADDE qmake/GCC; ELF ARM EABI5, VFP args, `/lib/ld-linux.so.3`, allowed Qt/MeeGo Touch/EGL/GLES2 deps | Touch/edge-swipe behaviour, rotation/resume stability, device captures |
| `nokia-n9 setup`, `doctor`, package hashes, CLI tests | The **600-frame 60 Hz gate** and 20-rotation checklist |

The PR author explicitly wrote that the target stays private and makes “no
production capability claim” until physical acceptance passes. It is a proof of
build, not a validated runtime.

## 3. Why it does not apply to current main

- PR #300 was one commit on an Aug 2026 tree; main moved on (404 commits by
  Dec 2026). The Symbian runtime code it shared (`engine/symbian`, etc.) has
  since been reworked; main now has `programs/nokia-e7` + `hosts/symbian-e7-dev`
  but no N9 program/host and no `nokia-n9` tooling.
- The `gfx/gles` DrawList backend (including `pocket-gles2`, the GLES2 backend
  old Nokias use) and `programs/native/quickjs` do exist in main, so the pieces
  are there — the N9 host + custom target + package tooling are what is missing.

## 4. Options if you want PocketJS on the N9

| Option | Effort / status |
|---|---|
| **Revive PR #300** | Fetch `refs/pull/300/head`, rebase onto v0.18.0/main (expect real conflicts in the Symbian runtime, profile/ABI, CLI), rebuild with the archived Qt SDK 1.2.1, then run the full device acceptance on a real N9. Fastest way to see the Hero on screen. Qt 4.7 host only. |
| **Write a Qt 5.15 host** | Map the PR's host to this skill's stack: Qt 5.15 QML / `com.nokia.meego 2.0`, Qt Quick window + GLES2 (SGX530 is GLES2-only — **wgpu is not an option**), link the PocketJS Rust core via C ABI/staticlib with the custom hard-float target + QuickJS, port the rotation/input/status logic. This is new work not done in the PR; it would give a Qt 5.15 PocketJS host. |
| **Use main's `linux-kms` / fbdev host unchanged** | Not viable as a normal Harmattan app (display/DRM owned by X/MeeGo Touch; no X11 host). |
| **Skip PocketJS for production** | Use Qt 5.15 QML for the UI; if you want a JS/TS-ish workflow, generate QML or keep logic in Rust helpers (`references/rust-on-harmattan.md`). |

## 5. Should an existing Qt 5 / QML app move to PocketJS? No (inferred)

Weighed for an app with a Qt 5.15 QML front end and a helper process (1 Jan 2027):

- It replaces the whole UI: the `com.nokia.meego` components, theme, text input with the stock
  keyboard and the app's pages would all have to be rebuilt.
- It does not change what costs time in the helper or on the network.
- PocketJS main had no N9 program or host (checked 28 Dec 2026), and the N9 work in PR #300 never
  ran on hardware.

It may still suit a new, self-contained, animated app whose author wants to do the porting work.
Nothing was built or measured for this assessment.

## 6. Practical cautions

- PocketJS runs JS in **QuickJS (interpreter)** on one 1 GHz Cortex-A8 core; the
  60 fps target was never measured on N9 hardware. Keep animations/layout small
  and expect to tune the 60 Hz gate.
- It is its own design/UI system (PocketUI, Tailwind-like classes, intents), not
  `com.nokia.meego 2.0`: you would have to reimplement Harmattan swipe/back,
  virtual keyboard, fonts and system integration if you want a native feel.
- The Rust custom target needs a pinned nightly/toolchain and the archived Qt
  SDK 1.2.1; budget disk/time for the Docker build environment.
- Re-check upstream before starting: PR #300 is closed unmerged as of 3 Dec 2026,
  and an N9 target may or may not have been revived since.
