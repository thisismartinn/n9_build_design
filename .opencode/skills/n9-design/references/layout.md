# Layout & geometry — the full N9 layout spec

All values are **logical px = device px** on the 480×854 N9 (no @2x assets). Sources: Nokia
**Qt Components for MeeGo** constants (`nemomobile/qt-components` `src/meego/UIConstants.js`,
`PageHeader.qml`, `ToolIcon.qml`, `ToolButtonStyle.qml`, `TabButtonStyle.qml`) and the Qt
Components *User Interface Guidelines*; **CoreUI Toolkit 1.6.0** boards A–G; Nokia UX Guidelines
(screen anatomy, portrait/landscape, sheets, launch image); `qt5-harmattan` `com.nokia.meego 2.0`
behaviour (see `components-and-patterns.md`).

## 1. Canvas, orientation, system layers

| Item | Value |
|---|---|
| Portrait | **480 × 854 px** (3.9″ AMOLED, 16M colours) — default orientation for most apps |
| Landscape | **854 × 480 px** — same content, optimised/reflowed (split view, wider columns) |
| Status bar | **system-drawn** by `PageStackWindow` (battery, operator, time, indicators); apps never draw into it; tapping opens the Settings Shortcuts overlay |
| Notification / system banner | system popup directly under the status bar (up to 3 lines + icon); apps use `InfoBanner` instead |
| App area | from below the status bar to the bottom edge (or bottom toolbar / tab bar) |
| Soft keyboard | system (Maliit), opens on text-field focus in the current orientation, sits over/under the content and resizes the page |
| Swipe edges | all four screen edges belong to the system Swipe — keep controls ≥ 8 px away from the outer edge and never start drags there |
| Assets | 1× only: 480 px-wide viewport (or 854 px wide in landscape); SVG / 9-slice / WebP / JPEG |

## 2. Master spacing scale (Qt Components `UIConstants.js`)

Use these tokens, not arbitrary numbers:

| Token | px | Where |
|---|---|---|
| `PADDING_XSMALL` | 2 | hairline gaps |
| `PADDING_SMALL` | 4 | dense inline gaps |
| `PADDING_MEDIUM` | 6 | **button spacing** in a column (`BUTTON_SPACING = 6`) |
| `PADDING_LARGE` | 8 | small gaps / icon-to-text / section spacing |
| `PADDING_DOUBLE` | 12 | between rows / group gaps |
| `PADDING_XLARGE` | 16 | **page margin** (`DEFAULT_MARGIN = 16`), container padding |
| `PADDING_XXLARGE` | 24 | hero spacing / around stand-alone content |
| `MARGIN_XLARGE` | 16 | element left/right margin |
| `CORNER_MARGINS` | 22 | 9-slice corner slice on bubbles/buttons/fields |
| `TOUCH_EXPANSION_MARGIN` | −12 | invisible hit area extension around small controls (so 51 px buttons still feel ≥ 64 px) |
| `RELEASE_MISS_DELTA` | 30 | release acceptance radius for press targets |
| `OPACITY_DISABLED` | 0.5 | disabled controls |
| `SCROLLDECORATOR_SHORT_MARGIN` / `LONG_MARGIN` | 8 / 4 | scroll indicator inset |

**Practical rules:** page side gutters **16 px** (content width = 448 px portrait); nested
content inside bordered containers gets another 16 px; rows/groups separated by **8–12 px**
(12 recommended between settings rows/groups; 16 around standalone blocks); content never
touches the screen edge.

## 3. Vertical structure (portrait)

