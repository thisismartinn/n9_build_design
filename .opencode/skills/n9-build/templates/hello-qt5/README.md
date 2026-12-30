# hello-qt5 — minimal Qt 5.15 Harmattan app template

Copy this directory to your project and rename `hello-qt5` → your lowercase app id.

```sh
. <sdk>/scripts/env.sh                    # Qt 5 Harmattan SDK env (sets WORK)
$WORK/host/bin/qmake hello-qt5.pro && make -j$(nproc)

# Package (from the n9-build skill directory):
../scripts/package-deb.sh \
  --app hello-qt5 --version 1.0.0 --binary ./hello-qt5 \
  --icon hello-qt580.png --desktop hello-qt5.desktop --out build
# optional: --aegis your.aegis  (see hello-qt5.aegis.example)

# Run on the phone:
scp hello-qt5 user@<phone>:/home/user/
ssh user@<phone> '. /tmp/session_bus_address.user; DISPLAY=:0 /home/user/hello-qt5'
```

Files: `hello-qt5.pro`, `main.cpp`, `main.qml`, `qml.qrc`, `hello-qt5.desktop`,
`hello-qt580.png` (placeholder 80×80 icon — replace with your own), `hello-qt5.aegis.example`.

Requires the phone runtime packages `qt5-harmattan`, `qt5-meego-components`,
`qt5-meego-inputcontext` (5.15.19-9+ recommended) installed on the N9. QML is compiled in
(`qtquickcompiler`), so first start is not compiling QML on the phone.
