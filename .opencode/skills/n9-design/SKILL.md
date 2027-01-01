---
name: N9 Harmattan Design (UX & UI)
description: Use when designing, reviewing, wireframing, or implementing UI/UX for the Nokia N9 / N950 (MeeGo 1.2 Harmattan) — Harmattan swipe model, PageStackWindow/com.nokia.meego 2.0 components, Meltemi (mt-components) widgets, 480×854 layouts, icons, typography, motion, haptics, performance budgets (SGX530 / 1 GB), and design reviews of QML screens.
metadata:
  version: "1.10.0"
---

# Designing great apps for the Nokia N9 (MeeGo Harmattan)

The N9 is a **gesture-driven, one-hand, 3.9″ 480×854 AMOLED** phone (1 GHz single-core Cortex-A8,
1 GB RAM, PowerVR SGX530, OpenGL ES 2.0 only). Its character comes from the **Swipe**, the three
Home views, and Nokia's calm, content-first "blanco" look. Good N9 apps feel like they shipped
with the phone: **no chrome wars, no edge-swipe conflicts, no fake iOS/Android patterns**.

Default implementation stack: Qt 5.15 Harmattan (`import QtQuick 2.0`,
`import com.nokia.meego 2.0`), optional Meltemi widgets from `mt-components`
(`import QtQuickComponents.Mt 1.0`). Build/package/deploy: load the **`n9-build`** skill.

## Every screen with a status bar: the clock stands still

**Seen on a real N9:** on the Qt 5 runtime the status bar keeps the time from app start, so an app that
follows the "leave the status bar to the system" rule shows a wrong clock. Plan the workaround
(confirmed working on a phone) for every app: `references/qml-pitfalls.md` §22, code in `n9-build` →
`references/status-bar-clock.md`. A runtime update may fix it; check first.

Label every claim: **seen on a real N9**, **reproduced under qemu**, **host only** or **inferred**
(read from source). Levels: `n9-build` → `references/testing-without-a-phone.md` §1.

## Read these first