```
y = 0      ┌──────────────────────────────────────────────┐
           │ STATUS BAR — system (≈40 px)                 │
           ├──────────────────────────────────────────────┤
           │ PAGE HEADER — 72 px portrait / 46 px land.   │  title Light 32, 16 px left
           │ (text-input header: 80 px, 14 px top/bottom) │  20/20 px top/bottom (P)
           ├──────────────────────────────────────────────┤
           │                                              │
           │ CONTENT — fills the rest, scrolls            │  x: 16 px margins (448 px)
           │  Flickable / ListView / Column + Loaders     │
           │                                              │
           ├──────────────────────────────────────────────┤
           │ TOOL BAR — 72 px portrait (icon tools);      │  ToolIcon 80×76 (P) / 80×64 (L)
           │ 56 px compact / text-button / landscape,     │  Back bottom-left, view menu bottom-right
           │ 56 px bottom content-overlay over media      │  ≤ 5 actions incl. Back + menu
           ├──────────────────────────────────────────────┤
           │ TAB BAR — 72 px portrait / 56 px landscape   │  TabButton: icon + label 24 px,
           │  (only when used instead of / with toolbar)  │  selected = Bold; ≤5 tabs (4 with Back)
           └──────────────────────────────────────────────┘
```

Notes:
- **Header heights** are the official `HeaderDefaultHeightPortrait = 72` /
  `HeaderDefaultHeightLandscape = 46`; portrait spacing 20 px top/bottom, landscape 16/14 px
  (`PageHeader.qml`). The special **text-input header** is **80 px** with 14 px top/bottom.
- A page usually has **either** a toolbar (Back + Menu) **or** a bottom tab bar; with
  tab bar + back navigation only **4 tabs** fit (the 5th slot is the persistent Back button).
- **ToolIcon** (Qt Components): width **80 px**, height **76 px portrait / 64 px landscape**;
  its 40×40 glyph is centred. The icon keeps its own padded hit area.
- **Buttons / fields / rows** (below) are the building blocks inside the content area.

## 4. Component dimensions cheat-sheet

| Component | Size / geometry |
|---|---|
| **Normal button** | default **322 × 51 px** (`BUTTON_WIDTH` / `BUTTON_HEIGHT`), label margin 10 px (icon→label 16 px), label **Bold 22**; stacked buttons spaced **6 px**; full-width variants span the 448 px content width |
| **Icon-only square button** | `SIZE_BUTTON = 64 px` target |
| **Text field** | height **52 px** (`FIELD_DEFAULT_HEIGHT`); horizontal padding per `TextFieldStyle`; hint = secondary grey; focus = 2 px accent outline; error = red outline + inline message below |
| **List item** | **80 px default**, **64 px small**, >80 px for rich rows (inbox with 2-line preview, framed groups); picture/top margin 8 px; padding between items 16 px (8 px for small items); bottom margin 12 px |
| **Avatars / thumbnails** | **64 px** or **80 px** (CoreUI B), squircle; in-list icons **32 px** default / **48 px** large (`SIZE_ICON_DEFAULT` / `SIZE_ICON_LARGE`) |
| **Count bubble** | 12 / 24 / 32 px variants (CoreUI B) |
| **Header** | 72 px portrait / 46 px landscape; text-input header 80 px |
| **Tool bar** | 72 px (icon tools) portrait; 56 px compact/text-button + landscape; 56 px content overlay; ≤5 actions |
| **ToolIcon** | 80 × 76 px portrait / 80 × 64 px landscape |
| **Tab bar / TabButton** | 72 px portrait / 56 px landscape; label 24 px, Normal → Bold when selected |
| **Sheet header** | 72 px (with status bar visible) / 64 px (covering status bar) — CoreUI E; `Cancel` left (outline capsule), verb right (accent capsule) |
| **Query dialog** | centred block on dark overlay; title Light 32, body 24 grey; stacked capsule buttons (primary top) spanning content width minus 16 px margins |
| **Group header** | Bold 18 (grey), optional hairline; starts at text column / right-aligned |
| **Scroll indicator** | 8 px short margin / 4 px long margin; thin, transient |

## 5. Screen templates (ASCII, portrait 480×854)

### A. List page (no toolbar — swipe/back or top-level)

