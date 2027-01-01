# The status bar clock stands still (`com.nokia.meego` on the Qt 5 runtime)

**Affects every app that shows the status bar** (`PageStackWindow` does by default). Checked 1 Jan 2027
against `qt5-harmattan` commit `cbeeec9`. Evidence levels are in `testing-without-a-phone.md`.

- **Symptom (seen on a real N9):** the clock in the app's status bar keeps the time it had when the app
  started.
- **Cause (inferred, read from source):** the bar inside the app is a **copy** of a pixmap drawn by the
  system. `src/meego/mdeclarativestatusbar.cpp` copies it once and listens for XDamage only while
  `MWindowState::instance()->active()` is true. In `src/meego/mwindowstate.cpp` the code that ever sets
  `active` is inside `#ifdef Q_WS_X11`, a Qt 4 macro that Qt 5 never defines. So `active()` stays false,
  the subscription is never made and the first copy stays on screen. By the same reading the other
  indicators in the bar (signal, battery) are just as old.
- **Check the source first.** A runtime update may fix this; then drop the workaround. Look for
  `Q_WS_X11` around `doActiveChanged` in `mwindowstate.cpp` of the version you ship against.
- **Do not rely on anything else fed by `MWindowState`.** In QML it is `platformWindow`: from the same
  source, `platformWindow.active` never changes (so `StatusBar.qml`'s `onActiveChanged` never runs), and
  the other state there that X11 events would set should not be trusted without a test. Use
  `Qt.application.active` / `QGuiApplication::applicationState()`.

## Workaround (confirmed working on a real N9)

Ask the item to copy the pixmap again: invoke its private slot `queryPixmap` through the meta-object
system.

- Find the item by class name, **walking the superclasses**: the item in the scene is `StatusBar.qml`,
  which subclasses `MDeclarativeStatusBar`, so its own class name differs.
- Do it when the app becomes active, just after each minute while active (the system has to draw the
  new minute first; 2 s was used), and when the bar reappears after a full-screen view.
- **No timer** while the app is inactive, the window is hidden or the bar is hidden.
- This depends on a private name. `invokeMethod` returns false if it goes away, so nothing breaks.

The class below is a short example written for this skill. It uses the same method as the workaround
that was confirmed, but this exact listing has not run on a phone.

```cpp
// statusbarrefresh.h — list it in HEADERS so that moc runs; create one after view.setSource():
//     new StatusBarRefresh(&view);
#pragma once
#include <QDateTime>
#include <QGuiApplication>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTimer>

class StatusBarRefresh : public QObject {
    Q_OBJECT
public:
    explicit StatusBarRefresh(QQuickWindow *window) : QObject(window), m_window(window) {
        m_timer.setSingleShot(true);
        m_timer.setTimerType(Qt::PreciseTimer);      // a coarse timer may fire before the minute changes
        connect(&m_timer, &QTimer::timeout, this, &StatusBarRefresh::update);
        connect(qGuiApp, &QGuiApplication::applicationStateChanged, this, &StatusBarRefresh::update);
        connect(window, &QWindow::visibleChanged, this, &StatusBarRefresh::update);
        update();
    }

private slots:
    void update() {
        m_timer.stop();
        if (qGuiApp->applicationState() != Qt::ApplicationActive || !m_window->isVisible()) return;
        if (copyBars(m_window->contentItem()))       // false: no bar on screen, so no timer
            m_timer.start(60000 - int((QDateTime::currentMSecsSinceEpoch() - 2000) % 60000));
    }

private:
    static bool isStatusBar(const QObject *o) {
        for (const QMetaObject *m = o->metaObject(); m; m = m->superClass())
            if (qstrcmp(m->className(), "MDeclarativeStatusBar") == 0) return true;
        return false;
    }
    bool copyBars(QQuickItem *item) {
        bool shown = false;
        if (isStatusBar(item)) {
            connect(item, &QQuickItem::visibleChanged, this, &StatusBarRefresh::update, Qt::UniqueConnection);
            if (item->isVisible()) {
                QMetaObject::invokeMethod(item, "queryPixmap");
                shown = true;
            }
        }
        const auto children = item->childItems();
        for (QQuickItem *child : children) shown = copyBars(child) || shown;
        return shown;
    }

    QQuickWindow *m_window;
    QTimer m_timer;
};
```

- **Test on a host:** register a stub `QQuickItem` subclass named `MDeclarativeStatusBar` with a
  `queryPixmap` slot that counts, subclass it in QML, and check the count when active and that no timer
  runs when inactive. That proves your logic only.
- **Test on the phone:** watch a minute roll over; leave the app for a few minutes and return; leave a
  full-screen view.
