# mt-components (Meltemi Components) — build, vendor and use on the N9

Source: <https://github.com/zsavajji/mt-components> — checked 31 Dec 2026: **v0.7**, created
and pushed **29 Dec 2026** (single `INITIAL COMMIT`, default branch `master`, no tags, **no
LICENSE file**). Description: "QML UI components, from the Meltemi 11w49a image".
It ports Nokia's cancelled **Meltemi** UI (prototype build `0.0.01.11w49a`, 5 Dec 2011) to the
N9 through `zsavajji/qt5-harmattan` (Qt 5.15).

> Not to be confused with `qt5-meego-components` (the `com.nokia.meego 2.0` runtime deb). This
> repo is a **showcase + reusable QML module library** — it builds one `.deb`
> (`mt-showcase_<version>_armel.deb`) plus the QML modules you can vendor into your own app.
> Meltemi is a different visual language from Harmattan/BLANCO — pick one per app.

## What's in the repo

| Path | Contents |
|---|---|
| `imports/QtQuickComponents/Mt/` | Module **`QtQuickComponents.Mt` 1.0**: `ApplicationWindow`, `Page`, `PageStack`, `PageStatus`, `DialogStatus`, `PageOrientation`, `ToolBar`, `ToolBarLayout`, `ToolIcon`, `ToolButton`, `Button`, `ButtonRow`, `Label`, `TextField`, `TextArea`, `Switch`, `Slider`, `ProgressBar`, `BusyIndicator`, `ScrollDecorator`, `ListItem`, `ListActionItem`, `ListIconItem`, `ListThumbnailItem`, `ListSectionItem` (+ deprecated `List*Delegate`), `Menu`, `MenuLayout`, `MenuItem`, `ContextMenu`, `FilterMenu`, `OptionMenu`, `QueryDialog`, `SelectionDialog`, `CommonDialog`, `DatePicker`, `TimePicker`, `CalendarView`, `ColorPicker`, `ContactPicker`, `TabBar`, `Tab`, `TabsPage`, `Tumbler`, `ViewHeader`, `Screen`, `BackIcon`, `IconProvider`, `SharedProperties`, `ColorizedImage`… plus `Style/` (**`QtQuickComponents.Mt.Style` 1.0**) and `Theme/` (**`QtQuickComponents.Mt.Theme` 1.0**, singleton `Theme`). |
| `imports/Savvy/` | Module **`Savvy`**: `Button`, `Toggle`, `Tick`, `RadioList`, `Rule`, `Toolbar`, `SearchBar`, `ColorizerComp`, `BounceAnimation`, `BounceAnimationReverse`, `TitleBar`, `Panel`, `PanelHeading`, `FilterList`, `OptionList`, `BottomBar`, `Tab`, `PageStack`, `Page`, `PageSlider`, `SliderPage`, `SwipeTransition`, `Bounce`, `Clock`, `Fonts` (+ `Savvy/Style`). |
| `imports/SPhone/` | `STextInput`, `STextEdit`, `SBackground`, `STitleBar`, `SListHighlight`, `SBattery`, `SSlider`, `STextButton`, `SRadioRow`, `SRadioRowButton`, `DateTimeHelper`. |
| `imports/com/nokia/…` | `videocomponent`, `widgets`, `widgets/base` (widget/video demos). |
| `showcase/` | C++ launcher `main.cpp`, `qml/main.qml` + `qml/pages/*`, gallery pages (`qml/widgetgallery`, `dbwidgetdemo`), `showcase.pro`, `mt-showcase.desktop`, `mt-showcase.aegis`, `mt-showcase.preinst`, 80×80 icon. |
| `tests/` | QML smoke tests (`tests/hello.qml`, `tests/load-all.qml`, `enumcheck/`). |
| `scripts/` | `package.sh` (cross-build launcher + precompile QML → `deb/mt-showcase_<VERSION>_armel.deb`), `deploy.sh` (→ `/home/user/mtc`, `FULL=1` for all files), `run.sh` (`--app 6` deploy+run showcase, `tests/…`, `--stop`), `shot.sh`, `sweep.sh`, `tap.sh`, `sheet.py`, `button-sweep.sh`, `copy-from-card.sh`. |
| `AGENTS.md`, `README.md` | Style/testing notes and the authoritative usage text. |

