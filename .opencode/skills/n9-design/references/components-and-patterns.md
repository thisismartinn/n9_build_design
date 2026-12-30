# N9 UI components & QML patterns (Qt 5.15 Harmattan)

Verified against `zsavajji/qt5-harmattan` (`sample-app/main.qml`, `docs/developing.md`) and
`zsavajji/mt-components` (`qmldir`s, `showcase/qml/`, `AGENTS.md`). When a property is not shown
here, inspect the installed module (`qt5-meego-components` or `mt-components/imports/`) before
using it — do not guess.

## Imports

```qml
import QtQuick 2.0            // Qt 5.15 runtime for Harmattan
import com.nokia.meego 2.0    // Harmattan components (Qt 5 port of Qt Quick Components)
import QtQuickComponents.Mt 1.0          // optional Meltemi widgets (vendor from mt-components)
import QtQuickComponents.Mt.Theme 1.0
import QtQuickComponents.Mt.Style 1.0
import QtFeedback 5.0         // ThemeEffect haptics, if used
```

QML is compiled into the binary with `CONFIG += qtquickcompiler` (qmake) or QuickCompiler (CMake).

## `com.nokia.meego 2.0` — the native component set

Root and navigation:
- `PageStackWindow` — root window; draws the status bar; `initialPage: Page { … }`; has
  `pageStack` (`push(page)`, `pop()`); `theme.inverted` (bindable).
- `Page` — `title` (header), `tools: ToolBarLayout { … }`, content children; `Page.status`
  (`PageStatus.Active` / `PageStatus.Inactive`).
- `ToolBarLayout`, `ToolIcon` (`iconId: "toolbar-back"`, `"toolbar-view-menu"`; `onClicked`).
- `Menu` + `MenuLayout` + `MenuItem` (`text`, `onClicked`) — opened from a ToolIcon, usually
  anchored to the bottom-right menu icon.

Content:
- `Label` (`text`, `font.pixelSize`, …), `TextField` (`placeholderText`, `text`, `width`),
  `TextArea`, `Button` (`text`, `onClicked`, `enabled`), `ButtonLayout`/`ButtonRow` for dialog
  button rows, `Switch` (`checked`), `Slider`, `ProgressBar`, `BusyIndicator`, `ScrollDecorator`.
- Dialogs: `QueryDialog` (`titleText`, `message`, `acceptButtonText`, `rejectButtonText`,
  `onAccepted`/`onRejected`), `SelectionDialog` (`titleText`, `model`, `selectedIndex`,
  `onAccepted`), `CommonDialog` (`titleText`, `content`, `buttons`), `InfoBanner` (`text`,
  `show()`). Verify property names in the module if unsure.
- `Screen` attached property for orientation control (`Screen.allowedOrientations`,
  `Screen.Portrait`, `Screen.Landscape`, …) — also usable as `MeeGo.Screen.Portrait` when the
  import is aliased (`import com.nokia.meego 2.0 as MeeGo`).
- `theme` context object: `Binding { target: theme; property: "inverted"; value: dark.checked }`.

### Verified minimal skeleton (from the official sample)

```qml
import QtQuick 2.0
import com.nokia.meego 2.0

PageStackWindow {
    initialPage: Page {
        title: qsTr("My app")
        tools: ToolBarLayout {
            ToolIcon { iconId: "toolbar-view-menu"; anchors.right: parent.right; onClicked: menu.open() }
        }
        Column {
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 16
            Label { text: qsTr("Title"); font.pixelSize: 32 }
            TextField { width: parent.width; placeholderText: qsTr("Type here") }
            Button { text: qsTr("Say hello"); onClicked: banner.show() }
            Row { spacing: 16; Switch { id: dark } Label { text: qsTr("Inverted theme"); anchors.verticalCenter: parent.verticalCenter } }
        }
        Binding { target: theme; property: "inverted"; value: dark.checked }
        InfoBanner { id: banner; text: qsTr("Hello from Qt ") + Qt.application.version }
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
    title: qsTr("Details")
    tools: ToolBarLayout {
        ToolIcon { iconId: "toolbar-back"; anchors.left: parent.left; onClicked: pageStack.pop() }
        ToolIcon { iconId: "toolbar-view-menu"; anchors.right: parent.right; onClicked: pageMenu.open() }
    }
    // content…
}
// push: pageStack.push(detailPage)   pop: pageStack.pop()
```
Only attach one toolbar per page (either `tools:` with both icons, or inherit via `PageStackWindow`).

### List page (native look)

```qml
Page {
    id: listPage
    title: qsTr("Items")
    tools: ToolBarLayout {
        ToolIcon { iconId: "toolbar-back"; anchors.left: parent.left; onClicked: pageStack.pop() }
    }
    ListView {
        id: list
        anchors.fill: parent
        anchors.topMargin: 8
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
                    Label { text: model.title; font.pixelSize: 26 }
                    Label { text: model.subtitle; font.pixelSize: 20 }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: { pageStack.push(detailPage); } }
        }
        ScrollDecorator {}
    }
}
```
For Meltemi-styled rows use `mt-components`: `ListItem`, `ListActionItem`, `ListIconItem`,
`ListThumbnailItem`, `ListSectionItem` (import `QtQuickComponents.Mt 1.0`).

### Settings page

```qml
Page {
    title: qsTr("Settings")
    Flickable {
        anchors.fill: parent
        contentHeight: col.height + 32
        Column {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 18
            Row {
                width: parent.width
                Label { text: qsTr("Dark theme"); anchors.verticalCenter: parent.verticalCenter; width: parent.width - darkSwitch.width }
                Switch { id: darkSwitch; anchors.right: parent.right; onCheckedChanged: appSettings.dark = checked }
            }
            Label { text: qsTr("Volume") }
            Slider { width: parent.width; minimumValue: 0; maximumValue: 100; value: 50 }
        }
        ScrollDecorator {}
    }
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
}
SelectionDialog {
    id: picker
    titleText: qsTr("Choose an option")
    model: ListModel { ListElement { name: "One" } ListElement { name: "Two" } }
    onAccepted: apply(selectedIndex)
}
InfoBanner { id: banner; text: qsTr("Saved") }
```

### Orientation, states, haptics

```qml
Page {
    // lock orientation when the layout requires it (verify enum names in the module):
    // Screen.allowedOrientations: Screen.Portrait
    BusyIndicator { anchors.centerIn: parent; running: loader.status === Loader.Loading }
    Label { visible: list.count === 0 && !busy; anchors.centerIn: parent; text: qsTr("Nothing here yet") }
    // retry: Button { text: qsTr("Try again"); onClicked: reload() }
}
```

```qml
import QtFeedback 5.0
ThemeEffect { id: tap; effect: ThemeEffect.Press }     // play on key presses/selection
// MouseArea { onClicked: { tap.play(); … } }
```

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
