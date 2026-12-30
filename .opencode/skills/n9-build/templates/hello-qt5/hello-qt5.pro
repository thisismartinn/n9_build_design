# Minimal Qt 5.15 Harmattan app (zsavajji/qt5-harmattan). Build:
#   . <sdk>/scripts/env.sh && $WORK/host/bin/qmake hello-qt5.pro && make -j$(nproc)
TEMPLATE = app
TARGET = hello-qt5
QT += quick
CONFIG += qtquickcompiler c++17
SOURCES += main.cpp
RESOURCES += qml.qrc
target.path = /opt/hello-qt5/bin
INSTALLS += target