| File | Content |
|---|---|
| `references/ux-guidelines.md` | Nokia N9 UX Guidelines distilled: guiding principles, the Swipe, Home views (Events / Applications / Open Applications), screen anatomy, colour-coding, motion + source links. |
| `references/typography-and-visual.md` | **Nokia Pure Text type system**: complete size ladder (`FONT_XLARGE 32 … FONT_XXSMALL 16`), role matrix (header 32L, list title 26 Bold, subtitle/field label 22 Light, button 22 Bold, tab 24 N→Bold, body 24 Light), line heights (24→32, 32→42, ×1.3), elision/casing/RTL/l10n rules, **colour tokens** (`#191919` / `#a6a8ab` / `#e0e1e2` / `#4591ff` / `#b2b2b4`; inverted `#fff` / `#8c8c8c` / `#000`), accent/highlight system, typography Do/Don't. |
| `references/layout.md` | **Full layout & geometry spec**: canvas 480×854 / 854×480, system layers, vertical structure (header 72/46, input header 80, toolbar & tab bar 72/56, overlay 56, ToolIcon 80×76/64), spacing scale 2/4/6/8/12/16/24, buttons 322×51, field 52, rows 64/80, avatars 64/80, icons 32/48, sheet header 72/64, screen templates (list, detail, settings, sheet, grid), landscape rules, keyboard/overlay/banner layout, QML anchors. |
| `references/iconography.md` | **Icon system**: launcher 80×80 / 78×78 squircle / 54×54 focal zone; in-app 64×64 / 40×40 container / 32×32 inner box / 30° / 3 px strokes; toolbar 40×40 glyph in an 80×76 P / 80×64 L ToolIcon; **sizes & slots table**; how `ToolIcon` resolves `iconId` (`icon-m-…` + `-white/-selected/-dimmed`); **full 75 built-in `toolbar-*` iconId inventory**; instance rules; AI/PSD template workflow; icon Do/Don't. |
| `references/patterns-and-copy.md` | Navigation structures, backstack, dialogues & menus rules (option order, Query/Generic/Action Menu), sheets, saving/confirmation, empty states, error handling, launch image timings, spinners, search, text input, **deleting, multiple selection, full screen**, **tone & language with do/don't examples**. |
| `references/core-ui-framework.md` | Platform behaviours: overall UI model, lock screen, Quick Launcher, deep links (Back→**Up**), single-instance overwrite, Installations, Accounts/SSO, Application settings (real-time, no Save), Sharing, Transfer Manager + what a Qt 5 app must do instead. |
| `references/visual-aesthetic.md` | **What the N9 actually looks like** — distilled after viewing 117 guideline images: light "blanco" vs inverted/black moods, squircle+capsule shape language, gradients/gloss/light source, palette & accent system, component looks (buttons, switches, checkboxes, fields, spinner, progress bar, tabs, toolbar, dialogs, sheets, keyboard, picker, launch image, empty state), plus a quick "does it look Harmattan?" test. |
| `references/coreui-toolkit.md` | **CoreUI Toolkit 1.6.0 unpacked and viewed** — Nokia Pure Text v1.12 (3 TTFs), 8 AI spec boards (A tools/tabs 72/56 px, B list items, C buttons/controls, D headers 72/64 px, E sheet 72/64 px, F text input/editor, G dialogs/menus, H colour story & templates), exact measurements, states, accent-colour map, Adobe template layer names, preview/export tips. |
| `references/components-and-patterns.md` | Supported QML components (`com.nokia.meego 2.0` + `QtQuickComponents.Mt`), verified imports/snippets, page/list/settings/dialog patterns, theme/typography, orientation, haptics. |
| `references/do-dont.md` + `assets/do-dont/` | **Concrete Do / Don't visual examples**: two well-made screens, a list and a detail view from a messaging app (`do-chat-list.png`, `do-chat-view.png`) broken down element-by-element, plus six real "don't" screens (crowded input bar & gradient "Offline · Retry" pill photo, giant ALL-CAPS titles, tinted background + header Refresh pill, clipped Verify buttons + white textarea slab, cramped settings + giant slider knob, colliding settings rows) with the exact QML fixes. |
| `references/qml-pitfalls.md` | **What the real `com.nokia.meego 2.0` does that you would not guess** (blank page, black screen, swallowed taps, overlapping rows, dead page stack), each with symptom, cause, fix, check and evidence level. Read before writing QML. |
| `references/long-lists-and-text-input.md` | Long live lists, text input and viewers: keeping the reading position, stick-to-end, row and item sizing, pop-ups, honest states, full-screen viewer, picture decode limits, an automated layout checker. |
| [Reader and account flows](references/reader-and-account-flows.md) | Guidance on wrapping tags, source selection, sign-in feedback, optional usernames and resume tests. |
| `references/checklists.md` | Screen-spec template (ASCII wireframe), 31-point design-review checklist, anti-patterns, sign-off rubric. |

## Component traps that break real screens

Seen on a real N9 or reproduced under qemu; fixes and snippets in `references/qml-pitfalls.md`.

- `Page` has **no `title`**: draw a `PageHeader { text: … }` and anchor content below it.
- App types must not be named `Theme` or `PageHeader` (black screen).
- Every `QueryDialog` / `SelectionDialog`: `visible: status !== DialogStatus.Closed`; every
  `InfoBanner`: `visible: scale > 0`. Otherwise invisible items take taps.
- No dialog or banner inside a `Column` / `Row`.
- `InfoBanner` carries no action; `Label` wraps and renders markup by default; `Button` is 322 px wide.
- Received text (names, messages) in a dialog or banner can render as rich text, and an image tag can
  fetch over the network (inferred from component source): sanitise it; in your own labels force
  `Text.PlainText`.
- The status bar clock does not update by itself (§22).
- Lock orientation per page with `Page.orientationLock`.

