# N9 design checklists

## A. Screen spec template (copy into `DESIGN.md` per screen)

```
SCREEN: <name>                         Route: <how reached>        Back: <swipe/toolbar>
Job: <the one thing the user does here>
Orientation: <portrait | both | locked: why>
Type scale used: <Header 32 / Body 24 / List title 26 Bold / Subtitle 22 / Group 18 Bold …>
Accent: <highlight colour + where applied>

Zones (portrait 480×854):
┌─────────────────────────────────────┐
│ Status bar (system)                 │
├─────────────────────────────────────┤
│ Header: <title text — Light 32>     │  height 72 px portrait / 46 px landscape
├─────────────────────────────────────┤
│ Content (16 px side margins):       │
│  - <component> <purpose> <data>     │
│  - <component> <purpose> <data>     │
├─────────────────────────────────────┤
│ Toolbar: [Back] ... [actions] [Menu]│  ≤5 actions; Menu: 2–5 verb+object items
└─────────────────────────────────────┘

States:
- Ideal:   <what the user sees>
- Loading: <BusyIndicator placement: pane / in-content / modal / sheet; ProgressBar if known>
- Empty:   <first-run educational | user-cleared centred message + controls>
- Error:   <inline under field | InfoBanner | QueryDialog + exact copy>
- Offline: <cached data / notice>

Dialogs/sheets: <QueryDialog/Generic/Action Menu/Object Menu/Sheet + option order>
Saving: <auto on Back | explicit verb + Cancel; confirm disabled until changed>
Launch image: <skeleton of landing page; no strings/CTAs/tab highlights>
Landscape: <what reflows; any lock?>
Inverted theme: <accent + contrast check>
Icons: <launcher 80×80 squircle | in-app 64/40/32 | toolbar iconIds>
Haptics/sound: <where; respects silent profile>
Copy: <tone check: human, short, polite, friendly, switched-on; qsTr()>
Localisation: <30–50 % extra width; long-string test>
```

## B. Design review checklist (31 points)

