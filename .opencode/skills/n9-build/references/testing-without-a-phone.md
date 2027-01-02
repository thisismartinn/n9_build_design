# Testing a Qt 5 Harmattan app without a phone

For any N9 app. Lessons from building a real one. Checked 1 Jan 2027 (Qt 5.15.19 sysroot of `qt5-harmattan`,
`qemu-arm-static` with `-cpu cortex-a8`). QML component traps themselves are in the `n9-design`
skill, `references/qml-pitfalls.md`.

## 1. Say what was verified, and how

"Tests pass" gets read as "works on the phone". Use four levels and name the level for every claim:

| Level | Means |
|---|---|
| seen on a real N9 | reported from a phone, with date and app version |
| reproduced under qemu | real ARM binaries and real `com.nokia.meego`, emulated CPU, offscreen |
| host only | desktop Qt, stand-in components, fake servers |
| inferred | read from source or documents, not run |

Keep a record per change, with an explicit **not verified** list and what to check on the phone:

```
## <change> (<date>), host and qemu only
- Checked: <command> -> <result>
- Failed before the fix: <test>
- NOT verified: <anything on a phone ...>
- To check on the phone: <steps>
```

- Each fix has a test that failed before it. For a guard, switch the mechanism off once and see a
  test fail.
- Say when testing was cut short, and on which commit the last full run was.
- When a phone report arrives, update the summary at the top of the record too. A header that still
  says "nothing ran on a device" above later device results, or a second document that still calls a
  binary unverified after it has run, misleads the next reader.

## 2. Layers, cheapest first

1. **Host tests** with stand-ins for `com.nokia.meego` — fast, and wrong wherever the stand-ins are.
2. **Name-clash gate** and **compile every page** against the real module under qemu — seconds.
3. **Drive popups, pages and taps** under qemu — tens of seconds to minutes.
4. **The phone** — the only proof of the kernel, GPU, fonts, theme, keyboard, speed, memory, codecs.

Run 2 and 3 before every install: a missing property then costs seconds, not a phone round trip.

## 3. Stand-ins: copy the real component sources

- **Symptom:** a page works in every host test, then fails to load or overlaps on the phone.
- **Cause:** hand-written stand-ins drift. Ones seen: `InfoBanner.clicked` and `Switch.clicked`
  (neither exists), a different `PageStack.push` argument list, a `Label` that did not wrap, popups
  with no size, a `BusyIndicator` that hid itself.
- **Fix:** write each stand-in from the SDK's `.qml` file (signals, default sizes, wrapping,
  visibility, `z`, reparenting). Never add a member the real file does not have. Treat results as
  host only.

```qml
Text { wrapMode: Text.Wrap }                                   // stand-in Label
Item { width: parent ? parent.width : 0; height: 64; opacity: 0 }  // stand-in popup: visible, sized
```

- **Evidence:** failures seen on a real N9 after green host runs.

## 4. Compile every page against the real module

A page is compiled only when first opened, and desktop Qt has no `com.nokia.meego`, so
`Cannot assign to non-existent property` or `X is not a type` shows up only in the device log, on a
blank page.

```sh
scripts/check-qml-qemu.sh <sdk> app/qml/pages/*.qml app/qml/components/*.qml
```

It runs `Qt.createComponent` on each file under qemu and also rejects file names that clash with the
module's type names. Check `qmldir` entry names too if they differ from file names. Context
properties are only looked up at run time, so pages that use them still compile.

It does **not** run the pages: popups are not opened, nothing is drawn, behaviour is not checked.
**Evidence:** reproduced under qemu.

## 5. Run Qt 5 Harmattan under qemu: invocation and traps

