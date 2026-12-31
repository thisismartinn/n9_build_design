# Nokia N9 UX Guidelines — distilled reference

The **Getting Started hub** (<https://n9.mpw.sh/developers/ux/pages/getting_started.html>,
"Welcome to the Nokia N9 UI", updated 22 Feb 2012) is the entry page: it links the Overview pages
(Hardware, Guiding Principles, Visual Principles, Colour, Icons, Logos, Non-visual Feedback, Tone
& Language, Use of Text, Localisation), the Core UI Framework, Pattern Library, Component Library,
and the **Downloads** (Icon Guidelines, Icon Templates, Toolkit). This file distils the core
UX model; the other reference files hold the detail:
`typography-and-visual.md`, `iconography.md`, `patterns-and-copy.md`, `components-and-patterns.md`.

Sources: Nokia N9 UX Guidelines (2011) as mirrored at `https://n9.mpw.sh/developers/ux/` and
`https://n9.dy.fi/meego/UX/pages/Harmattan_UI.html`; archived at
`https://aresluna.org/ui-style-guides/Nokia/Nokia%20N9%20UX%20Guidelines%20(2011)/`;
Harmattan Developer Library "UI design in Harmattan applications".

## Guiding principles

- **Big experience, small screen** — "I want my smartphone to fit in my pocket." Dedicated
  hardware/software buttons are replaced by gesture navigation. Maximise screen real estate.
- **One hand, one finger** — "I want to use my smartphone with one hand." Swipes work one-handed;
  reachable controls.
- **Effortless journeys with simple interactions** — swiping from *any edge* gives one consistent
  way between apps and Home; Open Applications view holds recent tasks; **colour-coordinated apps**
  (same accent colour in app icon, event feed, open-app thumbnail and full app) tell people where
  they are.
- **Meaningful messaging** — quick access to messages/events; one combined Events feed;
  notifications visible even on the lock screen.
- **A better home** — three views (Events, Applications, Open Applications) on one horizontal row,
  simple flat UI, "get home with a quick swipe".

## The Swipe (the one rule that shapes everything)

- While in a full-screen app, a swipe **from any edge** returns to the most recently accessed Home
  view (the view the app was launched from: Events, Applications or Open Applications).
- Users may enable **"Swipe to close"** for swipes starting from the top edge: the app closes and
  the user returns to the most recent Home screen. (System setting; apps don't implement it.)
- **Design rule:** avoid interactions that require dragging or swiping **from the screen edge**.
  The replacement gesture inside apps is the **flick**.
- Special cases (e.g. games) may **disable Swipe**: then there must be an **on-screen control**
  that closes or minimises the app.
- Multitouch pinches may be performed with both hands — keep pinch areas away from edges.

## Home views

### Events view
- Top: **notifications** (missed call, new SMS, …). Below: **events feed**, vertically scrolling,
  newest at the top.
- Event updates are **deep links** into the relevant app/content (tap → app opens in context).
- A user must be able to **remove event updates manually**; the app must not auto-delete them.
- While unread/unopened, a notification stays in Events and remains actionable.

### Applications view
- **Four-column grid**, vertical scroll, new apps appended at the end.
- Dragging the right edge pages up/down by a viewport at a time.
- **Long-press** an icon to move it; releasing drops it and other icons rearrange.

### Open Applications view
- Grid of thumbnail cards for recent apps; **most recent** top-left; order updates as you switch.
- **Pinch** toggles the grid between **3×3 and 2×2**.
- **Long-press** a thumbnail to remove it from the view (closes/removes the task).

## Screen areas (Harmattan app view)

1. **Status Bar** — battery, network, missed notifications, presence. Tapping opens the status
   menu. **Completely off-limits to apps** (system/`PageStackWindow` draws it).
2. **Header Bar** — optional; usually the title. Keep it one line and short.
3. **Content area** — the bulk of interaction. Use 16 px margins unless media is full-bleed.
4. **Bottom Toolbar** — fast access to common functions or tabs. **Back is always bottom-left;
   Menu is always bottom-right** when present.

## Layout & components

- Use **Qt Quick Components** (`com.nokia.meego`): every UI built with them automatically supports
  portrait and landscape, theme colours and platform conventions.
- Compose with `PageStackWindow` → `Page` (`PageHeader`, tools `ToolBarLayout`, content) → push/pop.
- Dialogs: `QueryDialog` (confirm/input), `SelectionDialog` (pick one), `Dialog` or `Sheet` (custom).
  Transient confirmations: `InfoBanner`. Menus: `Menu` + `MenuLayout` + `MenuItem`.
- Indicators: `BusyIndicator` (inline), `ProgressBar` (determinate), `ScrollDecorator` on
  scrollables.
- If porting non-component UI: wrap plain Qt Quick inside `Page`; QWidget is unsuitable (too
  small for fingers); QGraphicsView needs a MeeGo Touch wrapper.

## Touch, feedback, motion

- Direct manipulation; shallow hierarchies; content first.
- **Non-visual feedback:** subtle sound + haptics where it confirms action (Qt 5: Qt Feedback
  `ThemeEffect`). Respect silent mode.
- Motion explains hierarchy: push/pop page transitions, fades for state changes; keep it short.
- **Themes:** extendable theme architecture; app accent colour should coordinate icon, feed and
  open-app card.

## Visual identity basics

- Icon: 80×80 launcher icon, Harmattan squircle silhouette; Nokia's icon templates + CoreUI
  Toolkit 1.6 (buttons, indicators, controls) at <https://n9.mpw.sh/developers/ux/>.
- Typography: Nokia Pure (system font; no need to bundle); clean hierarchy; no decorative fonts.
- Palette: neutral backgrounds via theme; one accent colour. Check light ("blanco") and inverted.

## Accessibility & ergonomics

- No dedicated accessibility specs: apply general rules — sufficient contrast (no red on green),
  large enough fonts, don't rely on colour alone, generous touch targets, one-hand reach for
  primary actions.
- Edge zones belong to the Swipe; never place actionable controls in the outer few pixels.

## Quick do / don't

| Do | Don't |
|---|---|
| Let swipe-from-any-edge go Home | Bind edge-drag/sliders to screen edges |
| Back bottom-left, Menu bottom-right | Put Back top-left (iOS/Android style) |
| `PageStackWindow` + `Page` + `ToolBarLayout` | Draw your own status bar |
| One accent colour tied to icon/feed/cards | Rainbow chrome or stock Android/iOS look |
| Flick inside content | Drag-from-edge carousels |
| Deep-link events, let users clear them | Auto-delete feed items |
| `QueryDialog`/`SelectionDialog`/`Dialog` | Custom modal overlays |
| 4-column grid icon (80×80) | Non-squircle or text-laden icon |
| Design loading/empty/error/offline states | Blank screens with a spinner only |