| # | Check | Pass condition |
|---|---|---|
| 1 | **Swipe-safe** | No control, slider, carousel or drawer relies on dragging from a screen edge; flicks used inside content. |
| 2 | **Status bar untouched** | `PageStackWindow` draws it; no custom status bar or hiding except justified full-screen content. Clock refresh workaround in place (`qml-pitfalls.md` §22). Check a clock change, Wi-Fi after resume and tap to open the system menu. |
| 3 | **Back/Menu placement** | Back bottom-left, Action Menu bottom-right on every page that needs them; no close button. |
| 4 | **Backstack** | Top-level page has no Back; every deeper page has it; Back returns to the previously viewed screen (history, not hierarchy); returning to top clears history. |
| 5 | **Navigation structure** | One consistent model: tab bar ≤5 nav-only options (no actions/New in tabs, sticky per-tab state) or drill-down or 4 tabs + persistent Back (inactive at top level, historical within tab). ≤3 levels. |
| 6 | **Screen anatomy** | Optional one-line header; content 16 px side margins (or deliberate full-bleed); toolbar ≤5 actions incl. Back/Menu; no nested scrolling. |
| 7 | **Spacing metrics** | Default margin 16 px; header 72 px portrait / 46 px landscape (80 px text-input header); list rows 80 px default / 64 px small; picture top 8 px, item padding 16/8 px, bottom 12 px; button column spacing 6 px. |
| 8 | **Typography** | Nokia Pure Text via theme; sizes from the official scale (32 Light header, 24 Light body, 26 Bold list title, 24 Bold small title, 22 Light subtitle/field label, 18 Bold group header); no 1-px lines; wrapped text line height 1.3× (24→32, 32→42). |
| 9 | **Text robustness** | 30–50 % extra space reserved for translations; truncation uses `…`; active-process labels contain no dots ("Loading", not "Loading..."); RTL-safe layout. Test wrapping tags, long names and counts alongside a thumbnail. |
| 10 | **Touch targets & one-hand** | Rows/buttons ≥64 px (80 px norm); primary action reachable with thumb; destructive actions in menu/dialog. |
| 11 | **Highlight colour & theme** | One highlight colour per app, applied consistently (selection, progress, positive actions), tied to launcher icon; theme colours/fonts only (no hard-coded hex); light + **inverted** checked for contrast; inverted offered where useful. |
| 12 | **Typography & visual hierarchy** | One primary job per screen; clear title/body/subtitle hierarchy; no dense desktop forms; visual style simple, consistent, quiet (Nokia visual principles). |
| 13 | **Launcher icon spec** | 80×80 PNG-24 transparent; squircle 78×78; glyph inside 54×54 focal zone; white glyph + kit gradient/shadow; precast or masked own background (>78×78); no text-heavy glyph; no iOS/Android look. |
| 14 | **In-app & toolbar icons** | In-app: 64×64 box, pictogram ≤40×40 container on 32×32 inner box, 3 px round-cap strokes, 2 px negative space, 30° rotation, corner radii 2/1/4 px. Toolbar: platform `iconId`s or matching monochrome set; never colour/photographic. One icon family per app. |
| 15 | **Dialogue rules** | Right type per case: Query (title, ≤3 actions, ≥2 stacked vertically, primary first, must tap a button); Generic (title + X, simple taps, no sliders/switches/progress); Action Menu (right-most toolbar, 2–5 one-click verb+object items, "Add name"/"Show email", not navigation/hide); Object Menu on long-press. Option order: primary → secondary → Share → negative; positive top/right, negative bottom/left. |
| 16 | **Sheets** | Only for complex/multi-step tasks; slide up from bottom, no bottom toolbar, top text-button bar ≥1 (Cancel + verb, never "Back"); at most one extra sheet; composer hides non-mandatory fields, primary enabled only when valid, first field focused only for new items. |
| 17 | **Saving & confirmation** | Simple reversible changes save automatically on Back (no Save button); complex/irreversible flows have explicit verb + Cancel, confirm disabled until change; "Save as draft?" prompt when losing work. |
| 18 | **Empty states** | First-run → educational content + start action; user-cleared → simple centred message ("No notes yet"), controls visible (may be inactive, never removed). |
| 19 | **Error handling** | Inline below the field as soon as the user leaves it; primary disabled until valid; invalid fields highlighted; multiple causes summarised once; `InfoBanner` for non-actionable, `QueryDialog` for critical; copy states cause + fix ("Memory full. Please delete some documents and try again."). |
| 20 | **Loading & launch image** | Spinner in the right place (view-header pane / in-content / modal / sheet); `ProgressBar` when duration known; launch image is a content-free skeleton of the landing page (no logo splash, no strings/CTAs, tabs not highlighted, toolbar disabled; appears ≤300 ms, landing crossfade ≤250 ms, landing ≤400 ms). |
| 21 | **Copy & tone** | Human, short, polite, friendly-but-not-overfamiliar, switched-on; no engineering jargon; action items verb+object in 2–3 words; all strings in `qsTr()`; long-string + plural checks. |
| 22 | **Components real** | Every QML type/property exists in `com.nokia.meego 2.0` or vendored Mt modules; no invented APIs; no unverified Events Feed API / Qt Location / WebView / BLE on the Qt 5 runtime. |
| 23 | **Performance** | Lightweight list delegates; images sized via `sourceSize`; static effects only (`cached: true`); secondary pages lazy-loaded; QML compiled; no decorative animation; launch image used because Qt 5 has no boosters. |
| 24 | **Device verification** | Screenshots at 480×854 (portrait + landscape if supported); swipe from all four edges returns Home; keyboard opens/numpad auto for numeric; rotation behaves; closes from switcher; light + inverted themes checked. |
| 25 | **Cross-app & deep links** | Backstack never crosses apps; deep-linked entry swaps Back for **Up** to top level; cold-launch deep link works; single-instance overwrite (no duplicate app instances; only Messaging/Email composer may multi-instance); no "return to previous app" Back hacks. Relaunch a running reader and check the page and scroll position. |
| 26 | **Deleting** | Prompt only for major/unrecoverable loss (no prompt for alarms-like harmless deletes); follow-up feedback shown (removed from list / back to list / next image); Delete placement: far right toolbar when no Action Menu, immediately left of Action Menu otherwise, also in Action Menu / long-press Object Menu / multi-select. |
| 27 | **Multiple selection** | Entered via Action Menu ("Delete multiple items"); View Header shows the action name + optional Select all/Deselect all; action + Cancel in Toolbar; tap selects; heavy actions show modal spinner over the view; returns to original view; consider omitting Select all for expensive actions. |
| 28 | **Full screen, accounts, settings, transfers, sharing** | Full screen: controls hidden, tap reveals overlay, overlay times out after 5 s, clear exit/Swipe (or paused-state control + cue for games). Apply simple settings immediately. Check cancellation, taps beneath a closed source picker, signed-out and signed-in states, and unavailable usernames. See [reader and account flows](reader-and-account-flows.md). Sharing/multi-file actions in Action Menu; transfers show progress + cancel + failure state (system APIs absent on Qt 5 → in-app fallback). Quick Launcher/Lock Screen untouched. |
| 29 | **CoreUI toolkit / aesthetic fidelity** | Compare against the CoreUI 1.6 boards (light + dark, magenta = accent stand-in) and the real screenshots: toolbar 72 px (compact/text 56 px); sheet headers 72/64 px; headers 72/64 px; squircle+capsule shapes; one accent on the colour-story elements only; no Material/iOS/Holo look. Quick checks from `visual-aesthetic.md` §7 pass. |
| 30 | **Do/Don't concrete pass** | Compared with `references/do-dont.md` + `assets/do-dont/`: accent header with Light-32 title, sections with right-aligned headings/hairlines, squircle avatars, Bold-26/Light-22 rows with `…`, time + capsule badge, quiet accent bars (Do list); rich content kept inside its container + a single white capsule input bar (Do detail view; in the conversation example: bubbles/ticks/reply bar/reaction/voice). None of: giant ALL-CAPS titles, ad-hoc mixed-shape control rows, gradient "Offline · Retry" banner, tinted background, off-brand accent, clipped buttons/text, oversized slider knobs, colliding settings rows, floating chevrons, header "Refresh" pill, mixed avatar shapes. |
| 31 | **Exact layout & typography constants** | Uses the Qt Components constants (see `layout.md`, `typography-and-visual.md`): margin 16; padding tokens 2/4/6/8/12/16/24; header 72 portrait / 46 landscape (text-input 80); toolbar & tab bar 72 portrait / 56 landscape+compact; ToolIcon 80×76 P / 80×64 L with 40×40 glyph; buttons 322×51 with 6 px column gap; field 52 px; rows 64/80; avatars 64/80; icons 32/48; type sizes only from {16,18,20,22,24,26,28,32} — 32 Light header, 26 Bold list title, 22 Light subtitle, 22 Bold buttons, 24 tab labels (Bold when checked); line height ×1.3; theme colour tokens only; icons from the 75 built-in `toolbar-*` ids or custom 40×40 monochrome assets (no invented ids). |

