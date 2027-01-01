# Long lists, text input and other screens that go wrong with real data

For any app with a long or live list, a text field or a viewer: feed, log, inbox, search results,
a conversation. Lessons from building a real app. Checked 1 Jan 2027. Evidence levels are defined in
`qml-pitfalls.md`; component traps (popups, `PageStack`, `Label`) are there too.

## 1. Keep the reading position: never reset a live model

- **Symptom:** the list jumps to the top, or moves under the reader when older items arrive or a row
  changes place.
- **Cause:** a model reset rebuilds the view; rows inserted or resized above shift the content.
- **Fix:** update rows in place and use insert, move and remove. Remember a visible row's key and
  offset before an update and restore from it afterwards. Stay at the top if at the top, and leave a
  moving list alone. Keep a fallback: if every row on screen moved, stay at the same row number
  instead of following one of them.

```qml
ListView {
    property string anchorKey; property int anchorIndex; property real anchorGap
    function keepPlace() {                      // before the update
        var x = width / 2, y = contentY + 1, it = itemAt(x, y)
        if (it) { anchorKey = it.rowKey; anchorIndex = indexAt(x, y); anchorGap = it.y - contentY }
    }
    function restorePlace(shift) {              // shift = rows added above (negative: removed)
        forceLayout()
        positionViewAtIndex(anchorIndex + shift, ListView.Beginning)
        contentY -= anchorGap
    }
}
```

- **Catch it:** scroll into the middle, deliver updates, compare the remembered row's offset; count
  `modelReset`.
- **Evidence:** jumps measured on a host; the snippet (5 rows inserted above) run under qemu with
  plain `ListView`. Not tried with a finger on a phone.

## 2. A stick-to-end list lets go as soon as a finger drags

- **Symptom:** the view jumps back to the newest entry while the user drags up.
- **Cause:** delegates built during the drag change `contentHeight`, and the handler positions at the
  end while the stick flag, cleared only when movement ends, is still set.
- **Fix:**

```qml
property bool stick: true
onDraggingChanged: if (dragging) stick = false
onMovementEnded: stick = atYEnd
onContentHeightChanged: if (stick) positionViewAtEnd()
onCountChanged: if (stick) Qt.callLater(positionViewAtEnd)
```

  Load older items from the drag, once per drag, near the top; a move towards newer items loads
  nothing.
- **Catch it:** synthetic press and move, append while pressed, check `atYEnd` is false.
- **Evidence:** the jump was found by an intermittent host test; the snippet run under qemu with a
  synthetic drag. Not tried on a phone.

## 3. A `ListView` can stay blank after several ranges change at once

- **Symptom:** rows missing or doubled after a batch update, although `count` is right.
- **Cause (likely):** forcing a layout between several range changes of one update.
- **Fix:** lay out at most once per model update. As a safety net, if nothing is drawn in the middle
  of the content, reassign the model.

```qml
function repair() {      // call after an update
    var y = contentY + Math.min(height, contentHeight) / 2
    if (count > 0 && indexAt(width / 2, y) < 0) { var m = model; model = null; model = m }
}
```

  With row spacing, probe a second point so that a gap is not read as a blank view.
- **Evidence:** host only (stress test on desktop Qt 5.15.13: a few failures in thousands of random
  rounds). Not seen on a phone. The snippet was checked only for not firing on a healthy list.

## 4. Size headers and rows from their text; test with hostile strings

- **Symptom:** long titles overlap the status bar; settings rows overlap when a description wraps.
- **Cause:** fixed heights around text that can wrap (`Label` wraps by default).
- **Fix:** header titles are one elided line. Rows compute their height from their labels, with a
  64 or 80 px minimum. Put the important words first in a subtitle so that elision does not cut a
  warning.

```qml
Item {
    width: parent.width
    height: Math.max(80, title.height + sub.height + 24)
    Label { id: title; width: parent.width }
    Label { id: sub; anchors.top: title.bottom; width: parent.width }
}
```

