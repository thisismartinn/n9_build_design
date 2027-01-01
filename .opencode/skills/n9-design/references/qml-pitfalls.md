# Pitfalls of the real `com.nokia.meego 2.0` (Qt 5.15 Harmattan)

For any N9 QML app. Lessons from building a real one. Checked 1 Jan 2027 against the `qt5-harmattan` SDK sysroot
(Qt 5.15.19). Read this before writing QML, and again when a page is blank, a tap does nothing or
rows overlap. None of these show with desktop stand-in components unless the stand-ins copy the real
behaviour.

**Evidence levels** (each lesson says which it has):

- **seen on a real N9** — the symptom was reported from a phone. It does not mean the fix was
  re-tested there unless it says so.
- **reproduced under qemu** — run with the real ARM components under `qemu-arm-static`, offscreen.
- **host only** — desktop Qt with stand-in components.
- **inferred** — read from the component source, not run.

**Catch them:** `n9-build` → `scripts/check-qml-qemu.sh` (unknown types and properties, name
clashes) and `n9-build` → `references/testing-without-a-phone.md` (taps, popups, page stack).

## Index

| You see | Section |
|---|---|
| Black screen, theme colours `undefined` | 1 |
| Blank page, `non-existent property` / `is not a type` | 1–5 |
| Page rotates although it should not | 4 |
| Tap does nothing, or triggers something invisible | 6, 7 |
| Rows drawn on top of each other, blank gap | 8, 10 |
| Text overruns, buttons off screen, frozen spinner, no scroll bar | 10–13 |
| Sheet or text area behaves oddly | 14–16 |
| Slow or blank page during a transition, dead navigation | 17–20 |
| Page fails because of haptics or audio | 21 |
| Status bar clock does not move | 22 |

---

## 1. An app type with a real module's type name is shadowed (black screen)

- **Symptom:** black screen on the phone; every property of the app's own `Theme` singleton reads
  `undefined`. Host tests with stand-ins pass.
- **Cause:** the module's C++ plugin registers its own `Theme` type (also `Screen`, `Locale`,
  `PageStatus` and others), and its `qmldir` ships `PageHeader`, `Label`, `Style` and many more.
  - The module's C++-registered `Theme` beats an app or third-party **unqualified** `Theme`,
    whatever the import order.
  - The module's QML type `PageHeader` beats the app's when the app's comes from the implicit
    same-directory import, or from a directory imported *before* `com.nokia.meego`. From a directory
    imported *after* it, the app's wins, so the same name means different things in different files.
- **Fix:** prefix app types. For a third-party singleton called `Theme` (for example
  `QtQuickComponents.Mt.Theme`), import it qualified: `import … 1.0 as Mt`, then `Mt.Theme`.

```
# qmldir
singleton MyTheme 1.0 MyTheme.qml     # not: Theme
MyPageHeader 1.0 MyPageHeader.qml     # not: PageHeader
```

- **Catch it:** a build gate that fails when an app `qmldir` entry or QML file name equals a type
  name of the module (SDK `qmldir` plus the plugin's registrations). `check-qml-qemu.sh` does this
  for file names. A compile check alone does **not** see it: the page compiles.
- **Evidence:** seen on a real N9 (black screen with `Theme` and `PageHeader`); import-order cases
  reproduced under qemu with test files. The qualified-import case was tested with a stand-in module
  named `Theme`, not with mt-components itself.
- **Related (inferred from `plugin.cpp`):** the plugin also sets the context properties `theme`,
  `screen`, `locale`, `inputContext`, `platformWindow`, `UiConstants`, `dateTime` and
  `textTranslator`; do not reuse those names for your own context properties.

## 2. `Page` has no `title`

- **Symptom:** `Cannot assign to non-existent property "title"`; the window stays empty.
- **Cause:** `com.nokia.meego 2.0` `Page` draws no header. `PageHeader` exists, and its property is
  `text`, not `title`.
- **Fix:** draw a header and anchor the content below it.

```qml
Page {
    PageHeader { id: header; text: qsTr("Details") }   // black bar; `color`, `textColor` change it
    Column { anchors { top: header.bottom; left: parent.left; right: parent.right; margins: 16 } }
}
```

- **Catch it:** compile check under qemu.
- **Evidence:** reproduced under qemu.

## 3. `CommonDialog`, `ButtonLayout` and `TabBar` are not types

- **Symptom:** `ButtonLayout is not a type` (same for `CommonDialog`, `TabBar`); page does not load.
- **Cause:** they are not in the module's `qmldir`. (A `CommonDialog.qml` file is in the folder, but
  it is not exported.) `mt-components` has its own types with some of these names.
