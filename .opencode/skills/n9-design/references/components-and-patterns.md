# N9 UI components & QML patterns (Qt 5.15 Harmattan)

Verified against `zsavajji/qt5-harmattan` (`sample-app/main.qml`, `docs/developing.md`) and
`zsavajji/mt-components` (`qmldir`s, `showcase/qml/`, `AGENTS.md`). When a property is not shown
here, inspect the installed module (`qt5-meego-components` or `mt-components/imports/`) before
using it — do not guess. Before writing QML also read `qml-pitfalls.md` (what the real components do
that these snippets cannot show).

## Imports

```qml
import QtQuick 2.0            // Qt 5.15 runtime for Harmattan
import com.nokia.meego 2.0    // Harmattan components (Qt 5 port of Qt Quick Components)
import QtQuickComponents.Mt 1.0          // optional Meltemi widgets (vendor from mt-components)
import QtQuickComponents.Mt.Theme 1.0 as MtTheme   // qualified: com.nokia.meego has its own `Theme`
import QtQuickComponents.Mt.Style 1.0
import QtFeedback 5.0         // ThemeEffect haptics, if used
```

QML is compiled into the binary with `CONFIG += qtquickcompiler` (qmake) or QuickCompiler (CMake).

## `com.nokia.meego 2.0` — the native component set

Root and navigation:
- `PageStackWindow` — root window; draws the status bar; `initialPage: Page { … }`; has
  `pageStack` (`push(page)`, `pop()`); `theme.inverted` (bindable).
- `Page` — `tools: ToolBarLayout { … }`, `orientationLock`, content children; `Page.status`
  (`PageStatus.Active` / `PageStatus.Inactive`). It has **no `title`**.
- `PageHeader` — `text`, `color`, `textColor`; a child at the top of the page. Anchor content below it.
- `ToolBarLayout`, `ToolIcon` (`iconId: "toolbar-back"`, `"toolbar-view-menu"`; `onClicked`).
- `Menu` + `MenuLayout` + `MenuItem` (`text`, `onClicked`) — opened from a ToolIcon, usually
  anchored to the bottom-right menu icon.

Content:
- `Label` (`text`, `font.pixelSize`, …), `TextField` (`placeholderText`, `text`, `width`),
  `TextArea`, `Button` (`text`, `onClicked`, `enabled`), `ButtonRow`/`ButtonColumn` for groups of
  buttons, `Switch` (`checked`), `Slider`, `ProgressBar`, `BusyIndicator`, `ScrollDecorator`.
- Dialogs: `QueryDialog` (`titleText`, `message`, `acceptButtonText`, `rejectButtonText`,
  `onAccepted`/`onRejected`), `SelectionDialog` (`titleText`, `model`, `selectedIndex`,
  `onAccepted`), `Dialog` (custom content), `Sheet` (`acceptButtonText`, `rejectButtonText`,
  `content`), `InfoBanner` (`text`, `show()`; no signal to handle a tap). Verify property names in
  the module if unsure. There is no `CommonDialog`, `TabBar` or `ButtonLayout` type here.
- Orientation: `Page.orientationLock` (`PageOrientation.Automatic`, `LockPortrait`,
  `LockLandscape`). `Screen` is a module singleton, not an attached property; a page overwrites
  `screen.allowedOrientations` when it activates.
- `theme` context object: `Binding { target: theme; property: "inverted"; value: dark.checked }`.

### Minimal skeleton (adapted from the official sample)

```qml
import QtQuick 2.0
import com.nokia.meego 2.0

PageStackWindow {
    initialPage: Page {
        tools: ToolBarLayout {
            ToolIcon { iconId: "toolbar-view-menu"; anchors.right: parent.right; onClicked: menu.open() }
        }
        PageHeader { id: header; text: qsTr("My app") }
        Column {
            anchors { left: parent.left; right: parent.right; top: header.bottom; margins: 16 }
            spacing: 16
            TextField { width: parent.width; placeholderText: qsTr("Type here") }
            Button { text: qsTr("Say hello"); onClicked: banner.show() }
            Row { spacing: 16; Switch { id: dark } Label { text: qsTr("Inverted theme"); anchors.verticalCenter: parent.verticalCenter } }
        }
        Binding { target: theme; property: "inverted"; value: dark.checked }
        InfoBanner {
            id: banner
            text: qsTr("Hello from Qt ") + Qt.application.version
            z: 100; y: header.height + 8; visible: scale > 0    // idle banners take taps otherwise
        }
        Menu {
            id: menu
            MenuLayout { MenuItem { text: qsTr("Quit"); onClicked: Qt.quit() } }
        }
    }
}
```

### Second page with Back (bottom-left) and Menu (bottom-right)