## C. Anti-patterns (reject on sight)

- ViewPager/drawer/edge-swipe controls, hamburger top-left, 5-item bottom tab bars with actions
  mixed in, FABs, iOS-style nav bars, Material shadows → none of these are Harmattan.
- `QWidget`-like dense forms, tiny 24 px buttons, three-column toolbars, nested scrolling.
- Splash screen whose only job is a logo; logo used as a launch image; onboarding carousel at
  first launch.
- Blocking modal for a success message (use `InfoBanner`); QueryDialog with 4+ buttons or
  horizontal yes/no; Action Menu with 6+ items, submenus, or "Settings"/"Exit" entries.
- Hard-coded colours, gradients or fonts; fixed pixel layouts that break in landscape; mixing
  several highlight colours; accent colour not present in the launcher icon.
- Typography: defaulting to 12–16 px text "like the web", 1-px dividers, non-Nokia Pure fonts
  mixed in, all-caps paragraphs, emoji-as-icons in toolbar, "Loading..." dots.
- Copy: "Unable to…", "Invalid input", "Error 404", "Verify settings", "Synchronise your
  calendar with the device", "oops!" / "eek" — not Nokia N9 voice.
- Icons: iOS-style rounded squares, coloured/photographic toolbar icons, pictograms exceeding
  the 40×40 in-app container, glyph outside the 54×54 launcher focal zone, icon fonts in toolbar.
- Ignoring offline: spinners hanging forever on no network; no retry; no empty state.
- Designing around features the Qt 5 runtime lacks (embedded web pages, maps module, BLE,
  contact writes, Events Feed API) unless verified with the user.
- Copying Meltemi/Nokia artwork or Nokia Pure font files into a distributed app without checking
  the licence/copyright notices (CoreUI Toolkit and Launcher Kit are Nokia's).

## D. Sign-off rubric (score before implementing)

- **Must pass:** 1, 2, 3, 4, 11, 13, 15, 18, 19, 22, 24, 25.
- **Should pass:** 5–10, 12, 14, 16, 17, 20, 21, 23, 26, 27, 28, 29, 30, 31.
- Any "must pass" failure = redesign that screen before writing QML.

## E. Source quick links for reviewers

- UX hub: <https://n9.mpw.sh/developers/ux/pages/getting_started.html> ·
  Icons: <https://n9.mpw.sh/developers/ux/pages/Icons.html> ·
  Use of text: <https://n9.mpw.sh/developers/ux/pages/Use_of_text.html> ·
  Colour: <https://n9.mpw.sh/developers/ux/pages/Colour.html> ·
  Hardware: <https://n9.mpw.sh/developers/ux/pages/Hardware.html> ·
  Tone & Language: <https://n9.mpw.sh/developers/ux/pages/Tone_and_Language.html> ·
  Dialogs & Menus: <https://n9.mpw.sh/developers/ux/pages/Dialogue_and_Menus.html> ·
  Sheets: <https://n9.mpw.sh/developers/ux/pages/Sheets.html> ·
  Launch image: <https://n9.mpw.sh/developers/ux/pages/Launch_Image.html> ·
  Saving & confirmation: <https://n9.mpw.sh/developers/ux/pages/Saving_confirmation.html> ·
  Error handling: <https://n9.mpw.sh/developers/ux/pages/Error_Handling.html> ·
  Empty states: <https://n9.mpw.sh/developers/ux/pages/Empty_States.html> ·
  Navigation: <https://n9.mpw.sh/developers/ux/pages/Navigation_Structures.html> ·
  Backstack: <https://n9.mpw.sh/developers/ux/pages/Backstack.html>
- UI metrics/type scale: <https://n9.mpw.sh/developers/html/qt-components/qt-components-meego-interfaceguide.html>
