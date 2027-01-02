# n9_build_design

**Agent skills for building and designing apps for the Nokia N9 / N950 (MeeGo 1.2 Harmattan PR1.3).**

Two self-contained [OpenCode](https://opencode.ai) skills (also readable by any coding agent —
Claude Code, Codex, Cursor, …) that give an AI agent everything it needs to:

- **`n9-build`** — set up a Linux/cloud toolchain, build, package (armel `.deb` + Aegis), deploy
  over SSH, and wire up **Qt 5.15 Harmattan + TLS 1.3** (with the optional device TLS 1.2 patch and
  Qt 4 fallback).
- **`n9-design`** — design and review Harmattan apps that actually look and feel like the N9:
  swipe model, screen anatomy, typography, colour, iconography, dialog/sheet patterns, motion, and
  performance budgets — distilled from Nokia's UX Guidelines, Icon Guidelines PDF, the Launcher
  Icon Creation Kit, the CoreUI Toolkit 1.6 boards, and 117 real screenshots.

The sources were checked against live mirrors and the official PDFs/zips on **30 Dec 2026**. Lessons
from building a real app were added on **1 Jan 2027**; each says how far it was verified: seen on a
real N9, reproduced under qemu, host only, or inferred. The same day's first timing and
notification results from a real N9 are included.

---

## Skills at a glance