```sh
S=<sdk>/sysroot
env QT_QPA_PLATFORM=offscreen QT_PLUGIN_PATH=$S/opt/qt5/plugins \
  QML2_IMPORT_PATH=$S/opt/qt5/qml LD_LIBRARY_PATH=$S/opt/qt5/lib:$S/lib:$S/usr/lib \
  qemu-arm-static -cpu cortex-a8 -L $S $S/opt/qt5/bin/qmlscene check.qml >log 2>&1 &
pid=$!
until grep -q CHECK-END log || ! kill -0 $pid 2>/dev/null; do sleep 1; done; kill $pid 2>/dev/null
# check.qml prints CHECK-END as its last act
```

| Trap | What to do |
|---|---|
| `qmlscene` does not always exit after `Qt.quit()` | print an end marker, wait for it, kill that process; require the marker, ignore the exit status |
| `QtFeedback` effect crashes (no vibrator) | set haptic effects to `null` in the test |
| no sound device | playback stops at the audio sink; only decoding errors mean something |
| `grabWindow` is null offscreen; Xvfb + software rendering gave blank images | do not use qemu as a screenshot tool |
| destroyed pages log anchor `TypeError`s | scan the log for `TypeError` / `ReferenceError` only up to the destruction |
| a C++ test binary of one app segfaulted once it showed a window | drive QML with `qmltestrunner` instead |

Nothing about kernel, GPU, speed or memory is proven by this. **Evidence:** reproduced under qemu.

## 6. Taps and popups in a turned window

Hit-testing bugs depend on the real component internals **and** on portrait content being rotated
inside a landscape window, where window and page coordinates differ. Use `qmltestrunner` with a
landscape root (the offscreen screen is 800 × 600): `PageStackWindow` then turns a
`LockPortrait` page by 270 degrees, as on the N9.

```qml
import QtQuick 2.0
import QtTest 1.0
import com.nokia.meego 2.0
Item {
    width: 800; height: 600
    PageStackWindow {
        initialPage: Page {
            orientationLock: PageOrientation.LockPortrait
            MouseArea { id: under; anchors.fill: parent; property int hits: 0; onClicked: ++hits }
        }
    }
    TestCase {
        when: windowShown
        function test_taps() {
            wait(800)
            under.hits = 0; mouseClick(under, 100, 100); compare(under.hits, 1)
        }
    }
}
```

```sh
# same environment as above
qemu-arm-static -cpu cortex-a8 -L $S $S/opt/qt5/bin/qmltestrunner -input check.qml
```

- To find swallowed areas, tap a grid over the whole page with each popup declared but idle, compare
  with the same grid without it.
- A synthetic `mouseClick` on a `Sheet` header button did not register in this setup; calling
  `sheet.acceptButton.clicked()` did.

**Evidence:** reproduced under qemu (found an idle banner and closed dialogs that took taps).

## 7. Native and Go code under qemu

