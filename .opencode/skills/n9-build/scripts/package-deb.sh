#!/usr/bin/env bash
# package-deb.sh — build an armel .deb for Nokia N9/N950 (MeeGo Harmattan PR1.3)
# following the official Qt 5 Harmattan recipe (qt5-harmattan docs/developing.md, step 7).
#
# Usage:
#   package-deb.sh --app NAME --version VER --binary PATH --icon PNG --desktop FILE
#                  [--aegis FILE] [--out DIR] [--maintainer "Name <mail>"]
#                  [--depends "qt5-harmattan (>= 5.15.19-6), ..."]
#                  [--extra-file SRC:DEST]...
#
# --extra-file: an executable SRC is installed 0755 (helper binaries), any other file 0644.
#
# Requires: dpkg-deb >= 1.19, ar (GNU binutils), perl, and Nokia's MADDE tool
# gendigsigsums at $QT_SDK_PATH/Madde/madbin/gendigsigsums (default ~/QtSDK).
# Set ALLOW_MISSING_DIGSIGSUMS=1 only for local open-mode testing.
set -euo pipefail

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }

APP="" VERSION="" BINARY="" ICON="" DESKTOP="" AEGIS="" OUT="."
MAINTAINER="${MAINTAINER:-Developer <developer@example.com>}"
SECTION="${SECTION:-user/other}"
DEPENDS="${DEPENDS:-qt5-harmattan (>= 5.15.19-6), qt5-meego-components (>= 5.15.19-6), qt5-meego-inputcontext (>= 5.15.19-6)}"
DESC="${DESC:-}"
EXTRA_FILES=()

while [ $# -gt 0 ]; do
  case "$1" in
    --app) APP="$2"; shift 2 ;;
    --version) VERSION="$2"; shift 2 ;;
    --binary) BINARY="$2"; shift 2 ;;
    --icon) ICON="$2"; shift 2 ;;
    --desktop) DESKTOP="$2"; shift 2 ;;
    --aegis) AEGIS="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --maintainer) MAINTAINER="$2"; shift 2 ;;
    --depends) DEPENDS="$2"; shift 2 ;;
    --description) DESC="$2"; shift 2 ;;
    --extra-file) EXTRA_FILES+=("$2"); shift 2 ;;
    -h|--help) sed -n '2,/open-mode testing/p' "$0"; exit 0 ;;
    *) die "unknown argument: $1 (try --help)" ;;
  esac
done

[ -n "$APP" ] && [ -n "$VERSION" ] && [ -n "$BINARY" ] && [ -n "$ICON" ] && [ -n "$DESKTOP" ] \
  || die "--app, --version, --binary, --icon and --desktop are required (try --help)"
case "$APP" in *[!a-z0-9.+-]*) die "package name must be lowercase letters/digits/.-+ (got '$APP')" ;; esac

need dpkg-deb; need ar; need perl
[ -x "$BINARY" ] || die "binary not found or not executable: $BINARY"
[ -f "$ICON" ] || die "icon not found: $ICON"
[ -f "$DESKTOP" ] || die "desktop file not found: $DESKTOP"
[ -z "$AEGIS" ] || [ -f "$AEGIS" ] || die "aegis file not found: $AEGIS"

QT_SDK_PATH="${QT_SDK_PATH:-$HOME/QtSDK}"
GEN="$QT_SDK_PATH/Madde/madbin/gendigsigsums"
[ -f "$GEN" ] || [ -x "$GEN" ] || {
  if [ "${ALLOW_MISSING_DIGSIGSUMS:-0}" = "1" ]; then
    printf 'warning: gendigsigsums not found at %s — building WITHOUT digsigsums (open-mode only)\n' "$GEN" >&2
    GEN=""
  else
    die "gendigsigsums not found at $GEN — install Nokia Qt SDK 1.2.1 (Harmattan target) and set QT_SDK_PATH, or ALLOW_MISSING_DIGSIGSUMS=1 for local testing"
  fi
}

[ -n "$DESC" ] || DESC="$APP for Nokia N9"

mkdir -p "$OUT"
OUT_ABS="$(cd "$OUT" && pwd)"
DEB="$OUT_ABS/${APP}_${VERSION}_armel.deb"
S="$(mktemp -d)"
trap 'rm -rf "$S"' EXIT
ROOT="$S/root"

install -D -m755 "$BINARY" "$ROOT/opt/$APP/bin/$APP"
install -D -m644 "$DESKTOP" "$ROOT/usr/share/applications/$APP.desktop"
install -D -m644 "$ICON" "$ROOT/usr/share/icons/hicolor/80x80/apps/${APP}80.png"

for spec in "${EXTRA_FILES[@]:-}"; do
  [ -n "$spec" ] || continue
  src="${spec%%:*}"; dest="${spec#*:}"
  [ -e "$src" ] || die "--extra-file source not found: $src"
  if [ -d "$src" ]; then
    mkdir -p "$ROOT$dest"; cp -a "$src/." "$ROOT$dest/"
  else
    # keep the executable bit: a helper binary installed 0644 cannot be started on the phone
    if [ -x "$src" ]; then mode=755; else mode=644; fi
    install -D -m"$mode" "$src" "$ROOT$dest"
  fi
done

mkdir -p "$ROOT/DEBIAN"
SIZE="$(du -sk --exclude=DEBIAN "$ROOT" 2>/dev/null | cut -f1 || true)"
[ -n "$SIZE" ] || SIZE="$(du -sk "$ROOT" | cut -f1)"
cat > "$ROOT/DEBIAN/control" <<EOF
Package: $APP
Version: $VERSION
Architecture: armel
Maintainer: $MAINTAINER
Installed-Size: $SIZE
Section: $SECTION
Priority: optional
Depends: $DEPENDS
Description: $DESC
 A Qt 5 / MeeGo Harmattan application for the Nokia N9 / N950 (PR1.3).
EOF
chmod 644 "$ROOT/DEBIAN/control"

if [ -n "$GEN" ]; then
  perl "$GEN" -o com.nokia.maemo "$S/digsigsums" "$ROOT"
  mv "$S/digsigsums" "$ROOT/DEBIAN/digsigsums"
  chmod 644 "$ROOT/DEBIAN/digsigsums"
fi

rm -f "$DEB"
dpkg-deb --root-owner-group -Zgzip --build "$ROOT" "$DEB" >/dev/null

if [ -n "$AEGIS" ]; then
  cp "$AEGIS" "$S/_aegis"
  ( cd "$S" && ar q "$DEB" _aegis >/dev/null )
  rm -f "$S/_aegis"
fi

echo "built: $DEB"
dpkg-deb -f "$DEB" Package Version Architecture Depends
if [ -n "$AEGIS" ]; then
  ar t "$DEB" | grep -qx '_aegis' && echo "aegis: _aegis appended"
fi