v0.7 features: portrait + landscape layouts, page orientation locks, Meltemi fade/bounce
transition on rotation, Back toolbar stays at the bottom after rotation, launching the showcase
again re-activates the running window via session D-Bus.

## Build it (host)

Prerequisites (README): prebuilt Qt 5 Harmattan SDK needs **Linux x86-64 with glibc ≥ 2.43**;
`bash make rsync perl xz`, GNU binutils (`ar`), `dpkg-deb ≥ 1.19`; **Nokia Qt SDK 1.2.1 with
Harmattan target (MADDE)** under `~/QtSDK` (or `QT_SDK_PATH`; `MADDE_SYSROOT` separately). The
packager uses MADDE's `gendigsigsums`.

From the `mt-components/` checkout, with the Qt 5 Harmattan SDK extracted beside it:

```sh
../qt5-harmattan-sdk-5.15.19-9-linux-x86_64/scripts/setup-sysroot.sh    # once per SDK
QT5="$(realpath ../qt5-harmattan-sdk-5.15.19-9-linux-x86_64)" VERSION=0.7 scripts/package.sh
# -> deb/mt-showcase_0.7_armel.deb
```

`QT5` may instead point at a built checkout of `qt5-harmattan`: the packager loads that tree's
`scripts/env.sh`, cross-compiles the launcher, precompiles QML, and writes the `.deb`.

Device development loop (Qt 5 **dev runtime staged at `/home/user/qt5`** on the N9, SSH host
alias `user@n9` by default, override with `PHONE=`):

```sh
scripts/run.sh --app 6                                                   # deploy + run showcase
ENV=QML_XHR_ALLOW_FILE_READ=1 scripts/run.sh tests/load-all.qml 60       # instantiate exports; look for FAIL + DONE
scripts/run.sh --stop
```

Close the installed showcase before launching the dev build; manual rotation check: open a
gallery subpage, rotate both ways, tap Back in landscape.

## Install v0.7 on the phone

Requires PR1.3 + Developer Mode. Take `qt5-harmattan`, `qt5-meego-components`,
`qt5-meego-inputcontext` from the qt5-harmattan releases — **5.15.19-9 or later** — plus
`mt-showcase_0.7_armel.deb`. Copy all to `/home/user/MyDocs/` and:

```sh
devel-su
cd /home/user/MyDocs
dpkg -i qt5-harmattan_5.15.19-9_armel.deb \
  qt5-meego-components_5.15.19-9_armel.deb \
  qt5-meego-inputcontext_5.15.19-9_armel.deb
dpkg -i mt-showcase_0.7_armel.deb
exit
```

Check `dpkg -l 'qt5-*' mt-showcase`, open **Meltemi Components** from the app grid. Upgrading
closes the running showcase; reopen it. Remove with `dpkg -r mt-showcase`. Runtime dependency
for Mt apps: the three `qt5-*` packages **>= 5.15.19-9**.

## Using Mt components in your own app

1. **Vendor only what you need.** Copy the required `imports/` subtree into your project with its
   layout intact — e.g. `imports/QtQuickComponents/Mt/` (always include `Style/` and `Theme/`
   subfolders referenced by its `qmldir`); copy `Savvy/` / `SPhone/` and
   `com/nokia/…` only if used. Keep the Nokia copyright headers (see Licensing).
