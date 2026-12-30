# CoreUI Toolkit 1.6.0 ("SEATTLE") — what's actually inside

Source: <https://n9.mpw.sh/developers/ux/downloads/NokiaN9_CoreUI_Toolkit_1.6.zip>
(~62 MB zip / ~69 MB unpacked). Downloaded, extracted and **every file opened and rendered** for
this note. It is the single best source for exact component geometry and states: eight Adobe
Illustrator master boards (each PDF-compatible, one huge artboard) plus the Nokia Pure Text font
family.

```
NokiaPureTextV1.12/
  NokiaPureText.ttf        (Regular)
  NokiaPureTextBold.ttf
  NokiaPureTextLight.ttf
  Release_notes_NokiaPure Text.txt
Seattle_CoreUI_Toolkit_1.6.0_A_tools_tabs.ai
Seattle_CoreUI_Toolkit_1.6.0_B_list_items.ai
Seattle_CoreUI_Toolkit_1.6.0_C_buttons_controls.ai
Seattle_CoreUI_Toolkit_1.6.0_D_headers_dividers.ai
Seattle_CoreUI_Toolkit_1.6.0_E_sheet.ai
Seattle_CoreUI_Toolkit_1.6.0_F_text_input_editor.ai
Seattle_CoreUI_Toolkit_1.6.0_G_dialogs_menus.ai
Seattle_CoreUI_Toolkit_1.6.0_H_colorstory_templates.ai
```

Boards are dated Oct 2010 – Jun 2011, labelled "SEATTLE — CORE UI TOOLKIT 1.6.0 <letter> — …",
"Depends on font: Nokia Pure Text v. 1.12". Most artboards show **LIGHT and DARK** variants side
by side, with a **magenta accent** used as the stand-in for "any app accent colour" (the H board
calls this the *colour story*). Artboard sizes range from ~6300×9000 to ~11100×14400 px at the
original scale; component frames are **480×854**.

The AI files are PDF-1.5 compatible: preview/render them without Illustrator (`sips`, `qlmanage`,
macOS PDFKit, `pdftoppm`, or any PDF viewer); edit in Adobe Illustrator (`File → Open`).
Install the TTFs for mockups (Release notes: v1.12, 17 Mar 2011, Dalton Maag; 328-char standard
set + Vietnamese; manually hinted; TrueType-outline OpenType; Light/Regular/Bold; OT family name
"Light" corrected to "Nokia Pure Text"). **Nokia copyright — don't redistribute the fonts or AI
files as your own.**

---

## A — Tools & Tabs  ("TOOLS & TABS – LIGHT / DARK", "TOOLS – CONTENT OVERLAY")

- Toolbar heights measured: **72 px** (icon tools) and **56 px** (compact / text-button tools and
  bottom content-overlay tools).
- Every action-count variant is drawn for both themes: Back only; View menu only; Back + view
  menu; View menu + 1 action; Back + 1 action; Back + view menu + 1/2/3 actions.
- "Tools & Text buttons": Back / view menu plus one or two **text buttons**; also a **text
  field** variant inside tools; "2 text buttons", "Label" states.
- **Tabs:** bottom icon+label tabs, text tabs, label-less icon tabs, 2 / 3 / 4 / 5 tabs, "5 tabs
  with disabled back"; **top tabs** (icons+label top, text tabs top); "Text tabs + one action
  (left)", "icon tabs + one action (right)". Shows **down states** and **disabled states** for
  both. Note in board: text tabs marked "not currently supported by MeeGo Core".
- Bottom **content overlay**: 56 px translucent/dark strip over media for tools (Back/menu/text
  buttons), plus floating-element variants (pill buttons) and disabled/down states.

## B — List Items  ("LIST ITEMS", "BODY TEXT", "SCROLLING & PAGING", "AVATARS", "COUNT BUBBLE")