```qml
Page {
    id: detailPage
    tools: ToolBarLayout {
        ToolIcon { iconId: "toolbar-back"; anchors.left: parent.left; onClicked: pageStack.pop() }
        ToolIcon { iconId: "toolbar-view-menu"; anchors.right: parent.right; onClicked: pageMenu.open() }
    }
    PageHeader { id: header; text: qsTr("Details") }
    // content anchored to header.bottom…
    Menu { id: pageMenu; MenuLayout { MenuItem { text: qsTr("About") } } }
}
// push: pageStack.push(detailPage)   pop: pageStack.pop()
```
Only attach one toolbar per page (either `tools:` with both icons, or inherit via `PageStackWindow`).

### List page (native look)

```qml
Page {
    id: listPage
    tools: ToolBarLayout {
        ToolIcon { iconId: "toolbar-back"; anchors.left: parent.left; onClicked: pageStack.pop() }
    }
    PageHeader { id: header; text: qsTr("Items") }
    ListView {
        id: list
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom }
        clip: true
        model: myModel                    // ListModel / QAbstractListModel
        delegate: Item {
            width: list.width
            height: 72                     // comfortable fingertip target
            Row {
                anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
                spacing: 12
                Image { source: model.iconSource; width: 40; height: 40; anchors.verticalCenter: parent.verticalCenter; sourceSize.width: 40; sourceSize.height: 40 }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 52
                    Label { text: model.title; font.pixelSize: 26; width: parent.width; textFormat: Text.PlainText
                            wrapMode: Text.NoWrap; maximumLineCount: 1; elide: Text.ElideRight }
                    Label { text: model.subtitle; font.pixelSize: 20; width: parent.width; textFormat: Text.PlainText
                            wrapMode: Text.NoWrap; maximumLineCount: 1; elide: Text.ElideRight }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: { pageStack.push(detailPage); } }
        }
    }
    ScrollDecorator { flickableItem: list }      // sibling, not a child of the list
}
```
For Meltemi-styled rows use `mt-components`: `ListItem`, `ListActionItem`, `ListIconItem`,
`ListThumbnailItem`, `ListSectionItem` (import `QtQuickComponents.Mt 1.0`).

### Settings page

```qml
Page {
    PageHeader { id: header; text: qsTr("Settings") }
    Flickable {
        id: flick
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom }
        clip: true
        contentHeight: col.height + 32
        Column {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 18
            Item {
                width: parent.width; height: 64
                Label { text: qsTr("Dark theme"); anchors.verticalCenter: parent.verticalCenter; width: parent.width - darkSwitch.width - 16 }
                Switch {
                    id: darkSwitch
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    property bool ready: false
                    Binding { target: darkSwitch; property: "checked"; value: appSettings.dark }   // survives taps
                    onCheckedChanged: if (ready && checked !== appSettings.dark) appSettings.dark = checked
                    Component.onCompleted: ready = true
                }
            }
            Label { text: qsTr("Volume") }
            Slider { width: parent.width; minimumValue: 0; maximumValue: 100; value: 50 }
        }
    }
    ScrollDecorator { flickableItem: flick }
}
```

### Dialogs and transient feedback

```qml
QueryDialog {
    id: confirm
    titleText: qsTr("Delete item?")
    message: qsTr("This cannot be undone.")
    acceptButtonText: qsTr("Delete")
    rejectButtonText: qsTr("Cancel")
    onAccepted: deleteItem()
    visible: status !== DialogStatus.Closed     // a closed dialog still takes taps
}
SelectionDialog {
    id: picker
    titleText: qsTr("Choose an option")
    model: ListModel { ListElement { name: "One" } ListElement { name: "Two" } }
    onAccepted: apply(selectedIndex)
    visible: status !== DialogStatus.Closed
}
InfoBanner { id: banner; text: qsTr("Saved"); visible: scale > 0 }
// all three are direct children of the Page, never inside a Column or Row
```

### Orientation, states, haptics

```qml
Page {
    orientationLock: PageOrientation.LockPortrait    // only when the layout requires it
    BusyIndicator { anchors.centerIn: parent; running: loader.status === Loader.Loading; visible: running }
    Label { visible: list.count === 0 && !busy; anchors.centerIn: parent; text: qsTr("Nothing here yet") }
    // retry: Button { text: qsTr("Try again"); onClicked: reload() }
}
```

```qml
import QtFeedback 5.0
ThemeEffect { id: tap; effect: ThemeEffect.Press }     // play on key presses/selection
// MouseArea { onClicked: { tap.play(); … } }
```
A static import makes the page depend on QtFeedback. To keep the page loading without the module,
create the effect at run time (`qml-pitfalls.md` §21). Neither way stops `play()` from segfaulting
under qemu: in qemu tests, set the effect to `null` (reproduced under qemu).

## Meltemi (`mt-components`) — extra widgets & alternative look