2. **Make the module importable** — pick one:
   - **Filesystem import path (what the showcase does):** install the modules next to the binary
     and call from C++:
     ```cpp
     // e.g. binary in /opt/<app>/bin/<app>, modules in /opt/<app>/imports/...
     view.engine()->addImportPath(QCoreApplication::applicationDirPath() + QStringLiteral("/../imports"));
     ```
     Package the `imports/` tree with `package-deb.sh --extra-file imports:/opt/<app>/imports`
     (or copy the showcase layout: binary under `/opt/mt-showcase/showcase/`, modules in
     `/opt/mt-showcase/imports` = one level up).
   - **Qt resource + `qrc:/…` import path** (`qrc:/imports/...`) if you prefer compiling modules
     into the binary — verify Qt 5.15 resolves the qmldir from the qrc path in your build before
     committing to it.
3. **Import in QML:**
   ```qml
   import QtQuick 2.0
   import QtQuickComponents.Mt 1.0
   import QtQuickComponents.Mt.Style 1.0
   import QtQuickComponents.Mt.Theme 1.0
   // optional: import Savvy  /  import SPhone
   ```
   Then build with `com.nokia.meego 2.0` still available (PageStackWindow apps can mix a Meltemi
   page or widget where useful) and compile QML (`qtquickcompiler`) as usual.
4. **Or reuse the showcase verbatim** (`scripts/package.sh` → `mt-showcase_0.7_armel.deb`) to
   study components/states on device.
5. **App manifest / desktop / icon:** follow the normal `package-deb.sh` flow. The showcase's
   own `mt-showcase.aegis` requests `GRP::video` for `/opt/mt-showcase/showcase/showcase`
   (video page zero-copy); your app only needs credentials it actually uses.

## Qt 5 / SGX530 gotchas to copy from `showcase/main.cpp`

- `QLoggingCategory::setFilterRules(QStringLiteral("qt.qml.connections=false"));` — Qt 5.15 warns
  about every `onFoo:` handler in `Connections` and Mt has many.
- `if (!qEnvironmentVariableIsSet("QSG_ATLAS_SIZE_LIMIT")) qputenv("QSG_ATLAS_SIZE_LIMIT", "1");`
  — no texture atlas on the SGX530: adding images to the in-use atlas stalled frames (new pages
  ~340 ms, first menu ~200 ms, going back ~100 ms); separate textures cost nothing measurable
  (list flicks ~9 ms/frame either way).
- **Single instance via session D-Bus:** register `org.meltemi.Showcase` / `/Showcase`; if
  registration fails, call `activate` on the existing instance and `return 0`. `activate()`
  does `showFullScreen()` when minimised + `raise()` + `requestActivate()`.
- Launcher: `QQuickView`, `setResizeMode(QQuickView::SizeRootObjectToView)`,
  `setSource(QUrl::fromLocalFile(dir + "/qml/main.qml"))`, `showFullScreen()`.
- `.desktop` runs the binary directly (no invoker), `X-HildonDesk-ShowInToolbar=true`,
  `X-Osso-Type=application/x-executable`; 80×80 icon.
- The `QML_XHR_ALLOW_FILE_READ=1` env var is needed for the `load-all` test that instantiates all
  exported types from local files.

## Style & testing (from `AGENTS.md`)

- 4-space indentation; descriptive camelCase properties/functions; PascalCase QML component
  filenames; preserve Qt Quick 2.0 compatibility and existing module versions; assets live next
  to the components that use them; no repo-wide formatter/linter.
- Tests are QML smoke pages, not unit tests: `scripts/run.sh tests/hello.qml 6` and
  `ENV=QML_XHR_ALLOW_FILE_READ=1 scripts/run.sh tests/load-all.qml 60` (expect `DONE`, no `FAIL`);
  `scripts/sweep.sh` for gallery screenshots/logs; add focused QML checks under `tests/`.
- Keep project files on the phone under `/home/user/mtc`; leave root operations and package
  installs to the device owner.

## Licensing

The repo has **no LICENSE file**. Its README states: *"The tree includes original Nokia Meltemi
QML and artwork, and all copyright for those is Nokia's."* Gallery QML files carry Nokia
copyright headers. Keep those headers/notices on every vendored file, don't relicense the
imported modules/artwork, vendor only the files you use, and ask the repo author before
redistributing them outside your app. Scripts should be treated as all-rights-reserved unless
the author states otherwise.
