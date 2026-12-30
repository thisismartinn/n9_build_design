# Core UI Framework — the platform behaviours your app plugs into

Sources: Nokia N9 UX Guidelines → **Core UI Framework** section (`Overall_UI_Model`, `Lock_Screen`,
`Home`, `The_Swipe`, `Gestures`, `Quick_Launcher`, `Status_Bar`, `App_Linking`, `Installations`,
`Accounts`, `Application_Settings`, `Sharing`, `Transfer_Manager`) and the Getting Started **Demos**
(`PB_Unlocking_the_Device`, `PB_Navigating_the_Home_Screens`,
`PB_Opening_and_Closing_Applications`, `PB_Backstack_and_Multitaksing`, `PB_Sheets_and_Menus`),
mirrored at <https://n9.mpw.sh/developers/ux/pages/>.

> Mirror gaps: `Service_Integration.html` returns 404; the "App examples" sub-pages
> (`Communication`, `Productivity`, `Media`, `Ovi_Apps`) are empty placeholders in the archive;
> the Demos pages are Flash-app descriptions (their behaviour is summarised here, videos missing).

## Overall UI model

Two planes: **home area** (Events / Applications / Open Applications) and the **application
view** above it; the **lock screen** appears first on wake.

- **Lock Screen** — wallpaper, date & time, **unread notifications**. A swipe from any edge
  unlocks to the last viewed state; swiping on a specific notification unlocks and launches the
  associated app directly. Demos: swipe edge to unlock to last state; swipe up on an incoming call
  to answer; swipe an SMS notification to open it.
- **Home** — three vertically scrolling views on a horizontal carousel: **Events**, **Applications**,
  **Open Applications**. Horizontal dragging moves between them.
- **Application** — launches above Home. Swiping from any edge of the app returns to the Home view
  it came from (Events, Applications or Open Applications). There is no app-level Home screen.
- **Quick Launcher** (system, not app UI) — on the lock screen or inside any app, **swipe up from
  the bottom and hold briefly** to reveal shortcuts to **Phone, Messaging, Web, Camera**; tap
  outside or tap an icon to close. Apps don't implement this, but must not block it with
  bottom-edge gestures.
- **Status Bar** — system-owned; tap opens the Settings Shortcuts overlay (dims the screen behind,
  tap outside closes).
- **Demos summary** (PB_*): unlocking actions; home views carousel; opening apps from a
  notification / icon / Open Applications pinch; backstack & multitasking; sheets & object menus.

## App linking & deep links

- Apps can open other apps (links, notifications, phone numbers, URLs), but **Backstack belongs
  to one app**: when app B opens from app A, A moves to Open Applications; **Back in B never
  returns to A**. Users switch via Open Applications, where both appear.
- **Deep links** (opened from another app or a notification) usually land several levels down.
  With no history to go Back through, **replace the Back button with an Up button** that takes
  the user to the app's top-level view. (Examples: opening a mail/chat thread from a
  notification; opening a map from a calendar event.)
- **Single application instance**: if the app is already in Open Applications, a deep link
  **overwrites the existing state/snapshot** — do not spawn multiple instances. Exceptions:
  Messaging and the Email composer may open multiple instances via deep links.
- Design for both entry points: cold launch and deep link into a sub-view (the deep link must
  still be exit-able → Up).

## Installations (downloads, updates, uninstall)

- Install progress is surfaced **in the Applications grid** (icon/progress state); the app
  lifecycle is shared between store/package manager and the on-device **Installations** view in
  Settings.
- Uninstall entry points: the store; **Settings → Installations** (manage, monitor, resolve
  installation issues, check updates, uninstall); or **long-press an icon in the Applications
  grid** to enter uninstall mode and pick apps.
- Updates: urgent system updates alert via the **status bar**; normal app updates are messaged in
  Settings; app updates show the same download/progress in the Applications grid; Installations
  handles conflicts.
- For Qt 5/N9 community distribution: package installs come via OpenRepos / `.deb` (`dpkg -i`,
  `aegis-dpkg -i`) — the UI should still handle the empty/loading/error states gracefully and not
  depend on Ovi Store.

## Accounts

- The **Accounts** app is the single place to **add, edit and delete online accounts** (email,
  IM, VoIP, calendar, social/sharing) and choose which services each account enables.
- **Single sign-on** lets native and third-party apps reuse enabled services without prompting
  for credentials each time.
- On Qt 5 Harmattan: `Accounts-Qt`/`SignOn` exist in the Qt 4 ecosystem; the Qt 5 runtime does
  **not** promise an Accounts module — don't assume it; use app-private settings/sign-in unless
  verified.

## Application settings

- An app's settings view can be **centralised in the system Settings app** so users reach it from
  Settings as well as inside the app.
- Group related settings with **visual dividers**; a group may contain text, images, buttons.
- **Don't duplicate** a setting in the settings view if the user can change it directly in the
  main UI (e.g. alarm time set on the clock's main view).
- **Changes apply in real time — no Save/Confirm button** in settings.

## Sharing

- The platform provides a **common sharing framework** (online services + email, Bluetooth, …).
- A service/app becomes a sharing target by **registering with the sharing component** — it
  then appears in the list of available sharing channels (Qt 4: `MeeGo Sharing`; on Qt 5 treat as
  unavailable unless verified and fall back to in-app sharing/open-with).
- **Consistent share flow:** user selects file(s) → picks destination channel → chooses
  service/method options → **transfer UI shows progress**.
- Sharing **multiple files** is a view-level action → put **Share in the Action Menu**
  (multiple-object rule), not in the toolbar or item menu.

## Transfer manager

- For ongoing file transfers the **Status Bar shows activity**; a **Transfer plug-in** item in
  the **Events view** summarises ongoing/failed transfers and opens the **Transfer Manager**.
- Transfer Manager lists **ongoing, pending, failed and completed** transfers; tapping one opens
  a detail dialogue where the user can **cancel** it.
- Nokia recommends apps route file transfers through the Transfer Manager (Qt 4: `Transfer UI`
  API) so progress/cancel are consistent; on Qt 5 (API not provided) reproduce that pattern
  **in-app**: progress visible, cancellable, failures listed with retry, summary where the user
  expects it.

## What this means for a Qt 5 app (quick rules)

1. **Deep links** → push to the target page, **swap Back for Up**, handle cold start and
   already-running single-instance overwrite.
2. **Never** rely on Back crossing apps; never offer "quit and return to app X".
3. Settings: real-time apply, grouped with dividers, no Save; keep in-main-UI controls out of
   settings.
4. Multi-file operations: put the entry in the **Action Menu**; use multi-selection mode.
5. File transfers: visible progress, cancel, and failure states with retry — consistent with
   the system Transfer Manager idea even if the API isn't available.
6. Accounts/sharing/Events Feed/Transfer UI APIs are Qt 4/platform APIs — on the Qt 5 runtime
   assume only what `qt5-harmattan` documents (see `n9-build` references) and design fallbacks.