- **Fix:** `ButtonRow` / `ButtonColumn`; `Dialog`, `QueryDialog` or `SelectionDialog`; tabs as
  `TabButton`s in a `ButtonRow` inside the `ToolBarLayout`, with a `TabGroup`. `TabBarLayout` loads
  but logs that it is deprecated.

```qml
TabGroup { id: tabs; anchors.fill: parent; currentTab: first; Page { id: first } Page { id: second } }
ToolBarLayout {
    ButtonRow {
        TabButton { tab: first;  text: qsTr("First") }
        TabButton { tab: second; text: qsTr("Second") }
    }
}
```

- **Catch it:** check every component name against the SDK's `com/nokia/meego/qmldir`.
- **Evidence:** reproduced under qemu.

## 4. Lock orientation with `Page.orientationLock`

- **Symptom:** pages rotate although they were meant to be portrait;
  `Screen.allowedOrientations: …` written as an attached property fails with
  `Non-existent attached object`.
- **Cause:** every `Page` has `orientationLock` (default `Automatic`) and writes
  `screen.allowedOrientations` when it activates, so setting the screen property once is undone by
  the next page.
- **Fix:** set the lock on every page that must stay portrait; leave viewers on the default.

```qml
Page { orientationLock: PageOrientation.LockPortrait }
```

- **Catch it:** push a second page and read `screen.allowedOrientations`.
- **Evidence:** rotation seen on a real N9; the reset (assigned value replaced on the next push)
  reproduced under qemu.

## 5. `InfoBanner` and `Switch` have no `clicked`; a tap removes a `Switch` binding

- **Symptom:** a whole page is missing and the log says
  `Cannot assign to non-existent property "onClicked"`; or a switch stops following its setting
  after the first tap.
- **Cause:** `InfoBanner` has only `text`, `iconSource`, timing and margins; its own `MouseArea`
  hides it on tap, and it hides itself after 3000 ms. `Switch` assigns `checked` itself on a tap,
  which destroys `checked: setting`.
- **Fix:** a banner is information only. Put an action in the page (a `Button` or your own strip) or
  in a `QueryDialog`. Drive a switch with a `Binding` element and write back once complete:

```qml
InfoBanner { id: banner }                                   // banner.text = …; banner.show()
Button { visible: failed; text: qsTr("Retry"); onClicked: retry() }

Switch {
    id: sw
    property bool ready: false
    Binding { target: sw; property: "checked"; value: settings.enabled }
    onCheckedChanged: if (ready && checked !== settings.enabled) settings.enabled = checked
    Component.onCompleted: ready = true
}
```

- **Catch it:** compile check; a test that taps the switch, then changes the setting from code.
- **Evidence:** the missing banner signal was seen on a real N9; the lost binding and the `Binding`
  form (two taps, three writes from code) reproduced under qemu.

## 6. An idle `InfoBanner` swallows taps

- **Symptom:** a header button or the controls along one edge of a portrait page do not react, with
  nothing visible on top of them.
- **Cause:** an idle banner has `scale: 0` but `visible: true` and 64 px of height. Qt 5.15 delivers
  presses to a zero-scale item as if it had no transform, so it takes them in window coordinates.
  With portrait content turned 270 degrees in the landscape window, that is a strip down one side of
  the page.
- **Fix:**

```qml
InfoBanner { visible: scale > 0 }     // idle: hidden; show() still works
```

- **Catch it:** tap a grid over the page with the banner idle (testing reference, "turned window").
- **Evidence:** reproduced under qemu (grid taps lost with an idle banner, none extra with the
  line). A compile check and host tests do not show it.

## 7. A closed or never-opened `QueryDialog` / `SelectionDialog` still takes taps

- **Symptom:** a tap on empty space, or on another control, presses an invisible dialog button: for
  example it confirms a delete the user just cancelled.
- **Cause:** a closed dialog is only faded to `opacity: 0`. It stays `visible`, and Qt Quick
  delivers presses to it. Idle `Menu`, `ContextMenu` and `Sheet` lost no taps.
- **Fix:** on **every** dialog; `open()` and `close()` keep working.

```qml
QueryDialog     { visible: status !== DialogStatus.Closed }
SelectionDialog { visible: status !== DialogStatus.Closed }
```