## 1. The five principles (Nokia's own)

1. **Big experience, small screen** — maximise content; no hardware buttons → gestures; fit the pocket.
2. **One hand, one finger** — primary actions reachable with the thumb; bottom toolbar, big targets.
3. **Effortless journeys with simple interactions** — the **Swipe** works from *any* screen edge and
   always means "back to my Home view"; shallow hierarchy.
4. **Meaningful messaging** — notifications, an Events feed, colour-coordinated apps (app icon → event
   → open-app thumbnail → full app share one accent colour).
5. **A better home** — Events, Applications, Open Applications views on one horizontal row.

## 2. Interaction model (hard rules)

- **Swipe from any screen edge = leave the app and return to the previous Home view** (Events,
  Applications or Open Applications). Never bind edge-drag/edge-swipe gestures in an app — use
  **flick** inside content. A game that needs the swipe disabled must show an **on-screen
  close/minimise control**.
- **No close buttons.** Apps are "closed" by swiping down (when the user enabled swipe-to-close)
  or from the Open Applications view (long-press).
- **Back** lives **bottom-left** in the toolbar; **Menu** lives **bottom-right** when present.
  Prefer back navigation via toolbar + hardware/gesture back; `Menu` holds secondary actions
  (Settings, About, Quit).
- **Status bar is system-owned** — never draw your own; `PageStackWindow` draws it (hide it only for
  a full-screen view, with `showStatusBar`). Tapping the status bar opens the system status menu
  (connectivity, notifications).
- **Home is not a screen in your app.** Don't add a "Home" button; the Swipe is Home.
- **Multitouch can be two-handed** (pinch), but every core task must be possible one-handed.
- **Backstack never crosses apps.** Opening another app sends yours to Open Applications; Back
  in the other app never returns to yours. **Deep links** (from a notification or another app)
  land inside your app with no history → **replace Back with an Up button** to your top-level
  view, and support cold launch + already-running **single-instance overwrite** (`core-ui-framework.md`).
- **Quick Launcher** (swipe up + hold from the bottom: Phone, Messaging, Web, Camera) and the
  **Lock Screen** are system UI — never implement or block them with bottom-edge gestures.
- **Full screen** (video/camera/games) is allowed: fade all controls; tap shows overlay; overlay
  times out after **5 s**; swipe-to-exit stays available, or games disable swipe only with a
  persistent pause/re-enable control plus a clear visual cue (`patterns-and-copy.md` §13).

## 3. Screen anatomy (portrait 480×854; landscape also works)

```
┌─────────────────────────────┐
│ STATUS BAR (system-owned)   │  ← PageStackWindow draws it; never touch
├─────────────────────────────┤
│ HEADER (optional title)     │  ← PageHeader { text }, one line
├─────────────────────────────┤
│                             │
│      CONTENT AREA           │  ← 16 px side margins typical; scrollable
│      (primary job)          │     content uses Flickable/ListView +
│                             │     ScrollDecorator; no nested scrolling
│                             │
├─────────────────────────────┤
│ BACK  [ tabs / actions ] MENU│  ← ToolBarLayout: Back left, Menu right
└─────────────────────────────┘
```

- **Layout constants at a glance** (portrait; landscape in brackets; full spec in `layout.md`):
  margin **16 px**; padding scale **2 / 4 / 6 / 8 / 12 / 16 / 24**; **header 72 (46) px**,
  text-input header 80 px; **toolbar 72 (56) px** (icons; compact/text & content overlay 56 px);
  **ToolIcon 80×76 (80×64) px**, glyph 40×40; **tab bar 72 (56) px**; **buttons 322×51 px**,
  column gap 6 px; **text field 52 px**; **list rows 80 / 64 px**; avatars 64/80 px; icons 32 px
  default / 48 px large; launcher 80×80; status bar system-drawn.
- **Navigation hierarchy ≤ 2–3 levels** (list → detail → action dialog). Deep trees belong in
  a Menu or a flat list.
