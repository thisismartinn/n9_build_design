# MeeGo 1.2 Harmattan API — Topics, Libraries, and Qt 5 availability

The two left-hand tabs on the Developer Library page ("API Topics" and "API Libraries") are driven
by `https://n9.mpw.sh/developers/html/treedata.js` (~674 KB, a plain `TREEVIEWS` JS array). I
parsed both trees completely. Every leaf is a per-class/per-module HTML page under
`https://n9.mpw.sh/developers/html/…` (verify examples below); **the tree root `main.html` is
404 on n9.mpw.sh** — use `https://mirror.ott.net/meego/html/main.html` or
`https://n9.dy.fi/meego/html/main.html` for the API overview page, or any other leaf path on
n9.mpw.sh (e.g. `https://n9.mpw.sh/developers/html/qtmobility/index.html`,
`…/qt4/index.html`, `…/qt-components/qt-components.html`, `…/categories/Application_Frameworks.html`).

Note the naming: **MeeGo API** = guaranteed-compatible core; **Nokia Specific APIs** = Harmattan
extras; **Platform API** (libmeegotouch etc.) is separate and not stability-guaranteed.

## API Topics (8 categories)

| Topic | APIs / libraries listed |
|---|---|
| **Application Frameworks** | Events Feed (`MEventFeed`), MDeclarativeCache, QtDeclarative (Qt Quick 1), QtGui, **Qt Quick Components** (54 items), **Qt Quick Components Extras** (16), QtUiTools |
| **Communications** | In-App Analytics API, NDEF Message Push, Notification API/Engine, QtDBus, QtMessaging, QtNetwork, **Qt WebKit 2.1** (QWebView/QGraphicsWebView/QML WebView…), Telepathy-Qt4, Transfer UI |
| **Graphics** | EGL 1.4, OpenGL ES 1.1, OpenGL ES 2.0, Qt Games API, QtOpenGL |
| **Location** | **QtLocation** (maps, 76 items) |
| **Multimedia** | **FCam** (advanced camera control), GStreamer & GLib, PulseAudio, **QtMultimediaKit** |
| **Personal Information Management** | **Accounts-Qt**, QtContacts, QtGallery, QtOrganizer, QtVersit, SignOn |
| **System** | EGLIBC, GConf (libgq), **QmSystem** (energy/state/sensors/device mode/backlight/time), QtCore, QtSparql, QtFeedback, QtPublishSubscribe, QtScript, QtScriptTools, QtSensors, QtServiceFramework, QtSql, QtSystemInfo, QtTest, QtXml, QtXmlPatterns, **Resource Policy** (libresourceqt) |
| **Qt Mobility QML Plugins** | Connectivity, Contacts, Feedback, Gallery, Location, Messaging, Multimedia, Organizer, Publish & Subscribe, Sensors, Service Framework, SystemInfo (+ QML Plugins) |

## API Libraries (2 groups)

**MeeGo API (9):** EGL 1.4 · GStreamer & GLib · OpenGL ES 1.1 · OpenGL ES 2.0 · PulseAudio ·
**Qt 4.7** (QtCore, QtDBus, QtDeclarative, QtGui, QtNetwork, QtOpenGL, QtScript, QtScriptTools,
QtSql, QtTest, QtUiTools, QtXml, QtXmlPatterns, QML Elements) · **Qt Mobility 1.2**
(QtConnectivity, QtContacts, QtFeedback, QtGallery, QtLocation, QtMessaging, QtMultimediaKit,
QtOrganizer, QtPublishSubscribe, QtSensors, QtServiceFramework, QtSystemInfo, QtVersit, QML
Plugins) · **Qt WebKit 2.1** · Telepathy-Qt4.

**Nokia Specific APIs (17):** Accounts-Qt · EGLIBC · Events Feed · **FCam** · GConf · In-App
Analytics API · MDeclarativeCache · NDEF Message Push · Notification API · **QmSystem** · Qt Games
API · **Qt Quick Components** · **Qt Quick Components Extras** · QtSparql · Resource Policy ·
SignOn · Transfer UI.

