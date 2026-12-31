# Do / Don't — learn from concrete N9 screens

The rules here apply to any N9 app; a messaging app serves as the worked example. The **Do**
examples come from a polished Harmattan-style app of that kind; the **Don't** examples are real
screens (dark-theme ports) that break the N9 rules in ways that are easy to make in QML. Look at the bundled images in `../assets/do-dont/`, then
read the reasons and the fixes.

| File | Shows |
|---|---|
| `../assets/do-dont/do-chat-list.png` | **DO** — list screen (chats), light theme |
| `../assets/do-dont/do-chat-view.png` | **DO** — detail view with mixed content (a conversation), light theme |
| `../assets/do-dont/dont-crowded-compose-bar.png` | **DON'T** — crowded bottom input bar, gradient "Offline · Retry" pill, loose back button (photo of the N9) |

Other Don't examples below (giant ALL-CAPS titles, tinted background + "Refresh" header button,
clipped Verify buttons + giant white textarea, cramped settings with oversized slider, colliding
settings rows) were reviewed from screenshots too and are described in words so they still work
for text-only agents.

---

## 1. DO — list screen (`do-chat-list.png`, a chat list)

**Why it reads as a native N9 app:**

- **Accent header.** Full-width header in the app's cyan-blue highlight colour, **Light 32**
  title ("Все чаты") in white on the left, small rounded filter chips beside it (blue / violet /
  magenta — accounts or folders), and a compact sort/expand glyph on the right. The accent is the
  same one used for unread badges, the pinned bar, typing dots and outgoing bubbles.
- **Calm light canvas.** Near-white/very light grey list surface under the accent header, dark
  #191919 titles, grey previews. No gradients over text, no drop shadows.
- **Sections, not a flat dump.** Right-aligned small grey headings ("Закреплённые 📌",
  "Сегодня", "Вчера") with a hairline rule filling the remaining width on the left. Three
  sections, each separated visually.
- **Squircle letter avatars in a restrained palette.** 56–64 px rounded-square tiles in orange,
  amber (star glyph for Favourites), olive green, charcoal ("N9"), violet, coral, pink — white
  Light letter or simple glyph centred. Presence shown as a small green dot at the top-right of
  the avatar; online states don't repaint the whole row.
- **Row hierarchy is exact.** Title **Bold 26** dark, one line, never ALL CAPS; preview
  **Light 22** grey with a single-line ellipsis ("Артём: Выйдем в субботу поран…"); right column
  has a small time (accent for unread, grey for read) and a **capsule badge** with a bold white
  number; a small check mark marks read receipts; a mic icon precedes a voice-message preview;
  a muted icon sits next to a muted chat's title; a three-dot typing indicator uses the accent
  colour.
- **Pinned / unread row cue.** A thin vertical accent bar at the far left marks pinned rows
  (first two) and another accent bar marks unread rows — a quiet, repeatable signal instead of
  loud backgrounds. Unread count for a busy channel uses a grey capsule with white "128".
- **Trustworthy tab bar.** Bottom bar with 4 icon + label tabs (Чаты, Контакты, Поиск,
  Настройки); the active tab has a darker pressed area and a top hairline/highlight; labels stay
  visible; it is navigation only. The bar uses the standard grey gradient, not custom colours.
- **Consistent spacing.** All rows share left/right gutters, avatar/time column alignment, and
  line heights; section dividers always start at the text column, not at the screen edge.

**Port it as:** `PageStackWindow` → `Page` (no toolbar on the list; header drawn in the accent
colour or via the platform header) + `ListView` with a 2-line delegate; text uses `elide:
Text.ElideRight`; badges are small rounded `Rectangle`s with `radius: height/2`; the bottom tab
bar is its own component; avatar colours come from a fixed per-chat palette.

## 2. DO — detail view with mixed content (`do-chat-view.png`, a conversation)

- **Header respects the content.** Left: a rounded "Чаты" back capsule (the N9 back/up
  affordance); centre: contact name **Light 32** with a small accent "в сети" (online) status
  underneath; right: the contact's violet squircle avatar. Back is left, context in the middle,
  identity on the right.
- **Bubbles carry the accent consistently.** Incoming bubbles are white with dark text, rounded
  with a small left tail; outgoing bubbles are accent cyan-blue with white text and a right tail.
  Long text wraps with comfortable padding; bubbles never span the full width for no reason.
