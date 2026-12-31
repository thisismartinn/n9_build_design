#!/usr/bin/env bash
# check-qml-qemu.sh — compile QML files against the REAL com.nokia.meego of a Qt 5 Harmattan SDK sysroot,
# under qemu-arm (no phone needed), and reject file names that collide with that module's type names.
#
# Usage:
#   check-qml-qemu.sh <qt5-harmattan-sdk-dir> <file.qml>...
#
# Catches "Cannot assign to non-existent property", "X is not a type" and similar, which desktop stand-in
# components hide. It compiles only: popups are not opened, nothing is drawn and no behaviour is checked.
# Requires qemu-arm-static. QML_CHECK_TIMEOUT (seconds, default 600) bounds the run.
set -euo pipefail

die() { printf 'error: %s\n' "$*" >&2; exit 2; }
case "${1:-}" in -h|--help) sed -n '2,11p' "$0"; exit 0 ;; esac
[ $# -ge 2 ] || die "usage: check-qml-qemu.sh <sdk-dir> <file.qml>... (see --help)"
S="$1/sysroot"; shift
[ -f "$S/opt/qt5/qml/com/nokia/meego/qmldir" ] || die "no com.nokia.meego under $S (run the SDK's scripts/setup-sysroot.sh)"
command -v qemu-arm-static >/dev/null || die "qemu-arm-static not installed"

T="$(mktemp -d)"; PID=""
cleanup() { [ -z "$PID" ] || kill "$PID" 2>/dev/null || true; rm -rf "$T"; }
trap cleanup EXIT

# Type names of the real module: its qmldir, plus what the C++ plugin registers (qt-components
# src/meego/plugin.cpp, read 1 Jan 2027). An app type with one of these names can be shadowed by it.
{
  awk '$2 ~ /^[0-9]/ { print $1 }' "$S/opt/qt5/qml/com/nokia/meego/qmldir"
  printf '%s\n' DateTime DialogStatus ImplicitSizeItem InputContext InputMethodObserver InverseMouseArea \
    Locale MMouseEvent MouseFilter PageOrientation PageStatus Screen ScrollDecoratorSizerCPP \
    SipAttributes StatusBarInternal TextTranslator Theme ToolBarVisibility WindowState
} | sort -u > "$T/real"

bad=0; list=""
for f in "$@"; do
  [ -f "$f" ] || die "no such file: $f"
  p="$(realpath "$f")"; n="$(basename "$p" .qml)"
  if grep -qx -- "$n" "$T/real"; then
    printf 'NAME CLASH %s: com.nokia.meego already has a type "%s"\n' "$f" "$n"; bad=1
  fi
  list="$list\"file://$p\","
done

cat > "$T/check.qml" <<QML
import QtQuick 2.0
import com.nokia.meego 2.0
Item {
    Component.onCompleted: {
        var files = [${list%,}]
        for (var i = 0; i < files.length; ++i) {
            var c = Qt.createComponent(files[i])
            console.log("QMLCHECK " + (c.status === Component.Ready ? "ok   " + files[i] : "FAIL " + c.errorString().replace(/\n/g, " | ")))
        }
        console.log("QMLCHECK-END")
        Qt.quit()
    }
}
QML

env QT_QPA_PLATFORM=offscreen QT_PLUGIN_PATH="$S/opt/qt5/plugins" QML2_IMPORT_PATH="$S/opt/qt5/qml" \
  LD_LIBRARY_PATH="$S/opt/qt5/lib:$S/lib:$S/usr/lib" timeout -k 10 "${QML_CHECK_TIMEOUT:-600}" \
  qemu-arm-static -cpu cortex-a8 -L "$S" "$S/opt/qt5/bin/qmlscene" "$T/check.qml" > "$T/log" 2>&1 &
PID=$!
# qmlscene does not always exit after Qt.quit() under qemu: stop it once the end marker is out.
while kill -0 "$PID" 2>/dev/null; do
  if grep -q QMLCHECK-END "$T/log"; then sleep 2; kill "$PID" 2>/dev/null || true; break; fi
  sleep 1
done
wait "$PID" 2>/dev/null || true   # the exit status says nothing here: the marker does
PID=""

grep -o 'QMLCHECK .*' "$T/log" || true
grep -q QMLCHECK-END "$T/log" || { tail -20 "$T/log" >&2; printf 'error: the run ended before the last file\n' >&2; exit 1; }
if grep -q 'QMLCHECK FAIL' "$T/log"; then bad=1; fi
[ "$bad" = 0 ] && echo "all $# files compile against the real com.nokia.meego"
exit "$bad"