- Light + dark columns. **Basic list items** (1 line, title + subtitle, title + subtitle + 2 lines
  of body text); **+ thumbnail/icon** (leading or trailing, grey squircle thumbnails);
  **+ additional elements** (16 px margins annotated, timestamps "12:35", unread dot/count,
  section letter, count bubbles, action chevrons); **framed list items** (single items and
  multi-item groups in rounded white cards); **core state examples** (selected row = full accent
  bar with white text; pressed/down = grey).
- **Inbox style** examples (mail rows: sender bold, subject, preview, time, count bubble), light
  and dark.
- **Body text:** default paragraphs, framed examples (rounded cards), hyperlink examples (accent
  blue links) in light/dark.
- **Scrolling & paging:** transient scroll bar (right, high), page indicators (dots), fast-scroll
  indicator (letter "A" magnifier + "2 weeks ago" date bubble).
- **Avatars:** 64 px and 80 px circular avatars with presence badges.
- **Count bubble:** list item 12 px, 24 px, and mCompleter 32 px styles.

## C — Buttons and Controls  ("BUTTONS", "CONTROLS", "SLIDERS, PROGRESS BARS & SPINNERS")

- **Button sizes & distribution:** 1 / 2 / 3 / 4 buttons per row in full and half widths, stacked
  "Normal" (light) and dark variants.
- **States:** Normal / Pressed / Disabled / Selected / Selected Disabled; **Negative** button
  states (red family: normal, pressed, disabled — destructive/negative actions); **Accent colour**
  button states (accent family). Board notes: *"background becomes foreground 10%"*, *"line 25%"*
  (styling rules for disabled/dimmed variants).
- **Split buttons** sizes & distribution; active-state example matrices; "Additional button
  types" (label-sized).
- **Controls:** Check box, Radio button, Switch — light + dark, states Normal, Pressed, Selected,
  Normal disabled, Active disabled; magenta accent markers show the colour-story parts
  (active/selected fill).
- **Sliders, Progress bars & Spinners:** progress bar (waiting hatch / known duration fill, light
  + dark), progress bar in launcher, slider (+ actions: minus/plus labels "04"), seeker with time
  labels "2:56 – 3:35", spinner ("Connecting", light + dark), **sizes 24×24, 32×32, 96×96**;
  down-state and down-state+tooltip annotations.

## D — Headers and Dividers  ("HEADERS & DIVIDERS", "KEY VIEW HEADER TYPES")

- **Common spacers** (magenta markers) and heights **72 px / 64 px**.
- **Group header**, **view header (panning with content) + header-divider**, **item dividers** —
  light + dark.
- **Key view header types:** scrolling view header ("scrolls with the view content"), fixed view
  header ("remains anchored to the top"), header + action, view filter/sort header, view header
  with icon, 2-line wrapping header ("long group header that can become very very long!!").
- **A. Dark examples**, **B. Accent colour examples** (header strip takes the accent colour) +
  **accent colour variants** chart: 5 hue columns × 5–6 shades each (green, blue, purple,
  orange, yellow — light→dark rows).
- **C. Content overlay style** examples (header over a photo), **D. 2-line wrapping**,
  **E. example with icon**.
- **Search & filtering:** Search/Filter scrolling with view, Search/Filter persistent,
  Search/Filter summoned with keyboard.

## E — Sheet  ("SHEET HEADERS")

- **Sheet headers – Normal / Inverted / Content overlay**, each with:
  - **1 action** (Done) showing the status bar — header **72 px**;
  - **2 actions** (Cancel + Send / Cancel + Save) showing the status bar — 72 px / **64 px**;
  - "Example covering the status bar" (full-height sheet).
- Buttons are text capsules: negative/neutral left (`Cancel`), accent filled right (`Send`,
  `Save`, `Done`).
- **Loading — generic sheet** (spinner shown) and **Loading — Web view** (progress bar shown).

## F — Text Input & Editor  ("TEXT FIELDS", "EDITOR (& Composer)")