```
┌────────────────────────────────────┐
│ status bar (system)                │
├────────────────────────────────────┤
│ Header "Items"            [chips]  │  Light 32 · filter chips · optional sort glyph
├────────────────────────────────────┤
│  ───────────────  Section heading  │  Bold 18 grey, right-aligned + hairline
│  ▉  [A]  Title Bold 26        10:46│  ▉ accent left bar (pinned/unread)
│     │    Preview Light 22 …  (3)   │  preview elided · capsule badge 24 px
│  ▉  [A]  Title Bold 26        10:47│
│     │    ••• typing…            (1)│
│                                    │
├────────────────────────────────────┤
│  [tab]   [tab]   [tab]   [tab]     │  tab bar 72 px, selected bold/raised
└────────────────────────────────────┘
```

- Rows = 2-line list item **80 px** (or 64 px single-line); avatar 64 px; avatar–text gap 16 px;
  right column (time + badge) aligned to the 16 px margin; divider starts at the text column.
- Search: white capsule field 52 px high, 16 px margins, 8–12 px below header; it may scroll with
  the list or stay fixed (never a separate header "button").

### B. Detail page (pushed page; drawn with a conversation as the example)

```
┌────────────────────────────────────┐
│ status bar                         │
├────────────────────────────────────┤
│ [Items]   Item name      (avatar)  │  header 72 px: back capsule left, title Light 24–32,
│           online (accent)          │  status subtitle accent, avatar right
├────────────────────────────────────┤
│  ┌──────────────────┐              │  incoming bubble: white, radius 18, tail left
│  │ message          │              │
│  └──────────────────┘ 10:02 ✓✓     │  timestamps 18–20 px inside bubble
│                ┌─────────────────┐ │  outgoing bubble: accent fill, white text
│                │ message         │ │
│                └─────────────────┘ │
├────────────────────────────────────┤
│ [ Message…                    📎 ] 🎤│  composer 56–64 px: white capsule field
└────────────────────────────────────┘     + paperclip inside, mic outside (16 px margin)
```

### C. Settings / form page

```
┌────────────────────────────────────┐
│ status bar                         │
├────────────────────────────────────┤
│ [Back]   Settings           [Menu] │  or page title — 72 px header
├────────────────────────────────────┤
│  Section heading (Bold 18 grey)    │
│  ────────────────────────────────  │  hairline divider
│  Dark theme                 ( o)   │  row 64 px: title Bold 24/26 left, Switch right
│  Sync method                  >    │  title + subtitle Light 22 grey (elided), chevron
│  Automatic. Try Classic if…        │  vertically centred right column
│  Background sync           Off     │  value text 20 grey right-aligned
│  ────────────────────────────────  │
│  section gap 12–16 px              │
│  [ Flickable/ListView so rows       │
│    scroll instead of clipping ]     │
└────────────────────────────────────┘
```

- Rows **64 px** (single line) or **72–80 px** (title + subtitle); 16 px gutters, 12–16 px
  between groups, dividers insetting from 16 px; value/chevron column right-aligned and centred
  vertically with the title line; long explanations go below the control or into a help sheet.
- Settings apply **in real time** (no Save).

### D. Composer / multi-step sheet

```
┌────────────────────────────────────┐
│ status bar (optional)              │
├────────────────────────────────────┤
│ [ Cancel ]             [ Send ]    │  sheet header 72 px (64 px if covering status bar)
├────────────────────────────────────┤
│  Field label (Light 22 grey)       │
│  ┌──────────────────────────────┐  │  white rounded field, height 52 px, 16 px margins
│  │ text                         │  │
│  └──────────────────────────────┘  │
│  … scrollable fields …             │
│  [ keyboard occupies lower part ]  │  Flickable keeps the action visible
└────────────────────────────────────┘
```

- One sheet deep max (a second is a redesign; only a query dialog may pop from a sheet).
- Buttons: neutral left `Cancel`, accent-filled right `Next/Send/Save/Connect` — **never Back**.

### E. Grid / media page

- Full-bleed edge-to-edge grid (3 columns for square thumbs on 480 px; 8 px gutters); controls
  float in a **56 px bottom content overlay** (dark translucent strip / rounded pill dropdown +
  menu icon) that appears on tap and times out after 5 s in full-screen.