`https://github.com/zsavajji/mt-components` (v0.7, Dec 2026) ports the cancelled Meltemi widget
gallery to Qt 5.15 / Qt Quick 2 on the N9, on top of the same `qt5-harmattan` runtime.

- Modules (copy needed `imports/` folders into the app and add them to the QML import path/qrc):
  - `QtQuickComponents.Mt` — `ApplicationWindow`, `Page`, `PageStack`, `PageStatus`,
    `DialogStatus`, `PageOrientation`, `ToolBar`, `ToolBarLayout`, `ToolIcon`, `ToolButton`,
    `Button`, `ButtonRow`, `Label`, `TextField`, `TextArea`, `Switch`, `Slider`, `ProgressBar`,
    `BusyIndicator`, `ScrollDecorator`, `ListItem`, `ListActionItem`, `ListIconItem`,
    `ListThumbnailItem`, `ListSectionItem`, `Menu`, `MenuLayout`, `MenuItem`, `ContextMenu`,
    `FilterMenu`, `OptionMenu`, `QueryDialog`, `SelectionDialog`, `CommonDialog`,
    `DatePicker`, `TimePicker`, `CalendarView`, `ColorPicker`, `ContactPicker`, `TabBar`,
    `Tab`, `TabsPage`, `Tumbler`, `ViewHeader`, `Screen`, …
  - `QtQuickComponents.Mt.Theme` — singleton `Theme`; `QtQuickComponents.Mt.Style` — styles.
  - `Savvy` — `Button`, `Toggle`, `SearchBar`, `Toolbar`, `TitleBar`, `PageStack`, `Page`,
    `Panel`, `OptionList`, `FilterList`, `BottomBar`, `Tab`, `SwipeTransition`…
  - `SPhone` — `STextInput`, `STextEdit`, `STitleBar`, `SListHighlight`, `SBattery`, `SSlider`,
    `STextButton`, …
  - `com.nokia.widgets` / `com.nokia.videocomponent` — widget demos.
- Import: `import QtQuickComponents.Mt 1.0` (plus `.Theme 1.0` / `.Style 1.0` as needed).
  `ApplicationWindow { initialPage: pageList; appIcon: Image {…}; ToolBar { BackIcon {} } }` in
  Mt's own gallery corresponds to `PageStackWindow`/`ToolBarLayout` in `com.nokia.meego`.
- **Licensing:** `imports/` contains original Nokia Meltemi QML and artwork (Nokia copyright) —
  keep the file headers/notices; vendor only what you use; don't relicense it.
- Build/test in the mt repo: `QT5=<sdk> VERSION=x scripts/package.sh`; deploy
  `scripts/deploy.sh` (→ `/home/user/mtc`); run `scripts/run.sh --app 6`; load smoke test
  `ENV=QML_XHR_ALLOW_FILE_READ=1 scripts/run.sh tests/load-all.qml 60`; style per `AGENTS.md`
  (4-space indent, camelCase properties, PascalCase QML filenames, Qt Quick 2.0 compatibility).
- When to choose Mt: when you want the Meltemi look (different header/list/button style,
  pickers like `CalendarView`/`ColorPicker`/`Tumbler`), or a widget `com.nokia.meego 2.0` lacks.
  Otherwise prefer `com.nokia.meego 2.0` — it is the classic Harmattan/N9 look and is what the
  runtime ships (`qt5-meego-components`).

## Performance recipes (SGX530, 1 GB)

- `ListView` delegates: no `ShaderEffect`, no `DropShadow`, no blur; images via `sourceSize`
  to decode at display size; avoid `Component.onCompleted` heavy work in delegates.
- `QtGraphicalEffects` blurs/shadows only on static content, with `cached: true`.
- Lazy-load subpages with separate QML files pushed on `pageStack`; unload on
  `PageStatus.Inactive` when heavy.
- Compile QML (`qtquickcompiler`) and start pages light — no Qt 5 applauncherd boosting exists.
- `QSG_ATLAS_SIZE_LIMIT=1` (mt-components main.cpp) avoids SGX530 texture-atlas stalls when
  streaming new pages/images; use it if you see multi-hundred-ms hitches on first page open.
- No WebView/Qt Location/BLE in this runtime — design native QML screens or hand off to the
  browser.
- Screen: 480×854 logical pixels; assets 1×; SVG/9-slice for scalable chrome; WebP/JPEG photos.

## Asset quick-spec

| Asset | Spec |
|---|---|
| Launcher icon | 80×80 PNG, Harmattan squircle, accent colour; installed at `/usr/share/icons/hicolor/80x80/apps/<app>80.png` |
| Toolbar icons | monochrome, platform `iconId`s or custom matching weight |
| Splash | avoid depending on it; if used, match app background, no logos |
| Photos/illustrations | 480×854 max viewport; 1×; keep list thumbnails ≤ 96 px |
| Text | Nokia Pure via theme; `qsTr()` everywhere; test long strings |
