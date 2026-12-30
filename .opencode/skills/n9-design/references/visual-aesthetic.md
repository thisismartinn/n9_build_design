# N9 visual aesthetic — learned from the actual pictures

I looked at the real visuals (not just the text): the image galleries behind the UX guideline pages
(117 screenshots/diagrams from `https://n9.mpw.sh/developers/ux/images/…`), all **13 pages** of
`NokiaN9_Icon_Guidelines.pdf`, the **19-page** Launcher Icon Creation Kit PDF, the PSD/AI
templates inside `NokiaN9_Icon_Templates.zip`, and all eight **CoreUI Toolkit 1.6.0** AI spec
boards (A–H, rendered and viewed; see `coreui-toolkit.md`) plus the Nokia Pure Text font files
inside it. This file records what the design *looks* like so QML can imitate it instead of only
following rules.

---

## 1. The two moods

| Mood | Where | Look |
|---|---|---|
| **Light "blanco"** | Most apps (contacts, mail, calendar, gallery, settings, search, checklists) | Soft cool light-grey canvas (`~#ececec–#f0f0f0`), pure white surfaces, near-black text (`~#191919`), grey secondary text, white pill/capsule buttons with a gentle top-light gradient and hairline border; accent colour for focus, selection, primary actions. |
| **Inverted / black** | Home (Events, Applications, Open Applications), Lock screen, Status-bar pull-down, system menus, many sheets/dialogues, media & camera, keyboard | True black `#000` background, white primary text, grey secondary text (`~#8c8c8c`), photos/coloured icons glow against black, same accent colours as light theme. Saves AMOLED power. |

Home & lock screen are **always dark**; most apps are light by default but may be inverted. Menus
and sheets dim/blur what's behind (photo content stays visible under a dark scrim on the Lock
screen/Events view).

## 2. Shape language — squircle + capsule

- **Squircles everywhere:** launcher icons (78×78 in 80×80), avatars (circular or squircle),
  list thumbnails (grey rounded squares), checkboxes (rounded squares), loading spinner (a
  **squircle-shaped ring** — light grey ring with a dark arc, centred), notification icons.
- **Buttons are capsules** (fully rounded ends, ~40–48 px tall), never sharp rectangles:
  - *Normal (light):* white→very light grey vertical gradient, thin grey border, dark semibold text.
  - *Pressed:* darker accent / deep blue fill, light text.
  - *Selected / primary:* accent-coloured vertical gradient (light top → deeper bottom), white text.
  - *Disabled:* washed-out pale fill, grey text; selected+disabled = pale accent.
  - *On dark overlays (dialogs):* black capsule with **thin light-grey outline**, white text;
    primary/positive actions are filled with the accent colour (`Save`, `Send`, `Connect`,
    `Next`), negative ones are outlined (`Cancel`, `No`). In sheets the top bar has Cancel on
    the left, positive verb on the right; **never "Back"**.
- **Text fields/search:** white rounded rectangles (radius ~8 px; search bar is a full capsule)
  with subtle border; focus = **2 px accent outline + cursor**; hint text light grey; error =
  red/orange outline plus a small red message below.
- **Switches:** ~52×30 px pill track — off = light grey with white knob left; on = accent-blue
  gradient with white knob right; disabled versions pale.
- **Checkboxes/radios:** ~28 px rounded square/circle — unchecked light grey with soft inner
  shadow, checked accent-blue gradient with a white tick.
- **Menus/cards:** white rounded-card groups (radius ~12–16 px) with hairline separators inside a
  light-grey sheet panel; the sheet has rounded top corners and a title row with a **black
  circular "×"** at the top right.
- **Progress bars:** thin (~4–6 px) horizontal bar: determinate = accent fill on light track;
  indeterminate = diagonal **hatched stripe** fill.
- **Tabs:** bottom bar, icon + tiny label; the selected tab is a raised white pill/tab on the grey
  bar.
- **Tool bar:** light gradient strip at the bottom; flat monochrome dark icons; Back at left;
  **right-most menu icon = three horizontal bars (hamburger)**; up to five actions; optional text
  button in the middle instead of icons.

## 3. Colour

- **System/stock accent = bright azure blue** (`~#1e8fe1 → #2b83cc` gradient; pressed deep
  `~#0e4f85`; checkbox/switch blue `~#268adc` / `#2f7fc2`). Used for focus rings, keyboard action
  key, stock buttons, progress fills, selection.
- **Each app owns a highlight colour from the fixed palette** (segmented colour wheel):
  green, teal/cyan (`~#1dabcc`, seen on Contacts rows/buttons), blue (Mail), purple/violet,
  magenta/pink, red/orange (Calendar `~#f26522` accents), amber/yellow, plus light/dark shades
  per hue family (custom header variations sheet). The same accent colours the app's icon,
  header, primary buttons, selected rows (full accent fill with white text + white star),
  progress bars, picker selection bars and keyboard action key.