Code that passes on x86-64 can hide 32-bit problems (Go's `int` is 32 bits on `GOARCH=arm`). Also
run unit tests cross-compiled, and a smoke test that starts the real ARM helper, does its handshake
and reads `VmHWM` from `/proc` (the figure includes qemu).

```sh
CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 go test -c -o /tmp/pkg.test ./internal/pkg
(cd internal/pkg && qemu-arm-static -cpu cortex-a8 /tmp/pkg.test)
```

**Evidence:** reproduced under qemu (this caught an int32 overflow, in test code).

## 8. An "old kernel" check, and its limit

`qemu-user` passes system calls to the host kernel, so it cannot tell whether a binary runs on
Linux 2.6.32. A partial substitute: build `qemu-arm` from source and make `linux-user/syscall.c`
answer `ENOSYS` for ARM syscall numbers added after 2.6.32 (number 365, `recvmmsg`, and above):

```c
/* at the start of do_syscall1() */
if (getenv("QEMU_OLD_KERNEL") && num >= 365 && num < 0xf0000) return -TARGET_ENOSYS;
```

It shows whether a runtime falls back when a newer call is missing. It does **not** model new flags
or behaviour of old calls, so only the phone decides. **Evidence:** run with qemu 8.2.2; the Rust
programs that passed it also ran on a real N9 (`rust-on-harmattan.md` §6).

## 9. Parallel Qt tests without hiding crashes

One `main()` running every `QtTest` class is slow, and naive parallel runs lie: a class picked by
substring also runs every class whose name contains the argument, and a crashed process reports no
totals, so the sum just gets smaller. Register classes, select by exact `argv[1]`, one log per class,
and fail on a log without `Totals:`.

```sh
printf '%s\n' $CLASSES | xargs -P "$(nproc)" -I{} sh -c './tst_all "$1" >"parts/$1.log" 2>&1' run {}
for c in $CLASSES; do grep -q '^Totals:' parts/$c.log || echo "FAIL!  : $c ran no tests or died"; done
```

Expect races that only show under load; reproduce them by looping one test several at a time.
**Evidence:** host only.

## 10. Flood test with a stand-in server and helper

- **Symptom:** fine with a handful of test items; with a large account the list jumps to the top on
  every update (for example each new message), the cache is rewritten constantly and rows drop out
  under the reader.
- **Cause:** small fixtures never exercise reorder rates, trimming limits or bursts.
- **Fix:** a synthetic-data server (hundreds of records; realistic, peak, slow-helper and
  catch-up scenarios) and a fake helper, **as separate processes** so their CPU and memory are not
  counted. Assert invariants only (nothing lost or doubled, nothing grows without bound) and print
  main-thread CPU per block, model resets, bytes written and RSS. Also load the real pages and compare
  drawn rows with the model. Keep it off by default, keep one run with the real helper, label results
  as host figures, and measure the probe's own cost (a 2 ms timer was about half of one reading).
- **Evidence:** host only.

## 11. A log a phone user can send

An app started from its icon has no console; "black screen" is all you get.

- Install a `qInstallMessageHandler` that writes to a rotating file in the app's data directory (two
  files of 128 KiB), redacting tokens, keys and user content.
- Log counts and milliseconds for start-up, sync, uploads and saves, not data.
- For a slow action, log one line per step with its duration, and hand the user one `grep` line that
  picks them out. A few such lines said more than "it takes a long time" and did not match the guesses.

```cpp
if (f.size() > kMax) { QFile::remove(old); QFile::rename(cur, old); }
if (f.open(QIODevice::Append)) f.write(redact(line).toUtf8());
```

**Evidence:** seen on a real N9 (a missing banner signal and a server listing too few items were both
diagnosed from such a log).

## 12. A self-contained test bundle for the phone

For a question only hardware can answer (does it start, how fast is it), hand over one archive with
static binaries or SDK-linked ones and a `run.sh` that: needs no network or root, installs nothing,
uses made-up data, records `uname -r`, the CPU governor and memory, reports a program that cannot
start with the reason instead of stopping, and writes one result file to send back. Unpack it in
`/home/user`, not `MyDocs` (inferred: programs there may not be executable). Test the failure
reporting by forcing a failure.

- **Time things on the phone.** Instruction counts under qemu misjudged the speed gains in both
  directions (`helper-process.md` §6).
- **Try a phone service from SSH before writing app code.** A `dbus-send` line showed a system
  notification with no app at all (`notifications.md`).
- **Evidence:** such a bundle ran on a real N9 on 1 Jan 2027 and all its programs started. Its
  failure reporting was only exercised under qemu.

## 13. A test that stops linking after a raw string was added

- **Symptom:** `undefined reference to 'vtable for TstSomething'` after editing only test code.
- **Cause:** `moc` wrote an **empty** `.moc` file for the source, without an error. It happened here
  after adding C++ raw strings (`R"(...)"`) with JSON in them, in the file that declares the class.
- **Check:** `wc -c` on the generated `.moc`.
- **Fix:** build that JSON with `QJsonObject` instead, or move the data to another file.
- **Evidence:** host only (Qt 5.15.13). Which raw strings trip it was not narrowed down.