- **Catch it:** test data with a 200-character word, emoji, right-to-left text, markup, and strings
  about 35 % longer (translations). Use the checker in section 11.
- **Evidence:** overlaps seen on a real N9; the fix was checked on a host only.

## 5. Variable-height items: detail on the last line, 64 px touch, stable heights

- **Symptom:** items (for example message bubbles) waste a line on a small detail such as the time;
  short items are hard to long-press; the list shifts just after layout.
- **Cause:** the detail on its own row; hit area equal to the drawn size; heights taken from a wrapper
  `Column`, which updates a frame late.
- **Fix:** learn the last line's width with `onLineLaidOut` and put the detail beside it when it fits
  (check right-to-left text); grow the `MouseArea` with negative margins; compute delegate heights
  from the labels themselves.

```qml
Label { id: body; property real lastWidth: 0; textFormat: Text.PlainText; wrapMode: Text.Wrap
        onLineLaidOut: lastWidth = line.implicitWidth }
readonly property bool metaFits: body.lastWidth + meta.width + 8 <= maxWidth
MouseArea { anchors.fill: parent
            anchors.margins: -Math.max(0, Math.ceil((64 - Math.min(parent.width, parent.height)) / 2)) }
```

- **Evidence:** host only (`onLineLaidOut` on the real `Label` reproduced under qemu; the whole
  layout not checked on a phone).

## 6. One path for in-app pop-ups

- **Symptom:** pop-ups show placeholder text before the content is ready, stack up, or cover a viewer
  or a sign-in screen.
- **Cause:** each page showed its own banner the moment data arrived.
- **Fix:** one banner component that follows the current page, placed under the header. Wait a short
  bounded time (3 s) for readable text; merge several items from one source; drop the pop-up if the
  source was opened or read meanwhile; suppress it over full-screen and sign-in pages. When items are
  loaded off screen, say so ("Loaded N more").

```qml
property var pending: ({})
Timer { id: hold; interval: 3000; onTriggered: showPending() }
function queue(key)   { pending[key] = (pending[key] || 0) + 1; if (!hold.running) hold.start() }
function dropFor(key) { delete pending[key] }
```

- **Evidence:** host only. Snippet not run.

## 7. Honest states and consequential confirmations

- Name the consequence in a confirmation ("Delete for everyone?"), and confirm before sending
  something again that may already have arrived.
- A determinate bar only with real numbers; "Up to date" only after visible progress.
- No "start here" empty state while history has not been fetched yet.
- Show a security indicator only when something is **not** normal.

```qml
ProgressBar   { visible: total > 0; value: total > 0 ? done / total : 0 }
BusyIndicator { running: busy && total <= 0; visible: running }
Label         { visible: !loading && historyComplete && list.count === 0; text: qsTr("Nothing here yet") }
```

- **Evidence:** host only.

## 8. Text input

- A screen that needs its own bottom input row (for example a message field) may replace the platform
  toolbar; then Back goes into that row and the menu into the header. That was a choice for one app,
  not a platform rule.
- Multi-line `TextArea` inside a `Flickable`: `qml-pitfalls.md` §15.
- Close the keyboard before opening a menu: `qml-pitfalls.md` §16.

## 9. Full-screen picture viewer

- **Symptom:** a tap does not bring hidden controls back (no way out); pinch never starts; large
  photos cost much memory.
- **Cause:** a tap area placed *under* the `Flickable` got no events; a `MouseArea` over a
  `PinchArea` takes the first finger; the full-size decode was kept.
- **Fix:** bind the status bar and toolbar to a property of the current page; use **one**
  `MultiPointTouchArea` on top for tap, double tap, drag and pinch; keep a close control that can
  always be recalled; decode at screen size, load full detail only when zoomed, `cache: false`,
  release on close.