- **Neutrals:** light canvas ≈ `#e8e8e8–#f0f1f2`, white `#ffffff`, hairline `#d0d3d6`-ish,
  text `#191919`, secondary text `#767676–#a6a8ab`, disabled `#b2b2b4`; dark canvas `#000000`,
  panel `#1c1c1e–#2a2a2a`, text `#ffffff`, secondary `#8c8c8c`.
- **Error/warning:** warm red-orange rounded-square icon with white "!"; inline error text
  red-orange; `InfoBanner` = dark rounded toast under the status bar with a red warning circle +
  white text (auto-dismisses).
- **Icon palette (example sheet):** Phone green, Messages/Web/Mail blues & cyans, Gallery
  purple flower, Music pink note, Video violet play, Ovi Music magenta bag, Store blue bag,
  Maps green compass, Drive green car, Feeds orange RSS, Calculator amber, Calendar white with
  orange top bar + red "12", Clock white with black tick + thin orange hand, Camera white with
  black lens, Settings grey gear, Documents/Notes white paper with orange/grey accents,
  Nokia.com blue square with white wordmark.

## 4. Iconography look

- **Launcher icons** are glossy-but-clean 2011 skeuomorphs: squircle with **vertical light→dark
  gradient** (lighter top), subtle inner highlight near the top, **white glyph** with soft drop
  shadow and slight bevel/gradient — placed in the centre **focal zone (54×54)**. The example set
  is white glyphs on saturated single-hue squircles; calendar/notes/clock use white paper
  backgrounds. Composition is calm, single object, no tiny detail, no text except semantic
  numerals/letters ("12", "N", "@").
- **In-app icons:** flat **white pictogram on a soft grey squircle tile** (or monochrome directly),
  centred on the 32×32 inner box within the 40×40 container; 3 px stroke rule (arrows 4 px),
  fully round stroke ends, 2 px negative space, 30° primary rotation (secondary angles snapped to
  whole-number angles such as 45° for mountains/magnifier), rounded corners 2/1/4 px.
  Strike-throughs 3 px at 30° top-right→bottom-left with a 2 px shadow below.
- **Toolbar icons:** completely flat monochrome: white on dark, black on light, plus **dimmed**
  state; 40×40 box, 2 px negative space, 3 px rounded corners for regular shapes, arrows 4 px
  round-capped strokes snapped to the pixel grid. Show them in a toolbar strip to check visual
  balance. Style reference inside the guidelines: `meego-icons-master-doc.ai`.
- **Icon kit files** (inside the zip): `templates/1_…_PRECAST_background.psd/.ait` (pick a
  pre-made coloured squircle + drop in a white glyph; shadow/gradient automatic) and
  `templates/2_…_INDIVIDUAL_background.psd/.ait` (own art clipped by a squircle clipping-path
  mask; artwork >78×78 px), `graphic style/meego_launcher_glyph_gradient.ai`. PSD template canvas
  is 80×80; precast composite = yellow-orange squircle 78×78. AI template layers carry guides
  `DO NOT EDIT: FOCAL ZONE / HIGHLIGHT / BOUNDING BOX (80×80)` and `PLACE YOUR GLYPH HERE`;
  export via Save for Web → **PNG-24 with transparency**.

## 5. Layout & composition in the screenshots

- **Lists are airy and quiet:** white rows on light grey, generous 64/80 px rows, **no dividers**
  for simple text rows; small bold dark title + lighter grey subtitle; circular avatars or grey
  squircle thumbnails at the left; stars/chevrons at the right; section letters (`A`, `B`) or
  small grey group headers. Selected/multi-select rows become **solid accent bars** with white
  text. Search field sits on top as a white capsule with grey "Search" placeholder.
- **Headers are minimal:** either no header (list starts directly), a small light-grey
  view-header label on a faint strip at top left, or a large Light-32 title. No heavy app bars,
  no drop shadows, no coloured headers by default except where the accent is used (contacts sheet,
  calendar arrows, pickers).
- **Home & multitasking:** black canvas; Events view = date in huge Light type ("Fri 9.3."),
  weather, `NEWS FEED` micro-label, white bold names, grey meta text, photo thumbnails; a small
  outlined pill button ("Refresh") in the corner. Applications view = 4-column grid of vivid
  squircle icons with tiny white labels; edit mode adds **red minus badges** on icons and an
  outlined "Done" capsule centred at the bottom. Open Applications = grid of live screenshot
  cards on black (pinch 3×3/2×2). Lock screen = full-bleed photo wallpaper, big white clock/date,
  stacked white notification cards with app icons.