Each library page (e.g. `qt-components/qt-components.html`,
`qtmobility/sensors-api.html`, `qmsystem2/main.html`, `libresourceqt/main.html`,
`fcam/main.html`, `accounts-qt/main.html`, `qtmobility/location-overview.html`,
`notification-engine/main.html`, `transfer-ui/main.html`) documents classes, signals and QML
types; C++-only helpers like QmSystem have their own "main" pages.

## Qt 4 API → Qt 5.15 Harmattan (`zsavajji/qt5-harmattan`) availability

What the **Qt 5 runtime actually ships on the phone** (from `docs/developing.md`, mirrored in
`n9-build` `references/qt5-harmattan-developing.md`): Qt Quick 2/QML, `com.nokia.meego 2.0`
components, **QtNetwork with OpenSSL 3.5 (TLS 1.3)**, **QtSensors**, **QtMultimedia** (GStreamer
0.10; `MediaPlayer`, `VideoOutput`, `SoundEffect`, `Camera`; video/camera need `GRP::video`),
**QtGraphicalEffects**, **QtQuickControls2**, **QtWebSockets**, **QtFeedback** (ThemeEffect only),
**QtPositioning** (`Location`), **QtBluetooth** (classic/BlueZ 4, no BLE), **QtContacts**
(read-only, `TrackerReadAccess`), **QtDocGallery** (read-only, `TrackerReadAccess`), image formats
(WebP/GIF/SVG/TIFF/TGA/ICO/ICNS/WBMP), plus the normal Qt 5 core/gui/qml set. Everything is
under `/opt/qt5`.