- **Rich content stays inside the bubble grammar.** Photo message with rounded corners and a
  small dark translucent time pill overlaying the bottom-right; a reaction pill (❤️ 1) in accent
  sits under the photo; a reply block shows a vertical accent bar with "Вы" in accent and the
  quoted text grey; voice message is an accent bubble with play triangle, waveform bars,
  duration and time + double-check ticks; timestamps sit bottom-right inside every bubble with
  tick states.
- **Composer is one clean row.** Grey bottom bar with a white capsule text field ("Сообщение" as
  light grey hint), paperclip attachment icon inside the right end of the field, mic icon
  outside the field on the right. No extra buttons, no tiny ad-hoc squares, no gradients.
- **Light theme with one accent** — the same cyan as the chat list. Background is light grey,
  not tinted.

**Port it as:** `ListView` of message delegates anchored left/right; bubble = `Rectangle` with
`radius: 18` and a small tail item; time/ticks a `Row`; composer = white `TextField` capsule plus
two `ToolIcon`s; the screen is a pushed `Page` so the swipe and Back behave normally.

## 3. DON'T — crowded input bar / gradient pill (`dont-crowded-compose-bar.png`)

A real N9 photo of a dark-theme port (a chat app). What is wrong:

- **A giant full-width gradient capsule "Offline · Retry"** sits like a banner-button above the
  input bar. It reads as a primary action, is the widest element on screen, and has no obvious
  dismissal. Offline state is not a headline CTA.
- **Ad-hoc control row:** a tiny diamond-icon rounded-square button, a very wide bright-white
  input pill, and a "Send" button squeezed against the right edge — three unrelated shapes in
  one row, no spacing logic, tiny text.
- **A floating back-arrow square button** sits alone below the composer, duplicating navigation
  that should live in the toolbar / rely on the Swipe. There is no page toolbar at all.
- **No margins, no hierarchy, poor contrast.** Controls touch the screen edges and the status
  area; the bright white field glows against pure black; previous items use inconsistent
  images/emoji and odd timestamps ("You · 31 Dec 02:27").
- **Header truncates the contact name** to "A VERY LONG GROUP …" (a title) — title case lost.

**Fix:** standard `Page` with a `PageHeader` + `ToolBarLayout` (Back bottom-left, Menu bottom-right, or
the standard sheet header Cancel/Send). Input bar = 16 px side margins, full-width white capsule
`TextField` (hint text inside, paperclip inside the field, mic as one `ToolIcon` outside).
Offline/error = `InfoBanner` (dark rounded toast, one short line, information only — it cannot
carry an action) or an inline row with a Retry `Button` — never a stretched gradient button. Input focus shows the accent outline; Send is
enabled only when there is text.

## 4. DON'T — giant ALL-CAPS list titles

A dark list screenshot (a chat list) where:

- Row titles are set in **oversized bold all-caps** ("A VERY LONG GROUP CHAT TITLE",
  "Note to self"), wrapping onto two lines and dominating the row. It reads like a desktop
  headline list, not a Harmattan list.
- **No usable hierarchy:** every title competes; previews ("Sam: ok", "You: Photo") are
  tiny, low-contrast grey and get clipped at the bottom of the screen.
- **Inconsistent avatars:** a round emoji avatar with a small "M" badge for one row while the
  list otherwise implies letter avatars — shape and styling vary row to row.
- Times float mid-row ("00:22") without a caption alignment column.

**Fix:** title = `Label { font.pixelSize: 26; font.bold: true; elide: Text.ElideRight;
maximumLineCount: 1 }` in sentence case exactly as the item is named; preview = 22 Light grey,
one line with ellipsis; time + badge in a fixed right column. All avatars 64 px squircles from
one palette (letter, glyph or photo); presence dot overlay only. Never apply `font.capitalization:
Font.AllUppercase` to list titles and never use 32 px+ in list rows.

## 5. DON'T — tinted background, "Refresh" pill in header, round letter avatar

A light-theme screenshot of the top of a list (a chat list):

- **Whole surface is tinted pink/lavender** instead of the cool light-grey "blanco" canvas — the
  app looks like it's on the wrong theme.
- **"Refresh" is a big white rounded pill button in the top-right of the page header.** On N9,
  refresh belongs in the **view header pane spinner** (special pane spinner), a pull-down, or
  the Action Menu — not as a permanent headline button; the header title "Chats" also reads
  thin grey, lower-contrast than the button.