- **Status-bar pull-down / Settings Shortcuts:** black overlay sheet with a segmented control
  (`Ringer: Silent | Beep | Ringing`, blue highlight on the active segment), magenta media volume
  slider, list rows with squircle icon tiles (green phone, cyan presence dot, hourglass for
  transfers) — compact, dark, vivid accents.
- **Dialogs:** blocking Query = dark/black full screen (portrait) or wide black panel (landscape)
  with centred **white Light title**, small grey body text, two stacked outlined capsules
  ("Register now", "Remind me later"). Error dialog = black screen, big **red-orange squircle
  icon with white "!"**, white heading ("No internet connection"), grey explanation, stacked
  outlined capsules ("OK", "No Settings").
- **Menus & sheets:** bottom sheet (portrait) / right-side sheet (landscape) with light grey
  panel, title row + circular ×, white rounded list card; backdrop dimmed. Sheets in dark apps
  (WLAN, contacts) = black background, top bar Cancel (outlined pill) + Connect/Save (accent
  filled pill), white rounded input fields, white text; keyboard dark with accent action key.
- **Sheets in light apps** (mail composer, search) = light grey panel with Cancel / Send pills,
  white rounded search/fields, blue action key in keyboard.
- **Launch image:** not a logo — a **grey pixel-mosaic silhouette** of the landing view (grid
  blocks replacing the photo grid) with a disabled-looking bottom bar. It is literally the
  layout's skeleton.
- **Empty state:** inverted photo-app onboarding screen: very large thin Light headline in
  white/grey centred over a dark textured background ("Send texts or chat on Facebook, Skype,
  Google and more"), with two outlined capsule buttons at the bottom ("Send SMS", "Add IM
  accounts"). User-cleared states revert to a smaller centred message in the content area.
- **Calendar / split layouts:** portrait = month grid with orange circled today; landscape =
  month grid left + agenda list right; bottom toolbar with "+" left, view-mode icons and menu
  right. Accent orange arrows top-left/top-right flank the month name.
- **Picker:** dark screen, accent-coloured section title ("TimePicker"), 3-column tumbler with a
  full-width accent highlight bar on the selected row, grey column labels (HR/MIN/SEC) below,
  then two dark gradient capsules (Confirm / Cancel).
- **Keyboard:** dark charcoal with slight top-light key gradient; rounded-square keys with white
  uppercase letters (shift→lowercase), grey function keys (`?123`, comma, period, shift,
  backspace); bottom-right action key filled with accent colour (`OK`, `Next`, `Search`,
  `Connect`); selection drag shows a magnifier, misspelled words highlighted, suggestions row
  above keyboard; language switch caption 1 s.
- **Gallery/multitasking:** photos are the hero — edge-to-edge grid, translucent black bottom
  bar with a rounded dropdown ("All photos") and menu icon; no chrome otherwise.
- **Games/full screen:** full-bleed art with HUD; paused overlay shows "SWIPE TO EXIT →",
  RESTART, SETTINGS and a top-right RESUME pill — the visual cue that Swipe is back.

## 6. Typography in the visuals

- **Nokia Pure Text** throughout — Light for big titles, dates, clock, empty-state headlines,
  drum values (e.g., "Fri 9.3.", "10:49", "TimePicker"); **Bold** for list-item titles, names,
  button labels, headings inside sheets ("Options"); **Light 22–24** for subtitles/body;
  small light-grey section labels in caps ("NEWS FEED"). Nothing decorative, no serifs, no
  all-caps body copy.
- Contrast is strong: near-black on white in light theme, pure white on black in inverted;
  secondary text sits clearly lighter; accent only for interactive/selected/positive elements.

## 7. Quick "does it look Harmattan?" test

1. Black or cool-light-grey background, white or near-white surfaces — no beige, no Material
   elevation shadows, no gradients over text.
2. Squircle icons/avatars/thumbnails + **capsule** buttons/fields; the only square corners are
   cards in menus (rounded ~12–16 px).
3. Exactly **one** accent colour per screen family (from the palette), reused in selection,
   primary button, progress, focus ring, icon; stock blue when nothing else.
4. Thin light-weight titles, bold list titles, grey secondary lines, capsule white search field.
5. Bottom toolbar with flat monochrome icons: Back left, hamburger right; selected tabs as white
   pills.
6. Photos only where content is media (lock screen wallpaper, gallery, events thumbnails) —
   otherwise flat surfaces.
7. Spinner = squircle ring; progress = thin bar (hatched if indeterminate); toasts = dark rounded
   card under the status bar with a red warning dot.
8. Nothing looks like iOS 14 / Material / Holo: no FAB, no top app bar with hamburger, no rounded
   card grids with shadows, no 5-tab bottom bar with centre action button, no flat coloured
   header bar except the accent rule above.