- **Catch it:** open, cancel, then tap where the accept button was and count `accepted`. Or grep:
  every dialog declaration must carry the line.
- **Evidence:** reproduced under qemu (`onAccepted` fired repeatedly from blind taps on a dialog that
  had never been opened).

## 8. Never declare popups inside a `Column` or `Row`

- **Symptom:** rows and buttons drawn on top of each other, or a blank gap, on the phone only.
- **Cause:** `QueryDialog` and `InfoBanner` are visible `Item`s with a size even when closed. A
  dialog collapses the positioner (all siblings at `y: 0`, height 0); a banner reserves 64 px.
- **Fix:** dialogs, banners and menus are direct children of the `Page`. A reusable page template
  should route them into a page-level layer.

```qml
Page {
    Column { id: content; anchors.fill: parent }
    QueryDialog { visible: status !== DialogStatus.Closed }   // sibling of content, not a child
    InfoBanner  { visible: scale > 0 }
}
```

- **Catch it:** check each positioner's `height` under qemu, or grep page templates.
- **Evidence:** overlaps seen on a real N9; cause reproduced under qemu.

## 9. `InfoBanner` has no `z` and no notion of your header

- **Symptom:** the banner is hidden behind a header declared after it, or covers the header.
- **Cause:** it sits at `x: 8; y: 8` with width `parent.width - 16`, sets no `z`, and needs a parent.
- **Fix:** one banner component for the whole app, a page-level child:

```qml
InfoBanner { z: 100; y: header.height + 8; visible: scale > 0 }
```

- **Evidence:** host only (placement read from `InfoBanner.qml`; the real banner's look was not
  checked on a phone).

## 10. `Label` wraps by default and renders markup

- **Symptom:** long names run into the status bar or the next row although `elide` is set; or a
  received name containing `<b>` or `<img src=…>` is rendered, and an image can make the app fetch a
  remote URL.
- **Cause:** `Label` has `wrapMode: Text.Wrap`, so `elide` alone leaves several lines; and it is a
  `Text` with `textFormat: AutoText`. `InfoBanner` exposes only its `text`, so its label cannot be
  switched to plain. The same goes for **dialogs**: `QueryDialog` draws `titleText` and `message`
  in plain `Text` items with no `textFormat` (so `AutoText`) and offers no property to change it; check
  any other component that shows your string.
- **Fix:** app components for one-line and plain text; use them for every string from outside.

```qml
// LineLabel.qml — give it a width
Label { wrapMode: Text.NoWrap; maximumLineCount: 1; elide: Text.ElideRight; textFormat: Text.PlainText }

// PlainLabel.qml
Label { textFormat: Text.PlainText }

// banner and dialog text from outside: these cannot be switched to plain, so remove the markup opener
function plain(s) { return String(s).replace(/</g, "\u2039") }
banner.text = plain(message)
deleteDialog.message = plain(qsTr("Delete %1?").arg(senderName))
```

- **Catch it:** a gate that rejects bare `Text`/`Label` for outside strings; the host layout checker
  in `long-lists-and-text-input.md`.
- **Evidence:** overlaps seen on a real N9; defaults reproduced under qemu; the remote fetch was
  seen on a host with stand-ins. The dialog case is inferred from the component source, not seen on a
  device.

## 11. `Button` is 322 px wide whatever its text

- **Symptom:** two buttons side by side run off the 480 px screen.
- **Cause:** the default style has a fixed 322 × 51.
- **Fix:** stack at full width, or use `ButtonRow` (it divides its width) / `ButtonColumn`.

```qml
Column {
    anchors { left: parent.left; right: parent.right; margins: 16 }
    spacing: 6
    Button { width: parent.width; text: qsTr("Continue") }
    Button { width: parent.width; text: qsTr("Cancel") }
}
```

- **Evidence:** seen on a real N9; sizes reproduced under qemu.

## 12. `BusyIndicator` draws even when not running

- **Symptom:** a frozen spinner stays on screen.
- **Cause:** `running` only drives the animation; visibility is not bound to it.
- **Fix:** `BusyIndicator { running: loading; visible: running }`
- **Evidence:** reproduced under qemu.

## 13. `ScrollDecorator` is a sibling of its view, with `flickableItem` set

- **Symptom:** no scroll indicator, or anchor errors.
- **Cause:** it `anchors.fill`s its `flickableItem`, which is `null` by default. Written inside a
  `ListView` / `Flickable` it gets none; and it cannot anchor to a grandparent.
