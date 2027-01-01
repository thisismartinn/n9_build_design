# Toolchain and packaging traps

Lessons from building an N9 app on an Ubuntu 24.04 x86-64 host. Checked 1 Jan 2027. Evidence
levels are defined in `testing-without-a-phone.md`.

## 1. Building the Qt 5 SDK on Ubuntu 24.04

- The prebuilt SDK needs glibc 2.43; 24.04 has 2.39, so build from source.
- **Install `cpio` first.** `scripts/package.sh` uses it and fails late with `cpio: command not found`.
- **meson 1.4 or newer** is needed for libxkbcommon 1.13; 24.04 ships 1.3.2.

```sh
sudo apt-get install -y cpio xvfb
pip install --user 'meson>=1.4'        # add --break-system-packages if pip refuses
```

**Evidence:** host only.

## 2. Installing Nokia Qt SDK 1.2.1 without a screen

The offline installer is a GUI program. It runs under `xvfb-run` with a controller script that selects
only the MADDE and Harmattan components:

```sh
sha256sum QtSdk-offline-linux-x86_64-v1.2.1.zip     # 788370426 bytes, about 788 MB
# 7025d1d6e7d83b5ded610290519b0fae2fc825dcb1fb86790266bd4a2313a99b
unzip QtSdk-offline-linux-x86_64-v1.2.1.zip
xvfb-run -a ./QtSdk-offline-linux-x86_64-v1.2.1.run --script install.qs --verbose || true
test -f ~/QtSDK/Madde/madbin/gendigsigsums         # judge by the files, not the exit code
```

The controller script is ordinary Qt Installer Framework scripting: one `…PageCallback` per wizard
page, each ending in `gui.clickButton(buttons.NextButton)` (set the target directory on its page,
accept the licence on its page, `FinishButton` on the last). Answer the message boxes
`OverwriteTargetDirectory` and `installationErrorWithRetry` in the constructor. On the component page:

```js
var w = gui.currentPageWidget();
w.deselectAll();
["madde.application", "madde.toolchains.2009q367", "madde.qttools.474",
 "harmattan.sysroot", "harmattan.qtcomponents"].forEach(function (n) {
    w.selectComponent("com.nokia.ndk.tools." + n);
});
```

The installer commonly exits non-zero although it installed. Accept its licence only if you may.
**Evidence:** host only.

## 3. `clock_gettime` needs `-lrt`

The phone's glibc 2.10 keeps `clock_gettime` in librt. Code that links on a desktop fails with
`undefined reference to 'clock_gettime'`.

```qmake
unix:LIBS += -lrt
```

**Evidence:** reproduced with the SDK's cross compiler and sysroot.

## 4. Check the package from an x86 host with `readelf` and `file`, not `ldd`

`ldd` on an ARM binary on x86 prints `not a dynamic executable` and checks nothing. Make the packaging
script fail on the wrong thing:

```sh
set -euo pipefail
file app    | grep -q 'ELF 32-bit LSB.*ARM' || exit 1
file helper | grep -q 'statically linked'   || exit 1
readelf -d app | grep -E 'NEEDED|RPATH|RUNPATH'       # printed only: inspect by eye (/opt/qt5)
if readelf -d app | grep NEEDED | grep -E 'libQt[A-Za-z]*\.so\.4|lib(ssl|crypto)\.so\.1'; then
    exit 1                                            # Qt 4 or an old OpenSSL got linked in
fi
ar p app.deb data.tar.gz | gzip -t || exit 1
list=$(dpkg-deb -c app.deb)
for f in ./opt/app/bin/app ./opt/app/bin/helper; do   # every program the package must run
    grep -q "^-rwxr-xr-x .* $f\$" <<<"$list" || { echo "missing or not 0755: $f"; exit 1; }
done
```

- Do not write a "must not match" check as `! a | b`: `set -e` ignores a pipeline negated with `!`,
  so the script carries on and exits 0 when the bad library is there. Use `if …; then exit 1; fi`.
- Under `pipefail`, avoid `… | grep -q` behind a large stream: `grep -q` (or `file -`) stops reading
  early, the writer dies of `SIGPIPE` and a good package fails. `ar p … | file - | grep -q gzip` did
  so once `data.tar.gz` reached 8 MiB (not at 7 MiB; `file` 5.45). `gzip -t` reads all of it, and the
  file list is kept in a variable.

- A helper added with `package-deb.sh --extra-file` keeps its executable bit only since skill version
  1.6.0; before, it was installed `0644` and could not be started.
- Bump the version before handing out a `.deb` (the same version is not an upgrade on the phone), and
  compile the commit hash into the app so a report names the build.
- The recipe in `SKILL.md` §6 (gzip members, `digsigsums`, no `_aegis` when no credential is needed,
  direct `Exec=`) has produced a package that runs on a real N9.

**Evidence:** the checks are host only (both traps above reproduced with bash, 1 Jan 2027); the
recipe's package has run on a real N9.

## 5. Strip the binary in the package

An unstripped Qt 5 app carries symbols the phone does not need. On one app with compiled QML, stripping
took about 580 KB off (3.04 MB to 2.45 MB). Strip the **copy that goes into the package**, so the build
tree keeps symbols for debugging:

```sh
install -D -m755 build/app "$S/opt/app/bin/app"
"$WORK/cross/bin/arm-none-linux-gnueabi-strip" "$S/opt/app/bin/app"   # before gendigsigsums
```

**Evidence:** host measurement.

## 6. Test builds with `~`

dpkg sorts `~` before anything, even the end of the string: `1.2.0~test1` is **lower** than `1.2.0`. So
a test build handed out as `x.y.z~test1` is upgraded by the final `x.y.z`, and `~test2` upgrades
`~test1`.

```sh
dpkg --compare-versions 1.2.0~test1 lt 1.2.0 && echo ok
```

**Evidence:** host only.