- **Search field** is a plain white capsule that visually merges with the tinted background.
- **Round uploader avatar "H"** (circle) contradicts the squircle shape language; the row title
  is ALL CAPS truncated as "A VERY LONG GROUP CHA..." with mixed casing; "31 Dec" sits awkwardly.

**Fix:** use the theme background colour from `com.nokia.meego 2.0`, never a custom pastel;
title = header Light 32 dark text; search = white capsule with grey hint; refresh = small
`BusyIndicator` in the view header while syncing or a Menu action; avatars = squircles; titles in
natural case with title case only for UI labels.

## 6. DON'T — clipped "Verify" buttons and a giant white textarea

A dark "encrypted chats" setup screen:

- Fragmentary lower-case sentence "encrypted chats." at the top (content clipped mid-sentence).
- "Recovery key" label then a **huge white rounded textarea** ("Paste it here" in tiny grey at
  its top-left) that looks like a blank slab — placeholder contrast and padding are off.
- **Two "Verify" buttons side by side, the right one a purple gradient pill clipped by the right
  edge of the display** ("Ve…"). The left one is a plain white text button. Two different
  button languages for the same action, one of them unreachable.
- No sheet/page header, no Cancel/Save, no margins.

**Fix:** use a proper `Page`/sheet header; a single-line field (or a text area that is only as
tall as needed with 16 px internal padding and a visible border); buttons in one consistent
style inside 16 px margins — secondary = outlined/dark capsule, primary = accent-filled capsule
(`Verify` only); never let a control extend beyond the screen; wrap the form in a `Flickable` so
the keyboard never covers the action.

## 7. DON'T — cramped settings and an oversized slider thumb

A dark settings screenshot:

- **"Largest picture to open" title is glued directly under the previous subtitle** "Off. Tap a
  picture to open it." — zero vertical rhythm between groups; text starts at the very edge.
- **"1 MB" sits as a floating standalone line** above a slider whose knob is a huge white
  rounded-square (~30 px+) on a thin blue track, plus a wide grey track — looks like an Android
  widget, not the N9 `Slider`.
- **A long explanatory paragraph** ("Pictures aren't saved on the phone. Closing a picture frees
  its memory.") is set at label weight and wraps tight under the slider, low-contrast grey on
  black.
- No group headers/dividers, no 16 px side margins.

**Fix:** one row = title (Bold 24/26) + short subtitle (Light 22 grey) + control right-aligned or
a full-width row below with 16 px gutters; **12–16 px gap between rows**, group dividers; use the
stock `Slider`/`Switch` (no custom giant knobs); move long explanations into a secondary grey
paragraph after the control or a Help sheet; keep the dark theme's secondary text legible.

## 8. DON'T — colliding settings rows and a floating chevron

Another dark settings crop:

- "Sync now" title, "00:15" timestamp on the next line, then **"Sync method" title immediately
  touching the previous block**; its subtitle "Automatic. Try Classic if chats are missing."
  wraps under a **">" chevron floating far right, vertically unaligned**.
- **"Background sync" title collides with the previous subtitle's second line**, and its own
  subtitle "Off. New messages arrive while the app is …" is cut off at the screen bottom.
- Everything is bold white on black with little differentiation between titles, values and
  descriptions; no dividers.

**Fix:** standard settings row template: fixed row height (64/72 px) with 16 px gutters —
title + subtitle in a left `Column` (elided to one line each), optional value/time and the
chevron in a right-aligned vertical centre; 8–12 px between rows, dividers between groups;
`ListView`/`Flickable` so rows scroll instead of clipping; accent colour only for actionable
values, never for body text; a chevron sits with its row, not outside it.

---

## 9. Consolidated rules

### Do

1. Use the **theme** surfaces (blanco light grey / pure black inverted) + **one accent** per app,
   taken from the N9 highlight palette; repeat it on header, selection, badges, primary buttons,
   focus ring, progress.
2. Build screens from **standard chrome**: `PageStackWindow`/`Page`, `ToolBarLayout` (Back
   bottom-left, Menu bottom-right), 4–5 tab bar for navigation only, sheet header Cancel +
   verb.
3. Respect the **type scale** — rows: title Bold 26 / subtitle Light 22; header Light 32;
   group header Bold 18; body 24. Sentence case everywhere; one line + ellipsis for titles and
   previews (`elide: Text.ElideRight`).
4. Use **squircles** for avatars, thumbnails and badges; one avatar style across the list
   (letter/glyph/photo) with presence as a small overlay dot; badge capsules for unread counts.
5. Use **capsule buttons**: normal white gradient, selected/primary accent fill, negative red,
   disabled pale; fields are white rounded rectangles with a 2 px accent focus ring; stock
   `Switch`, `Slider`, `BusyIndicator`, `ProgressBar`.
6. Keep **16 px margins**, consistent row heights (64/80 px), 8–12 px between groups, dividers
   starting at the text column, and right columns (time, badge, chevron) aligned.
7. Handle **offline/error/loading** with the platform patterns: `InfoBanner` (dark toast, one
   line) for offline/retry, inline error under the field, pane spinner for refresh, launch image
   skeleton — never a giant banner-button.
8. Let long forms/settings **scroll** (`Flickable`/`ListView`) above the keyboard; keep actions
   inside margins and reachable; enable Send/Verify/Save only when the input is valid.
9. Mark rows with **quiet cues** (accent left bar for pinned/unread, small check for read,
   muted icon); keep rich content inside its item's container (in a conversation, the bubble:
   timestamps, ticks, reply quote bar, photo time pill, reactions, voice waveform).