```qml
PageStackWindow {
    readonly property bool full: !!(pageStack.currentPage && pageStack.currentPage.fullScreen)
    showStatusBar: !full
    showToolBar: !full
}
// on the viewer page (property bool fullScreen: true)
Image { sourceSize.width: 854; sourceSize.height: 854; cache: false; fillMode: Image.PreserveAspectFit }
MultiPointTouchArea { anchors.fill: parent; maximumTouchPoints: 2 }
```

- **Evidence:** host only, with synthetic touch (the window bindings also run under qemu). **Two-finger
  input on a real N9 is unverified.**

## 10. Limit pictures by decode size, not by the original's megapixels

- **Symptom:** an ordinary photo of a few hundred KB was refused as "too big".
- **Cause (likely, from the code):** a 1.5 MP limit applied to the source picture, so a normal
  1600 × 1200 photo failed.
- **Fix:** read the header first; cap source dimensions only to bound decode memory (16 MP for JPEG,
  5 MP for other formats was used); decode straight to screen size. Byte size and pixel count are two
  limits with two messages. Release the bitmap when the viewer closes.

```cpp
QImageReader r(path);
const QSize s = r.size();                                   // header only
if (qint64(s.width()) * s.height() > limitFor(r.format())) return tooManyPixels();
if (s.width() > 854 || s.height() > 854) r.setScaledSize(s.scaled(854, 854, Qt::KeepAspectRatio));
const QImage img = r.read();
```

- **Evidence:** refusal seen on a real N9; the fix checked on a host only. Memory use on the phone
  was not measured.

## 11. An automated layout checker on the host

- **Symptom:** overlaps, clipping and small touch targets are found only from phone photos.
- **Cause:** screenshots reviewed by eye with short, friendly strings.
- **Fix:** walk the item tree of every page and state, portrait and landscape, and report: text wider
  than its item, wrapped-but-elided text, items outside their parent or the screen, overlapping
  siblings, missing margins, rich text, touch areas under 64 px, content under a banner. Run it with
  normal data, hostile data and padded strings; fail the build on a finding.

```qml
function check(item, out) {
    if (item.textFormat !== undefined && item.paintedWidth !== undefined) {   // text items only
        if (item.paintedWidth > item.width + 1) out.push("OVERFLOWS " + item)
        if (item.textFormat !== Text.PlainText) out.push("RICHTEXT " + item)
    }
    for (var i = 0; i < item.children.length; ++i) check(item.children[i], out)
}
```

- **Limit:** it is only as good as the stand-ins are faithful (`n9-build` →
  `references/testing-without-a-phone.md`). A passing run does not prove the phone's layout: fonts,
  theme sizes and component internals differ.
- **Evidence:** host only.

## 12. Pictures inside a live list

- **Symptom:** rows jump while someone reads; memory grows with every picture scrolled past.
- **Cause:** the row takes its height from the loaded image; every delegate loads its picture.
- **Fix:**
  - **Reserve the picture's box before loading**, from the width and height in the metadata, clamped to
    a maximum.
  - **Never change the height of a row that is on screen.** A failed load shows its placeholder in the
    same box; if a picture is to be given up, do it after the row has left the screen.
  - Load inline media **only for rows on or very near the screen**, while the app is active, a few (or
    one) at a time.
  - Cap decoded bytes in memory (3 MiB was used), decode to the drawn size off the UI thread, and
    release everything when the page closes. Make automatic loading a setting if it costs mobile data.

```qml
Item {
    width: Math.min(320, meta.width)
    height: Math.round(width * meta.height / Math.max(1, meta.width))   // known before any download
    Image { anchors.fill: parent; source: model.thumb; asynchronous: true
            sourceSize.width: parent.width; fillMode: Image.PreserveAspectFit }
}
```

  Bound the ratio too (a very tall picture), and have a fixed box for missing or zero sizes.
- **Evidence:** host and qemu only; scrolling and memory on a phone were not measured.