- **Toolbars:** `ToolBarLayout` + `ToolIcon` with `iconId` (e.g. `"toolbar-back"`,
  `"toolbar-view-menu"`, plus standard platform icons). Keep 1–4 items; icons are monochrome,
  drawn from the theme.
- **Dialogs are typed — use the right one** (`patterns-and-copy.md` §2): **Query Dialogue**
  (always a title, ≤3 actions; ≥2 actions stacked vertically, primary first; must tap a button);
  **Generic Dialogue** (title row + X, simple taps only — no sliders/switches/progress);
  **Action Menu** (right-most toolbar item, 2–5 one-click verb+object items such as "Delete
  items", never navigation/hide); **Object Menu** on long-press; **Sheet** = full-screen slide-up
  with a top text-button bar (Cancel + verb; never Back; no bottom toolbar; at most one extra
  sheet). **Option order everywhere: positive top/right → secondary → Share → negative
  bottom/left.**
- **Landscape:** allowed by default for Qt Quick Components; lock only if the layout demands it,
  on every such page (`orientationLock: PageOrientation.LockPortrait`). Keep the Back button
  bottom-left in both orientations; rotating must not change the task.

## 4. Visual system (concrete specs — details in `typography-and-visual.md` + `iconography.md`)

**Typography — Nokia Pure Text (Light / Regular / Bold), the system font; don't bundle another.**
Default sizes 24 px (body) and 32 px (header). Official scale:

| Role | Weight | px |
|---|---|---|
| Header / page title | Light | 32 |
| Default body | Light | 24 |
| Small title | Bold | 24 |
| List-item title | Bold | 26 |
| Subtitle / field label | Light | 22 |
| Group header | Bold | 18 |

Wrapped text in PR 1.2+: 24 px → 32 px line height, 32 px → 42 px; use
`lineHeightMode: Text.FixedHeight` + `lineHeight: font.pixelSize * 1.3` for multi-line `Label`s.
Reserve **30–50 % extra width for translations**; truncation shows `…`; never put `…` in
active-process labels ("Loading", not "Loading..."). Avoid 1-px lines — on a 3.9″ 854×480 AMOLED
they vanish; use bigger elements than desktop. Don't hard-code sizes when the component/theme
already sets them.

**Spacing (official Qt Components UI Guidelines)**
- **Default margin 16 px** (pages have 16 px left/right; nested content another 16 px inside
  bordered containers). Content margins 16 px unless full-bleed media.
- **Header height:** 72 px portrait / 46 px landscape (text-input header 80 px, 14 px vertical).
  Header vertical spacing 20/20 px portrait, 16/14 px landscape.
- **List items:** **80 px default**, **64 px small**, >80 px for rich rows; picture top margin
  8 px; 16 px padding between items, 8 px between small items, 12 px bottom margin.
- **Buttons stacked in a column:** 6 px spacing. Touch targets: never below ~64 px; rows 64/80 px
  are the platform norm. Toolbar ≤5 actions (Back left, Action Menu right); tab bar ≤5 nav
  options only (4 tabs if a persistent Back is present).
- One primary job per screen; generous spacing; no dense desktop toolbars.

**Colour & theme**
- **One highlight colour per app**, aligned to the brand; apply consistently for activity,
  progress and key positive actions — never mix accent colours. It identifies the app in the
  launcher, Events feed and Open Applications card.
- Light **"blanco"** theme is default; **inverted** saves power on AMOLED — offer it where useful
  (media/reader/night) via `Binding { target: theme; property: "inverted"; value: … }`. Check
  contrast and legibility in both.
- Use theme/component colours, not hard-coded hex. Custom styling is allowed but must cover the
  whole app. Community `UIConstants.js` reference values and the full palette notes are in
  `typography-and-visual.md`.

**Iconography (NokiaN9_Icon_Guidelines.pdf + Launcher Icon Creation Kit)**
- **Launcher icon:** 80×80 px PNG-24 with transparency; **squircle shape 78×78 px**; layers
  canvas → highlight → glyph; **one light source, one focal zone 54×54 px** (glyph centred
  inside it). White glyph, optional kit gradient + drop shadow; precast kit background or own
  background clipped by the squircle mask (art >78×78 px); use the AI/PSD templates in the
  2011 kit. Echo the app highlight colour; no iOS/Android rounded-rect look; no text-heavy glyph.
- **In-app icons:** 64×64 px bounding box, 62×62 squircle, **pictogram container 40×40 px**
  (never exceed), **inner box 32×32 px**; 3 px strokes with round caps; 2 px negative space;
  primary objects rotated 30° (±); rounded corners 2/1/4 px; strike-throughs 3 px at 30°.
- **Toolbar icons:** monochrome platform `iconId`s (`"toolbar-back"`, `"toolbar-view-menu"`) or
  custom icons matching their weight; no colour/photographic toolbar icons.
- **Toolkit downloads** (`getting_started.html` → Downloads): CoreUI Toolkit 1.6 = **Nokia Pure
  Text v1.12 Light/Regular/Bold TTFs** (manually hinted) + 8 AI spec boards — A tools/tabs
  (toolbar **72 px**, compact/text **56 px**), B list items, C buttons/controls, D headers/dividers
  (**72/64 px**), E sheet headers (**72/64 px**), F text input/editor, G dialogs/menus, H colour
  story + 480×854 templates; Icon Guidelines PDF (Launcher 1.1, In-App Icons, Toolbar 1.1);
  Icon Templates zip (AI/PSD creation kit: `PLACE YOUR GLYPH HERE`, squircle clipping mask,
  glyph gradient, focal-zone guides). Keep Nokia copyright notices. Full notes:
  `coreui-toolkit.md`, `visual-aesthetic.md`, `iconography.md`.

**Imagery & assets:** design at 1× for 480×854; SVG/9-slice for chrome, WebP/JPEG for photos;
no @2x, no 1080p art. `InfoBanner` for transient confirmations; system banners are reserved for
device announcements. Full-bleed media when the content is the hero; otherwise 16 px margins.

## 5. States, content and messaging

- **Information must not look like a setting:** dim wrapped description text, not a list row.
- **Settings copy** says what it does for the person, without internal words; subtitles fit two lines
  at 480 px, and that is tested (`patterns-and-copy.md` §14).
- **Pictures in lists:** reserve the height before loading, never resize a row on screen, load only
  near the screen with a memory cap (`long-lists-and-text-input.md` §12).

For [readers and accounts](references/reader-and-account-flows.md), sketch the
longest metadata row with a thumbnail. Show controls for the selected source
and current session only. Distinguish a valid pasted link from a verified
sign-in. Test launcher resume and live status indicators on the phone.

- **States** (`patterns-and-copy.md` §4–6):
  - **Empty:** first-run → educational content + start action; user-cleared → centred simple
    message ("No notes yet"), controls stay visible (may be inactive).
  - **Loading:** `BusyIndicator` — view-header pane spinner, in-content inline spinner, centred
    modal spinner, or sheet spinner; `ProgressBar` whenever duration is known.
  - **Error:** inline message directly below the field, shown as soon as the user leaves it;
    primary action disabled until validation passes; `InfoBanner` for non-actionable info;
    `QueryDialog` only for critical errors. Say what happened + what to do ("Memory full.
    Please delete some documents and try again.").
  - **Saving:** simple reversible changes (settings, toggles, pickers) save **automatically** on
    Back — no Save button; complex/irreversible flows use explicit **verb + Cancel**, confirm
    button disabled until something changes; prompt "Save as draft?" when losing work.
  - **Launch image:** a content-free **skeleton of the landing page**, not a logo splash —
    appears within 300 ms, landing page crossfades in ≤250 ms at ≤400 ms, no strings/CTAs, tabs
    not highlighted, disabled toolbar buttons.
- **Deleting & multiple selection** (`patterns-and-copy.md` §11–12): prompt only for major loss
  (not for harmless/recoverable deletes); always show follow-up feedback (item gone from list /
  back to previous list / next gallery image). Delete goes far right of the toolbar or
  immediately left of Action Menu (via Action Menu, long-press Object Menu, or multi-select).
  Multi-select: enter via Action Menu ("Delete multiple items"), View Header shows the action
  name + Select all/Deselect all, action + Cancel in Toolbar, tap to select, heavy work gets a
  modal spinner, then return to the original view.
- **Notifications:** the Qt 4 Events Feed API is not part of the Qt 5 runtime — do **not** design
  around it unless verified. A system notification with banner, sound and action has been sent on a
  real N9 over D-Bus, from an SSH shell, not yet from an app (`n9-build` →
  `references/notifications.md`); the user reports a swipe runs its action, so do not write "tap"
  in its text. Keep in-app banners/inbox and the launcher icon as the fallback; avoid modal
  notifications that interrupt. Accounts/SSO, Sharing, Transfer UI and system-settings
  centralisation are Qt 4/platform APIs — design fallbacks (in-app settings, in-app share,
  in-app transfer progress/cancel) per `core-ui-framework.md`.
- **Search:** **Quick filter** (`TextField` scrolling with the list, or revealed by pull-down,
  filters as you type; echo query in "no results") or a **Search tab** for multi-source/online
  search. Never hide search behind a hamburger.
- **Forms & text input:** labels above fields, one column, platform keyboard (Qt 5 runtime brings
  Maliit); focus first field only for new content; numeric fields get auto numpad; validate on
  blur; primary button enabled only when valid; use `Switch` for immediate toggles, `Slider` only
  where a range is natural.
- **Tone of voice ("speaks human")** (`patterns-and-copy.md` §8): straightforward and
  conversational, never engineering-speak; short and to the point but not curt; polite
  ("please/sorry", ask questions rather than give orders); friendly but not overfamiliar
  ("Add an address", "No notes yet"; no "oops/eek"); everyday tech words are fine, esoteric
  jargon is not. Examples: "The Gallery won't open" (not "Unable to open Gallery"); "Now check
  your settings" (not "Verify settings"). Action-menu items: "Add name", "Show email", "Delete
  contact". Localise everything with `qsTr()`.

## 6. Motion, sound, haptics

- Use the components' built-in page transitions (push/pop); add motion only to explain change
  (150–250 ms, ease-out). No decorative perpetual animation.
- **Haptics** via Qt Feedback `ThemeEffect` (`Press`, `Release`, drag, `Appear`, `Disappear`)
  on selection/key actions; keep it subtle (create it so that a failure does not take the page down,
  `references/qml-pitfalls.md` §21). Sounds are optional and respect the silent profile.
- **SGX530 budget:** avoid large `QtGraphicalEffects` blurs over moving content; set
  `cached: true` for static effects. Prefer opacity/translation over shaders. Keep animations at
  screen refresh without dropped frames; test on the phone, not the host.
- **Startup:** no splash-screen dependence — first page should be the useful screen, built with
  compiled QML and lazy-loaded secondary pages (`Loader`, `PageStack.push`).

## 7. Performance & resource-conscious design (1 GHz, 1 GB, GLES2)

- Lists: lightweight delegates (no nested loaders, no per-row shadows/blurs), paginate or
  load incrementally, recycle with `ListView` defaults.
- Images: decode to display size; avoid multi-megapixel bitmaps in lists; cache covers in memory
  with a cap. No 3D; no video backgrounds. Video/camera: plan for `GRP::video` Aegis credential;
  video playback without it copies frames and is slow.
- Network: assume slow 2G/3G or flaky Wi-Fi — show progress, allow cancel, cache responses,
  design offline-first. TLS 1.3 is built into the Qt 5 runtime.
- Memory: a single Qt 5 app has a heavier baseline than Qt 4 — keep second-level pages in
  separate QML files pushed on demand; unload heavy data on `Page.status === PageStatus.Inactive`.
- No maps module, no WebView, and no BLE in the Qt 5 runtime — design QML-native views or hand
  off URLs to the browser instead of promising embedded web/maps.

## 8. Design workflow (do this before writing QML)

1. **Jobs & flow:** list the user's top 3 jobs, then the navigation map — at most 3 levels;
   mark where Back/Swipe/Menu go on each screen.
2. **Screen specs:** one ASCII wireframe per screen with the zones in §3, component names from
   `references/components-and-patterns.md`, and all five states. Put this in `DESIGN.md`.
3. **Component check:** for every element, confirm the exact supported component/property
   (com.nokia.meego 2.0 first, Mt/Meltemi only when a widget is missing). Never invent types.
4. **Theme pass:** light + inverted, portrait + landscape, long text/localisation, 320 px-ish
   narrow? (N9 is 480 wide; check long strings at 480 px).
5. **Review:** run `references/checklists.md`, the Do/Don't pass in `references/do-dont.md` and,
   for QML, `references/qml-pitfalls.md`; fix red flags before implementing.
6. **Implement & verify on device** per `n9-build` (screenshots at 480×854, one-hand reach,
   swipe from each edge returns home, keyboard opens, rotation).

## 9. Design review in one line each (red flags)

Edge-drag gestures · custom status bar · close button · Back on the right · >3 navigation levels ·
hard-coded colours/fonts · iOS/Android look · QWidget-style dense forms · decorative animation ·
blur-heavy lists · huge bitmaps · missing empty/error/offline states · no `qsTr()` · unreadable
contrast in inverted theme · unlabeled icon-only toolbar with no tooltip/accessibility text ·
designing around Events Feed API/Qt Location/WebView on Qt 5 without verifying.

## 10. Do / Don't — learn from concrete screens (`references/do-dont.md`, `assets/do-dont/`)

**DO — what the good examples do** (`assets/do-dont/do-chat-list.png`,
`assets/do-dont/do-chat-view.png`):
- **List screen** (a chat list in the example): accent-colour header with a Light-32 title, small filter chips and a compact sort
  glyph; sections with right-aligned small grey headings and hairlines; squircle letter avatars in
  one restrained palette with presence-dot overlays; **Bold 26** title + **Light 22** grey preview
  (one line, `…`); time + capsule unread badge in a fixed right column; quiet accent left bars for
  pinned/unread; read ticks, muted icon, typing dots in accent; 4-tab bottom bar with labels and a
  clear selected state; light neutral canvas + **one** accent colour.
- **Detail view** (a conversation in the example): white incoming / accent outgoing bubbles with tails; reply block with accent
  bar; timestamps + tick states inside bubbles; photo message with time pill; reaction pill;
  waveform voice bubble; composer = one white capsule field with paperclip inside + mic icon
  outside; same accent and neutral background as the list.

**DON'T — what the bad examples do** (details and QML fixes in `references/do-dont.md` §3–10;
photo: `assets/do-dont/dont-crowded-compose-bar.png`):
- Giant **ALL-CAPS bold titles** in list rows, 32 px+ row text, tiny low-contrast previews.
- Ad-hoc control rows mixing unrelated shapes (tiny square glyph button + huge white pill +
  cramped Send), a floating back square, and a full-width **gradient "Offline · Retry" banner
  button** — use the standard toolbar/sheet header, a `TextField` with 16 px margins, and
  `InfoBanner`/inline error for offline.
- Tinted pastel background instead of theme neutrals; off-brand accent (purple pill in a blue
  app); huge white textarea slab with tiny placeholder; two button styles for one action.
- **Clipped/overflowing controls or text** ("Verify" button off-screen, subtitles cut at bottom,
  "…" on primary content) — `Flickable`, anchors + 16 px margins, elide, enable primary only
  when valid.
- Legless settings: next title glued to the previous subtitle, a chevron floating far from its
  row, long text unaligned, **oversized custom slider knobs/switches** — use stock controls,
  64/80 px row grid, 12–16 px gaps, aligned value/chevron column, dividers, scrolling instead
  of clipping.
- **"Refresh" as a big pill button in the header** (use a pane spinner / Action Menu); round
  letter avatars or emoji avatars mixed with squircle letter avatars; headings truncated in caps.

## 11. Source of truth

- **Getting Started hub:** <https://n9.mpw.sh/developers/ux/pages/getting_started.html> ·
  **Core UI Framework:** `https://n9.mpw.sh/developers/ux/pages/` —
  `Overall_UI_Model`, `Lock_Screen`, `Home`, `The_Swipe`, `Gestures`, `Quick_launcher`,
  `Status_Bar`, `App_Linking`, `Installations`, `Accounts`, `Application_settings`, `Sharing`,
  `Transfer_manager`, `Communication`, `Productivity`, `Media`, `Ovi_Apps` (last four are empty in
  the mirror; `Service_Integration.html` is 404) · **Pattern Library:** `Navigation_Structures`,
  `Backstack`, `Deleting`, `Empty_States`, `Error_Handling`, `Fast_Scroll`, `Full_Screen`,
  `Launch_Image`, `Multiple_selection`, `Portrait_vs_Landscape`, `Saving_confirmation`,
  `Search_and_Filter`, `Sheets`, `Text_Input` · **Component Library:** `App_basic_view`,
  `Buttons`, `Controls`, `Dialogue_and_Menus`, `Group_Headers_and_dividers`, `Labels`,
  `List_items`, `Pickers`, `Progress_bars`, `Sliders_Seekbar`, `Spinners`, `System_Banners`,
  `Text_fields`, `Tool_bar`, `View_Headers` · **Develop Your App:** `Development.html`
  (recommends Qt SDK + QML UI/C++ logic; see `n9-build`) · **Demos:** `PB_Unlocking_the_Device`,
  `PB_Navigating_the_Home_Screens`, `PB_Opening_and_Closing_Applications`,
  `PB_Backstack_and_Multitaksing`, `PB_Sheets_and_Menus` (Flash-era summaries only) ·
  `https://n9.dy.fi/meego/UX/pages/Harmattan_UI.html`
- Archived full text: <https://aresluna.org/ui-style-guides/Nokia/Nokia%20N9%20UX%20Guidelines%20(2011)/>
- **Downloads** (from `getting_started.html`):
  - CoreUI Toolkit 1.6 (Nokia Pure Text Light/Regular/Bold TTFs + 8 AI source files):
    <https://n9.mpw.sh/developers/ux/downloads/NokiaN9_CoreUI_Toolkit_1.6.zip>
  - Icon Guidelines PDF: <https://n9.mpw.sh/developers/ux/downloads/NokiaN9_Icon_Guidelines.pdf>
  - Icon Templates zip (2011 MeeGo Launcher Icon Creation Kit: AI/PSD templates, glyph gradient,
    creation-kit PDF): <https://n9.mpw.sh/developers/ux/downloads/NokiaN9_Icon_Templates.zip>
- Typography/spacing source: Qt Components UI Guidelines
  <https://n9.mpw.sh/developers/html/qt-components/qt-components-meego-interfaceguide.html> ·
  Font sizes in different Harmattan releases
  <https://n9.mpw.sh/developers/html/guide/html/Developer_Library_Best_practices_for_application_development_Font_sizes_in_different_Harmattan_releases.html>
- UI design in Harmattan apps: <https://n9.mpw.sh/developers/html/guide/html/Developer_Library_Developing_for_Harmattan_UI_design_in_Harmattan_applications.html>
- Qt Quick Components (Qt 4 reference; API stays in 2.0): <https://n9.mpw.sh/developers/html/qt-components/qt-components.html>
- Qt 5 runtime specifics & modules: `n9-build` skill → `references/qt5-harmattan-developing.md`.