10. Verify on a 480×854 screen: nothing touches the edges, nothing is clipped, the swipe still
    exits from all four edges, the keyboard leaves the action visible.

### Don't

1. No giant ALL-CAPS/bold headlines in list rows; no 32 px text in lists; no text touching
   screen edges; no tiny text.
2. No ad-hoc control rows mixing unrelated shapes (tiny square icon button + wide white pill +
   cramped Send); no floating back squares; no gradient "banner buttons".
3. No pastel/tinted backgrounds, no arbitrary accent colours (e.g. purple pill in a blue app),
   no giant white slabs/inputs without padding.
4. No clipped controls or text (clipped "Verify", cut-off subtitles, "…" on primary content);
   no controls beyond 16 px margins.
5. No unaligned floats: a lone chevron far from its row, a time mid-row, a centred value
   without its label.
6. No custom oversized slider thumbs/switches or other Android/iOS widgets; no two different
   button styles for one action.
7. No "Refresh" button in the header; no persistent busy spinners; no offline state as a banner
   headline.
8. No colliding settings rows: a title must never sit on the previous subtitle; always scroll
   rather than clip.
9. No mixing avatar shapes (circles vs squircles) or emoji-as-avatar with letter avatars in one
   list.
10. No silent failures: every empty state gets a short centred hint (and an action if useful).

## 10. Quick QML fixes for the Don'ts

| Symptom | Fix in QML (`com.nokia.meego 2.0`) |
|---|---|
| Giant caps titles | `Label { font.pixelSize: 26; font.bold: true; maximumLineCount: 1; elide: Text.ElideRight; text: name }` (no `capitalization: Font.AllUppercase`) |
| Title touching subtitle / next row | explicit `Column { spacing: 4 }` for title+subtitle and `spacing: 12` between rows; wrap groups in a `Flickable`/`ListView` |
| Clipped button / text | put form in `Flickable`, use `anchors.left/right` + `margins: 16`, never fixed widths wider than 480; `maximumLineCount` + elide |
| Gradient "Offline · Retry" banner | `InfoBanner { text: qsTr("No connection"); visible: scale > 0 }` as a child of the `Page`, plus a Retry `Button` in the content if needed |
| White input in dark theme | `TextField { id: field; anchors { left: parent.left; right: parent.right; margins: 16 } }` — theme handles the capsule; hint via `placeholderText` |
| Refresh in header | pane `BusyIndicator { running: syncing; visible: running }` in the view header, or `MenuItem { text: qsTr("Refresh") }` in the Action Menu |
| Custom slider knob | use `Slider { width: parent.width - 32; minimumValue: 0; maximumValue: 100 }`, never style the handle |
| Wrong avatar shape | `Image` clipped to a squircle mask / `Rectangle { radius: 14 }` letter tile, 64 px, same for every row |
| Mixed button styles | positive: `Button` in the accent style / filled capsule; negative: outlined capsule; same arrangement in every sheet (`Cancel` left, verb right) |