| Qt 4 / Harmattan API | On Qt 5 Harmattan | Use instead / notes |
|---|---|---|
| Qt Quick Components + Extras (`com.nokia.meego 1.1` + extras) | ✅ `com.nokia.meego 2.0` via `qt5-meego-components` | Direct port of the components; QML imports change to `QtQuick 2.0` / `com.nokia.meego 2.0`. Extras not listed — verify; mt-components (`QtQuickComponents.Mt`) covers many gaps. |
| QtNetwork (Qt 4 `QT += network`) | ✅ `QT += network` | OpenSSL 3.5 / TLS 1.3, certs `/opt/qt5/ssl/certs`. |
| QtSensors (+ QML Sensors) | ✅ `QT += sensors`, `import QtSensors 5.15` | via sensord. |
| QtMultimediaKit | ✅ `QT += multimedia`, `import QtMultimedia 5.15` | GStreamer 0.10 backend; camera + DSP video need `GRP::video`. |
| QtFeedback | ✅ `import QtFeedback 5.0` / `PKGCONFIG += Qt5Feedback` | `ThemeEffect` haptics only (Press/Release/Weak/drag/Appear/Disappear); no custom `HapticsEffect`. |
| QtLocation (maps) | ❌ no Qt Location | No maps module. Roll a QML tile view (e.g. `n9-osmkarte` approach) or hand off URLs. |
| QtPositioning (in Qt 5) | ✅ `QT += positioning`, `import QtPositioning 5.15` | Needs `Location` credential; no Qt Location on top. |
| QtContacts | ⚠️ read-only | `QT += contacts`, `import QtContacts 5.0`; no writes; `TrackerReadAccess`. |
| QtGallery | ⚠️ replaced by QtDocGallery (read-only) | `QT += docgallery`, `import QtDocGallery 5.0`; `TrackerReadAccess`. |
| QtOrganizer / QtVersit / QtMessaging / QtPublishSubscribe / QtServiceFramework / QtSystemInfo / QtConnectivity (NFC/Bearer) | ❌ not listed | Not available in the runtime; no drop-in. App-private calendar/contacts/JSON/etc.; NFC push/NDEF not available; use QtNetwork/QSsl for connectivity. Wi-Fi or mobile data: `network-and-storage.md` §5. |
| Qt WebKit 2.1 (`QWebView`, QML `WebView`) | ❌ not listed (and no QtWebEngine on SGX530) | No embedded WebView in Qt 5. Rewrite the UI in QML or open links in the stock browser (needs TLS 1.2 patch). For **modern web content** use **WebMee** (`zsavajji/webmee`, WPE WebKit 2.44.4 in a Qt 4.7.4 shell — standalone browser app, or reuse its engine protocol in your own shell; see `webmee.md`) — it is not a Qt 5 module. |
| Qt 4 QML (`QDeclarativeView`, QML 1.x) | ✅ ported to Qt Quick 2 / `QQuickView` | Rewrite `import QtQuick 1.1` → `2.0`; `MDeclarativeCache` unnecessary when QML is compiled (`qtquickcompiler`). |
| QtDBus / QtSql / QtXml / QtTest / QtCore… | ✅ part of Qt 5 base (QtDBus on Linux) usually available in the SDK | Verify each module exists in `$WORK/sysroot/opt/qt5` before use. |
| QtScript / QtScriptTools / QtXmlPatterns / QtUiTools / QtOpenGL (QGLWidget) | ⚠️ not in the documented runtime list | Verify; prefer QML JS, QJson/QXmlStreamReader, QOpenGLFunctions/QtQuick scene graph. |
| Qt Games API | ❌ (Nokia extension) | Use QtQuick + `QOpenGLFunctions`/GLES2 directly. |
| EGL 1.4 / OpenGL ES 1.1 / 2.0 | ✅ via QtQuick/QOpenGL/`QOpenGLFunctions` | SGX530 is GLES 2.0 only; no 3D headroom. |
| GStreamer & GLib / PulseAudio | ✅ underneath QtMultimedia | Link `gstreamer-0.10` / `pulse` only if you really need raw APIs; verify dev headers in the sysroot. |
| QmSystem (energy, device mode, backlight, time) | ❌ not listed | `Qt.application.active`, `QScreen`, QtSensors start/stop, `QTimer`, D-Bus if needed. |
| Resource Policy (`libresourceqt`) | ❌ not listed | No resource-app-class support in the Qt 5 port; apps are ordinary windows. |
| Events Feed / Notification API / Transfer UI / In-App Analytics / NDEF Push | ❌ not listed | Qt 4 platform APIs. Use in-app banners/inbox, in-app transfer progress/cancel; no analytics/NFC push. A system notification over D-Bus: `notifications.md` (not tested from an app). |
| Accounts-Qt / SignOn / GConf | ❌ not listed | App-private accounts & `QSettings`/JSON/SQLite. |
| FCam | ❌ not listed | QtMultimedia `Camera` (primary 8 MP / secondary VGA; `GRP::video`). |
| Telepathy-Qt4 | ❌ not listed | Messaging integration in the stock app is done by external daemons/pybridge on Qt 4; not available to Qt 5 apps. |
| QtSparql | ❌ not listed | Use Tracker via Contacts/DocGallery modules only. |

**Rule:** if a library is not in the documented Qt 5 runtime module list, do not assume it exists —
check `$WORK/sysroot/opt/qt5` / link test first, otherwise treat as unavailable and use the
fallback above. The full Qt 4 API docs remain the only reference for those Qt 4-only APIs.

## Quick links

- API overview (main page): <https://mirror.ott.net/meego/html/main.html> · <https://n9.dy.fi/meego/html/main.html>
- Tree data (machine-readable index of every API page): <https://n9.mpw.sh/developers/html/treedata.js>
- Category pages: `https://n9.mpw.sh/developers/html/categories/{Application_Frameworks,Communications,Graphics,Location,Multimedia,Personal_Information_Management,System,MeeGo_API,Nokia_Specific_APIs}.html`
- Qt Quick Components: <https://n9.mpw.sh/developers/html/qt-components/qt-components.html> (+ extras: `…/qt-components-extras/qt-components-extras.html`)
- Qt 4.7 index: <https://n9.mpw.sh/developers/html/qt4/index.html> · Qt Mobility 1.2 index: <https://n9.mpw.sh/developers/html/qtmobility/index.html>