- **Fix:**

```qml
ListView { id: list; anchors.fill: parent }
ScrollDecorator { flickableItem: list }
```

- **Evidence:** reproduced under qemu.

## 14. A `Sheet` leaves its page: close it yourself and accept once

- **Symptom:** the sheet stays on screen after another page covers its owner, or the accept handler
  runs twice.
- **Cause:** `open()` reparents the sheet to the window content. After its button it slides out for
  about 450 ms and is still visible and tappable.
- **Fix:**

```qml
Sheet {
    id: sheet
    property bool done: false
    onStatusChanged: if (status === DialogStatus.Opening) done = false
    onAccepted: if (!done) { done = true; submit() }     // keep its strings unchanged while it slides
}
onStatusChanged: if (status === PageStatus.Deactivating) sheet.close()   // on the Page
```

- **Catch it:** push a page over an open sheet and read `sheet.status`; call
  `sheet.acceptButton.clicked()` twice.
- **Evidence:** reproduced under qemu.

## 15. A multi-line `TextArea` scrolls any `Flickable` above it

- **Symptom:** in a composer wrapped in a `Flickable`, the typed lines scroll out of the field.
- **Cause:** `TextArea`'s helper looks for a `Flickable` ancestor and scrolls it as if it were the
  page, to keep the cursor above the keyboard. It also sizes itself to its text, so an outside
  `height` is only a minimum.
- **Fix:** a height-limited clipping `Item`, moved by the cursor rectangle:

```qml
Item {
    height: Math.min(area.height, 160); clip: true
    TextArea {
        id: area
        width: parent.width
        y: {
            var r = positionToRectangle(cursorPosition)
            return Math.min(0, parent.height - r.y - r.height - 12)
        }
    }
}
```

  Dragging does not scroll such a field; the cursor does.
- **Evidence:** the scrolling is host only (helper read, copied into a stand-in). The self-sizing and
  the snippet's geometry with 1 and 10 lines reproduced under qemu. Not typed on a phone.

## 16. Close the keyboard before opening a menu

- **Symptom:** a menu opened while typing competes with the keyboard, and the toolbar is gone.
- **Cause:** `PageStackWindow` hides the toolbar while the keyboard is visible, and focus keeps the
  keyboard up.
- **Fix:**

```qml
function openMenu() {
    textField.platformCloseSoftwareInputPanel()
    page.forceActiveFocus()
    menu.open()
}
```

- **Evidence:** inferred (read from `PageStackWindow.qml` and `TextField.qml`; not tried on a phone).

---

## 17. A pushed page is 0 × 0 while it is created

- **Symptom:** a page with a long list opens slowly; far more delegates are built than fit.
- **Cause:** `PageStack` creates the page hidden at 0 × 0 and sizes it later. At width 0, delegates
  that compute their height from the width have none, so the view keeps building.
- **Fix:** hold back the model until the page has a size.

```qml
ListView {
    id: list
    width: page.width
    property bool taken: false
    readonly property bool sized: page.width > 0 && page.height > 0
    model: null
    onSizedChanged: if (sized && !taken) { model = rows; taken = true; positionViewAtEnd() }
    height: taken ? page.height : 0
}
```

  (Drop `positionViewAtEnd()` for a list that starts at the top.)
- **Catch it:** count `Component.onCompleted` calls of the delegate during a push.
- **Evidence:** reproduced under qemu: 50 rows, 50 delegates before and 8–9 after. Page creation went
  from about 1.1 s to 0.3 s — emulator times, not phone times.

## 18. Release a page's data when it is `Inactive`, not at the tap

- **Symptom:** the page goes blank while it slides away.
- **Cause:** the back handler clears the model before the 500 ms pop has finished; and a `pop()` can
  be ignored (section 19).
- **Fix:**

```qml
Page {
    property bool leaving: false          // not `left`: that is a FINAL property of Item
    function back() { leaving = !!pageStack.pop() }
    function release() { if (leaving) { leaving = false; store.close() } }
    onStatusChanged: if (status === PageStatus.Inactive) release()
    Component.onDestruction: release()
}
```

- **Evidence:** reproduced under qemu (release about 500 ms after the tap).

## 19. `PageStack` ignores `push` and `pop` during a transition

- **Symptom:** a fast double tap, or an event during a slide, runs the side effects (item opened,
  marked read) but no page appears; `push` returns `undefined`.