| Skill ID | What's inside |
|---|---|
| **`n9-build`** | Qt 5.15 Harmattan (`zsavajji/qt5-harmattan`) setup: Qt SDK 1.2.1 MADDE sysroot, Qt 5 SDK (release or source build), phone runtime debs (`qt5-harmattan`, `qt5-meego-components`, `qt5-meego-inputcontext`), qmake/CMake recipes, packaging recipe + `package-deb.sh`, `hello-qt5` template, Aegis credentials (`GRP::video`, `Location`, `TrackerReadAccess`), SSH deploy, verification checklist, troubleshooting.<br>**TLS:** Qt 5 runtime ships OpenSSL 3.5 / TLS 1.3 (no bundling); optional WunderWungiel device TLS 1.2 patch (URL, size, sha256, install order, approval gate); Qt 4 bundling fallback guide.<br>**Refs:** full official developer guide, **mt-components (Meltemi components) build/vendor guide**, **WebMee modern web engine guide (WPE WebKit 2.44.4 — for apps needing real web content)**, **Rust on Harmattan (static musl helper services)**, **PocketJS on N9 status/port notes (closed PR #300)**, Qt 4→Qt 5 API availability matrix (API Topics/Libraries), Nokia Best Practices (power, performance, IPC, QML, shaders, GStreamer, settings, accounts, startup) and the Developer Library map.<br>**Field lessons:** testing without a phone (real components under qemu, `check-qml-qemu.sh`), a helper process behind Qt (Go 1.22.x, HTTP through Qt, robustness, size budgets, crypto times on a real N9), system notifications over D-Bus, Qt's automatic POST/PUT resend, flaky networks, flash writes, toolchain and packaging traps, **the status bar clock that stands still (with the workaround)**, Ogg/Opus playback, own notification sounds, Wi-Fi vs mobile data. |
| **`n9-design`** | Swipe rules, Home views, screen anatomy, 480×854 layout, spacing metrics (16 px margin, 72/56 px toolbars, 72/64 px headers/sheets, 64/80 px list rows), Nokia Pure Text type scale + line heights, highlight-colour system, iconography specs (launcher 80×80/78×78/54×54 focal zone; in-app 64/62/40/32 px; toolbar 40×40 px, states), leaving/confirming, empty/error/loading, launch images, sheets/dialogues, search, text input, tone of voice with do/don't examples, CoreUI Toolkit 1.6 inventory, what the real screenshots look like, **concrete Do / Don't visual examples (two good screens + six bad screens with QML fixes)**, **full layout spec** (canvas, headers/toolbars/tabs, spacing tokens, buttons 322×51, fields 52, rows 64/80, screen templates, landscape), complete type ladder + colour tokens, 75 built-in `toolbar-*` iconIds + icon sizing, Qt 5 component snippets (`com.nokia.meego 2.0`, `QtQuickComponents.Mt`), 31-point review checklist.<br>**Field lessons:** pitfalls of the real `com.nokia.meego 2.0` (name shadowing, popups that take taps, page stack), long live lists, text input, pop-ups, viewer, layout checking, the frozen status bar clock, plain text for received strings, settings wording, pictures in lists. |

Versions: `n9-build` v1.8.0 · `n9-design` v1.10.0

## Install

### OpenCode (auto-discovery)

OpenCode searches `.opencode/skills/` from the current directory upward, plus the global
`~/.config/opencode/skills/`.

```sh
# Option 1 — clone this repo into your project (skills are found automatically)
git clone https://github.com/<you>/n9_build_design.git
# …work anywhere inside that folder (or copy `.opencode/skills` into your project)

# Option 2 — install globally for every OpenCode session
./install.sh --global            # → ~/.config/opencode/skills/

# Option 3 — install into an existing project / for another agent
./install.sh --project /path/to/project   # → <project>/.opencode/skills/
./install.sh --claude                     # → ~/.claude/skills/
./install.sh --agents                     # → ~/.agents/skills/
```

`--force` overwrites an existing install. Run `./install.sh --help` for details.

Claude Code users: this repo already contains `.claude/skills -> ../.opencode/skills` (and
`.agents/skills`), so opening the repo directly works too. Windows clones that don't follow
symlinks: run `install.sh --claude` or copy the folders manually.

### Using the skills

- In OpenCode: mention `@n9-build` / `@n9-design`, or just describe the task — the skill
  descriptions trigger auto-invocation.
- Any other agent: read `.opencode/skills/n9-build/SKILL.md` (or `n9-design/SKILL.md`) first; the
  `references/` paths inside are relative to the skill directory.

## Example prompts

```
@n9-design Design a settings screen for an N9 app that syncs notes. Give me a screen spec,
wireframe, component choices and the states.
```
```
@n9-build Set up the Qt 5 Harmattan toolchain in this repo, then build and package the app into
an armel .deb. Add a TLS diagnostic that proves TLS 1.3 and explain how to deploy to my N9.
```
```
Using @n9-design, review this main.qml against the Harmattan checklist and fix the layout.
```
More context for larger jobs:

- `docs/n9-porting-assessment-prompt.md` — a **general, app-agnostic prompt** to read any app
  (Android, iOS, Symbian, J2ME, web/PWA/Electron, Flutter/React Native, desktop, or a mod) and
  assess whether it can be brought to the N9 with Qt 5.15 and these skills/requirements.
- `docs/meego-bb7-porting-prompt.md` — a full prompt for porting a BlackBerry OS 7 app to
  Qt 5 Harmattan with TLS.

## Repository layout

```
.opencode/skills/
├── n9-build/
│   ├── SKILL.md
│   ├── references/
│   │   ├── qt5-harmattan-developing.md      # official developer guide (MIT docs, verbatim)
│   │   ├── tls.md                           # TLS 1.3 (built in), device TLS 1.2 patch, Qt 4 fallback
│   │   ├── best-practices.md                # Nokia Best Practices + Developer Library map
│   │   ├── api-map.md                       # API Topics/Libraries + Qt 4→Qt 5 availability matrix
│   │   ├── mt-components.md                 # Meltemi components: build, install, vendor imports, gotchas
│   │   ├── webmee.md                        # WebMee (WPE WebKit 2.44.4): build, gaps, using it for web access
│   │   ├── rust-on-harmattan.md             # Rust static musl helpers + Qt UI: toolchain, IPC, packaging
│   │   ├── pocketjs.md                      # PocketJS on N9: closed PR #300, port notes, options
│   │   ├── testing-without-a-phone.md       # evidence levels, qemu with real components, flood test, logs
│   │   ├── helper-process.md                # Go/Rust helper behind Qt: protocol, budgets, crypto cost
│   │   ├── notifications.md                 # system notification over D-Bus, seen on a real N9
│   │   ├── network-and-storage.md           # Qt resends POST/PUT, retries, bounded sync, flash writes
│   │   ├── toolchain-and-packaging.md       # SDK build traps, headless install, -lrt, package checks
│   │   └── qt4-tls12-bundling-guide.md      # legacy Qt 4 TLS bundling guide
│   ├── scripts/package-deb.sh               # armel .deb + digsigsums + optional _aegis
│   ├── scripts/check-qml-qemu.sh            # compile QML against the real com.nokia.meego under qemu
│   └── templates/hello-qt5/                 # working minimal Qt 5 app (QML, .pro, desktop, icon)
└── n9-design/
    ├── SKILL.md
    ├── assets/do-dont/                      # do-chat-list.png, do-chat-view.png, dont-crowded-compose-bar.png
    └── references/
        ├── ux-guidelines.md                 # Swipe, Home views, screen anatomy
        ├── core-ui-framework.md             # deep links, Up button, installs, accounts, sharing…
        ├── patterns-and-copy.md             # navigation, dialogues, sheets, deletion, copywriting
        ├── typography-and-visual.md         # full type ladder, role matrix, colour tokens, Do/Don't
        ├── layout.md                        # canvas, vertical structure, spacing scale, templates, landscape
        ├── iconography.md                   # icon specs + sizes + 75 built-in toolbar iconIds + Do/Don't
        ├── visual-aesthetic.md              # learned from the real screenshots & spec boards
        ├── coreui-toolkit.md                # CoreUI 1.6 AI boards A–H + Nokia Pure Text
        ├── components-and-patterns.md       # com.nokia.meego 2.0 + mt-components snippets
        ├── do-dont.md                       # concrete Do / Don't screens + QML fixes
        ├── qml-pitfalls.md                  # real com.nokia.meego behaviour that breaks screens
        ├── reader-and-account-flows.md       # feed layout, provider selection, account states, resume
        ├── long-lists-and-text-input.md     # live lists, text input, pop-ups, viewer, layout checker
        └── checklists.md                    # screen-spec template + 31-point review
.claude/skills -> ../.opencode/skills        # Claude Code compatibility symlink
.agents/skills -> ../.opencode/skills        # other agents compatibility symlink
docs/
├── n9-meego-development-guide.md            # developer library, toolchains, packaging, skills
├── n9-2026-resources.md                     # ecosystem: guides, mirrors, apps, TLS, transfers…
├── n9-porting-assessment-prompt.md          # general prompt: read any app → N9 feasibility verdict
└── meego-bb7-porting-prompt.md              # full LLM prompt for BB OS 7 → Qt 5 Harmattan port
scripts/verify.sh, scripts/verify.py         # repo validation (CI runs these)
install.sh                                   # copy skills to global/project/other agents
.github/workflows/validate.yml               # CI: verify on push/PR
```

## What's *not* included

- No Nokia binaries, fonts (Nokia Pure), PDFs, AI/PSD files or firmware — only notes and links.
  Fetch the toolkit/PDFs from the official mirrors listed in the skills.
- No Qt SDK / Qt 5 Harmattan SDK — the build skill explains where to download/build them
  (prebuilt SDK needs Linux x86-64 glibc ≥ 2.43 + Nokia Qt SDK 1.2.1 MADDE sysroot; a source
  build path is documented because release assets may be absent).

## Sources & credit

Built from first-hand review of: the **Nokia N9 UX Guidelines** and **Harmattan Developer
Library** (mirrored by the n9.mpw.sh archive — thanks to mpwsh, WunderWungiel, OpenRepos and
the Nokia N9 community), `NokiaN9_Icon_Guidelines.pdf`, the 2011 MeeGo Launcher Icon Creation
Kit, the **CoreUI Toolkit 1.6.0**, Qt Components UI Guidelines, `zsavajji/qt5-harmattan` and
`zsavajji/mt-components` / `harmattan-toolchain`, WunderWungiel's TLS 1.2 patch, and community
docs listed in `docs/n9-2026-resources.md`. Nokia, N9, MeeGo, Harmattan and Qt are trademarks of
their respective owners; this project is unaffiliated.

## License

MIT — see [`LICENSE`](LICENSE). Third-party names, documentation excerpts and links remain the
property of their respective owners (see the notice in `LICENSE`).