- **Text fields core states** (light + dark): Normal, Active (accent outline + cursor), Text
  hint, Error highlight (red outline).
- **Additional elements:** text-field title #1, text hint, character pop-up (CAPS/lowercase),
  accent pop-up, count bubble, text truncation min/max size, "default left margin for pointer",
  pressed states, **language change indicator overlay** (e.g. "Ukranian"), **text-input
  magnifier**, **mCompleter** suggestions (8 px spacing, count bubbles), **error correction
  pop-up**; annotations 16 px / 8 px.
- **Virtual keyboard:** upper/lowercase, pressed states (accent highlight), accent pop-up,
  language overlay, bottom-right accent action key (Next / Done / Send).
- **Editor (& Composer):** Event editor collapsed / expanded (Cancel + Add, fields What/When/
  Duration/Where, "Add a note", Who/Repeat/Reminder/Attachments), Contact editor collapsed /
  expanded (Cancel + Save, Change photo, First/Last/Mobile/Other/Home/Work fields).

## G — Dialogs and Menus  ("DIALOGS", "QUERY DIALOGS", "ACTION MENU / OBJECT MENU", "SYSTEM BANNERS")

- **Query dialogs:** with **1 action** ("Continue"), **2 actions** ("Register now" /
  "Remind me later"), **3 actions** ("Register now" / "Remind me later" / "No thanks"). Variants:
  text only; text + additional string; icon + query text; icon + quote text + additional string.
  Board rules: 1–3 actions; **button groupings positive top, negative bottom**; always show a
  title; optional extra string/icon; **menu always uses the dark overlay treatment**.
- **Generic Dialog** ("Call Briana" with Mobile/Home/Work rows + ×) and **Generic Selection
  Dialog** (Calendar / Personal / Exchange list) — dark overlay, light + landscape variants.
- **Action Menu / Object Menu:** view menu with 4 items and max-height example — white card
  sheet over dimmed app (portrait) / side sheet (landscape).
- **System banners:** light and dark, 1–3 lines, optional icon, full-width bar under status bar.

## H — Color Story and Templates  ("COLORSTORY", "APP TEMPLATE", "DEFAULT BACKGROUND")

- **COLORSTORY** board marks every region affected by the app accent colour (shown in magenta):
  normal / negative / accent-colour button states, active-state examples, controls
  (checkbox/radio/switch), progress bar, slider, slider+actions, seeker, count bubble, list items
  (selected rows, bubbles), sheet headers, view headers, core-state examples. This is the
  definitive "what changes with my highlight colour" map.
- **APP TEMPLATE 480×854** — basic view + toolbar, light and dark.
- **DEFAULT BACKGROUND** — light canvas and dark canvas swatches (480×854 frames).
- Bottom rows repeat sheets headers, view headers and core states in the same magenta stand-in.

---

## How to use the toolkit (practical)

1. **Fonts:** install `NokiaPureText*.ttf` locally to mock up in Figma/Illustrator/Photoshop;
   on-device the same family is the system font (don't bundle/redis­tribute).
2. **Specs:** open the AI board for the component you are building and copy the exact geometry,
   state colours and spacing — treat it as the pixel source of truth for QML (`com.nokia.meego 2.0`
   already implements most of it; use the boards to verify sizes: toolbar 72/56 px, sheet header
   72/64 px, list rows 64/80 px, 16 px margins).
3. **Colour story:** choose one accent, apply it only to the elements the H board highlights
   (selection, primary buttons, active controls, progress, header accents), in light and dark
   variants.
4. **Previews without Illustrator:** the AI files render as PDFs (macOS `qlmanage -t`, Preview,
   PDFKit, `pdftoppm`); all eight boards are ~2400 px wide previews if you need a quick look.
5. **Attribution:** all artwork and fonts © Nokia 2011 (fonts by Dalton Maag) — design reference
   only; do not redistribute as your own assets.