- Launch image: content-free grey skeleton blocks matching the grid + disabled overlay.

## 6. Landscape (854×480)

- Reflow, don't stretch: **split view** (month/agenda, list/detail), or wider rows with a
  readable max text width (~500–600 px); header drops to **46 px**; **ToolIcon 80×64**;
  toolbar and tab bar drop to **56 px**; content margins stay 16 px; keyboard opens in
  landscape; sheets/action menus become a **right-side panel** (CoreUI G) instead of bottom sheet.
- Rotation must not change the task; lock orientation only when the layout demands it
  (`Page.orientationLock`, on every page concerned). Games may default to landscape.
- Check both orientations on the 480×854 / 854×480 frames before sign-off.

## 7. Status bar, banners, overlays, keyboard

- **Status bar:** system-drawn at top (white indicators on dark / dark indicators on light
  theme); leave it to `PageStackWindow` / `StatusBar`. Never add your own top inset for it —
  `Page` content starts below it automatically.
- **System banner / InfoBanner:** slides directly under the status bar; up to 3 lines + optional
  icon (system), or one line in the app's `InfoBanner` (dark rounded toast, auto-dismiss).
- **Content overlay (56 px):** bottom strip over media: Back/menu/text buttons or floating
  pill controls; dark translucent background; overlay hidden by default in full-screen and
  times out after 5 s; tap toggles.
- **Soft keyboard:** Maliit; opens in current orientation; numeric fields raise the numpad;
  the page must scroll/resize so the focused field and primary action stay visible; "Done"/action
  key closes.

## 8. Layout Do / Don't (short)

| Do | Don't |
|---|---|
| 16 px side gutters everywhere; content width 448 px portrait | controls touching screen edges or clipped (button running off the right edge) |
| 12–16 px between groups, 8–12 px between rows | next title glued to the previous subtitle |
| use the 64/80 px list grid; right column aligned | floating chevrons / mid-row times / unaligned badges |
| header 72/46 px, toolbar 72/56, tab 72/56, ToolIcon 80×76/64 | shrinking header/toolbar to ad-hoc sizes; putting a big "Refresh" pill in the header |
| dialogs = 16 px margins, stacked capsule buttons, ≤3 actions | mixed tiny square buttons + huge white input pill in one row |
| standard `Slider`/`Switch` at default size | custom oversized slider knobs / switches |
| scroll long content (`Flickable`/`ListView`) above keyboards | letting content clip at the bottom or overlap |
| keep 1× assets sized for 480×854 (and 854×480) | 1080p/@2x bitmaps, fixed widths > 480, pixel-perfect art that breaks in landscape |

## 9. Implementation notes (Qt 5 `com.nokia.meego 2.0`)

- Root: `PageStackWindow { initialPage: Page { … } }` — it owns status bar + page stack;
  `PageHeader { text: … }` as a child gives the header (`Page` has no `title`);
  `tools: ToolBarLayout { ToolIcon { iconId: … } }` gives the bottom toolbar; tabs are
  `ButtonRow { TabButton { tab: … } }` with a `TabGroup`; `ScrollDecorator` is a sibling of its
  `Flickable`/`ListView` with `flickableItem` set.
- Margins: use `anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }`
  or `anchors.margins: 16`; nested boxes +16.
- Spacing: `Column { spacing: 12 }` (groups) / `spacing: 8` (tight) / `Row { spacing: 16 }`.
- Lists: delegate height 80 (or 64); `ListView { clip: true; cacheBuffer: … }`; text
  `elide: Text.ElideRight; maximumLineCount: 1`; use stock `ScrollDecorator`.
- Buttons/fields: `Button { width: parent.width }` (full-width within 448) or fixed 322 × 51;
  `TextField { height: 52 }`; `ButtonRow`/`ButtonColumn` for button groups.
- Orientation: rely on automatic rotation; to lock a page use
  `orientationLock: PageOrientation.LockPortrait` (or `LockLandscape`); design both layouts.
- Do not hard-code status-bar height or header heights in anchors — let the components measure
  them; use the constants above only when building custom components.