- **Cause:** animated `push` / `pop` / `replace` return early while a transition runs. Transitions
  take 500 ms.
- **Fix:** check before doing anything that assumes the page will change.

```qml
onClicked: {
    if (pageStack.busy) return
    store.open(model.key)
    pageStack.push(detailUrl)
}
```

- **Evidence:** reproduced under qemu.

## 20. `clear()` during a slide wedges the stack; `immediate` is the third argument

- **Symptom:** after an automatic route change (sign-out, session expired), no animated push or pop
  works again; `busy` stays `true`.
- **Cause:** `clear()` destroys a page container in mid-transition, so the count of running
  transitions never comes down. Also, the signature is `push(page, properties, immediate)`:
  `push(url, {}, false, true)` passes `immediate: false`.
- **Fix:** wait for `busy` to end, then clear and push immediately.

```qml
property string pending: ""
function route(url) {
    if (win.pageStack.busy) { pending = url; return }
    win.pageStack.clear()
    win.pageStack.push(url, {}, true)          // third argument = immediate
}
Connections {
    target: win.pageStack
    onBusyChanged: if (!win.pageStack.busy && pending !== "") {
        var url = pending; pending = ""; Qt.callLater(route, url)
    }
}
```

- **Catch it:** push, call your route function 50 ms later, then check that an animated push still
  returns a page.
- **Evidence:** reproduced under qemu (the wedge, and that this glue leaves the stack working).

---

## 21. Load optional modules so that a missing one does not take the page down

- **Symptom:** a page fails to load because of haptics or multimedia; the program segfaults under
  qemu when a haptic effect plays; audio silently never starts.
- **Cause:** a static `import QtFeedback` / `QtMultimedia` makes the whole file depend on it.
  Separately, `ThemeEffect.play()` segfaults under qemu (inferred: no vibrator or feedback service
  there). Creating the effect works, so the crash comes only at `play()`, with a static import and
  with run-time creation alike, and `try`/`catch` cannot catch it. Decoders come from the phone's
  GStreamer 0.10: the SDK sysroot has Ogg, Vorbis, FLAC, Speex and WAV elements and **no Opus**, MP3,
  AAC or AMR one, so what plays is known only on a phone. Ogg/Opus did not play on a real N9 and did
  once decoded in the app (`n9-build` → `references/audio.md`).
- **Fix:** create haptics at run time and keep the effect in a property, so the page still loads
  without the module. This does **not** stop the qemu crash: a qemu test sets the property to `null`
  before anything plays. Put the player in its own file behind a `Loader`; show a "cannot play this
  format" state from the player's error; add a watchdog for playback that never advances. Do not
  promise Opus.

```qml
property var effect: null
function buzz() { if (effect) effect.play() }      // a qemu test sets effect = null
Component.onCompleted: {
    try {                                          // guards a missing module only
        effect = Qt.createQmlObject('import QtQuick 2.0; import QtFeedback 5.0; ' +
                                    'ThemeEffect { effect: ThemeEffect.Press }', root, 'haptic')
    } catch (e) { effect = null }
}
Loader { id: audio; source: wanted ? "Player.qml" : ""
         onStatusChanged: if (status === Loader.Error) canPlay = false }
```

```sh
ls $SYSROOT/usr/lib/gstreamer-0.10 | grep -Ei 'opus|vorbis|flac|speex|wav|mp3|aac|amr'
```

- **Catch it:** compile the player file under qemu; set haptic effects to `null` in qemu tests
  (`n9-build` → `references/testing-without-a-phone.md` §5); test every format on the device.
- **Evidence:** reproduced under qemu: a static and a run-time `ThemeEffect` both loaded and then
  segfaulted at `play()`; with the property set to `null` the file ran to its end; a run-time import
  of a missing module was caught; an Ogg/Opus file ended in "No decoder available" with the SDK's
  GStreamer.

---

## 22. The status bar clock stands still

- **Symptom:** the clock in every app's status bar keeps the time from app start.
- **Cause:** the bar is a copy of the system's pixmap, refreshed only while `MWindowState::active()` is
  true, which the Qt 5 port never sets (`platformWindow.active` does not change either).
- **Fix:** from C++, invoke the bar's `queryPixmap` slot when active, after each minute and when the bar
  reappears: `n9-build` → `references/status-bar-clock.md`. QML alone cannot call a private slot
  reliably; do not draw your own status bar instead.
- **Evidence:** symptom and workaround seen on a real N9; cause inferred from the source. A runtime
  update may fix it.
