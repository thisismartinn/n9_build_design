# Typography, colour, spacing and visual system — N9 specifics

Sources: Nokia N9 UX Guidelines (Hardware, Visual Principles, Colour, Use of Text, Logos, Non-visual
Feedback) at <https://n9.mpw.sh/developers/ux/>; *Qt Components User Interface Guidelines* at
<https://n9.mpw.sh/developers/html/qt-components/qt-components-meego-interfaceguide.html>;
*Font sizes in different Harmattan releases* at
<https://n9.mpw.sh/developers/html/guide/html/Developer_Library_Best_practices_for_application_development_Font_sizes_in_different_Harmattan_releases.html>.

## Typography

**Typeface: Nokia Pure Text** (Light, Regular, Bold) — the system font, set by default on
`Label` and every stock component. Use it; don't bundle a font or switch fonts mid-app. If you
introduce a custom typeface for a strong brand reason, apply it consistently across the whole app
(a custom font is only available inside your app).

**Screen reality** (Hardware page): 3.9″ AMOLED, 854×480, 16M colours, very high pixel density —
a single pixel is almost invisible. Use **bigger fonts and UI elements than you would on
desktop**; a 1-pixel-thick horizontal line is not a good divider idea. **The default fonts on
the N9 are 24 px and 32 px.**

**Official type scale** (Qt Components UI Guidelines — all values in logical px):

| Role | Weight | Size |
|---|---|---|
| Header (view/page title) | Light | **32 px** |
| Default body text | Light | **24 px** |
| Small title | Bold | 24 px |
| Title (e.g. inside list items) | Bold | 26 px |
| Subtitle (e.g. inside list items) | Light | 22 px |
| Field label | Light | 22 px |
| Group header | Bold | 18 px |

Use the components' styles/constants where exposed rather than hard-coding sizes
(`HeaderFont`, `GroupHeaderFont`, `TitleFont`, `SmallTitleFont`, `FieldLabelFont`,
`SubtitleFont`, `BodyTextFont` in Qt 4-era docs; the Qt 5 port's theme carries the same values —
check the module). `Label` handles the default font.

**Line height (PR1.2+):** 24 px text → **32 px** line height; 32 px text → **42 px**. For wrapped
multi-line `Label`s set `lineHeightMode: Text.FixedHeight` with
`lineHeight: font.pixelSize * 1.3` (the documented estimate), since old/default line spacing
tightens non-Latin text. Example from Nokia docs:

```qml
Label {
    font.pixelSize: 24
    wrapMode: Text.WordWrap
    lineHeightMode: Text.FixedHeight
    lineHeight: font.pixelSize * 1.3
}
```

**Use of text rules**
- **Reserve 30–50 % extra space for language variants** in every text label/button. If text
  exceeds its box it is truncated with an ellipsis (`…`).
- **Don't put dots in labels that describe an active process** (write "Loading" / "Saving",
  not "Loading...") — dots mean truncation/more content here.
- **RTL languages mirror the whole UI**, including horizontal sliders and progress bars — use
  layouts/anchors, not left-only coordinates.
- Keep copy concise to avoid truncation; never rely on tiny fonts to fit more.

**Community reference constants** (from MeeTube's `resources/qml/js/UIConstants.js`, a shipped
Qt 4/5 N9 app — not official, but a useful sanity check): sizes `32, 28, 26, 24, 22, 20, 18, 16`;
icon sizes 32/48; button height 64; default margin 16; corner margin 22.

## Spacing and geometry (Qt Components UI Guidelines)

| Element | Spec |
|---|---|
| **Default margin** | **16 px** — pages always have a 16 px left/right margin; nested content inside bordered containers gets another 16 px to its parent |
| **Button spacing** (buttons stacked in a column) | **6 px** |
| **Header height** | **72 px portrait** · **46 px landscape** |
| Header top/bottom spacing | 20 px / 20 px portrait · 16 px / 14 px landscape |
| Text-input header (special case) | height **80 px**, 14 px top/bottom |
| **List item heights** | **64 px small** · **80 px default** · special cases >80 px |
| Inside list items | picture top margin **8 px**; padding between items in list **16 px**; padding between small items **8 px**; bottom margin **12 px** |
| Toolbar | up to **5 actions** incl. Back + Action Menu; Back left, Action Menu right |
| Tab bar | up to **5 navigation options** (only navigation; never actions); with a persistent Back button only **4 tabs** |
| Screen | 480×854 px portrait (480 px wide = 16 px margin = 3 % of width) |

Touch targets: list rows 64/80 px are the platform norm; never shrink tap areas below ~64 px.
Keep controls out of the outer swipe edges.

## Colour and theme

- **Each app owns one highlight colour.** Derive it from your brand's primary colour and apply
  it consistently across the UI for activity, progress and key positive actions (selection,
  active tab, sliders, links, primary buttons). **Never mix several highlight colours.**
  Consistency is what lets a colour identify the app in the launcher, Events feed and
  Open Applications card.
- **Colour variants:** Nokia's standard components come in a set of ready highlight colours; a
  full **custom style** (shape/treatment/background/custom typeface) is allowed but must then be
  applied **throughout the app** so it doesn't clash with Blanco mid-screen.
- **Light theme is default ("blanco")** — warm off-white surfaces, dark text. **Inverted theme
  saves power** on AMOLED; offer it in media/reader/night/power-saving contexts via
  `Binding { target: theme; property: "inverted"; value: … }`. Design both; never rely on
  colour alone (contrast, icons, labels).
- Use theme/component colours, not hard-coded hex. Reference values seen in community apps'
  `UIConstants.js` (light): foreground `#191919`, secondary `#a6a8ab`, background `#e0e1e2`,
  selection `#4591ff`, disabled `#b2b2b4`; inverted: foreground `#ffffff`, secondary `#8c8c8c`,
  background `#000000`. Treat as a starting point — the theme is authoritative.

## Visual principles (Nokia's list)

Simple, intuitive and delightful — the visual style should:
- **Reduce visual noise** — keep things as simple as possible;
- **Employ a clear, consistent style** throughout the app;
- **Personalise in smart and dynamic ways**, not just thematically;
- **Use familiar, approachable, friendly language**;
- **Deliver a luxurious feel** with beautiful graphics and rich motion;
- **Bring a smile** every time it's seen.

A resonant shape language helps: the squircle recurs in icons, avatars, notifications, magnifier
and loading indicators.

## Branding / logos

- A logo can be a unique visual anchor inside the app, whether you use standard components or a
  custom style — keep it subtle and consistent; don't let it fight the content or the highlight
  colour.
- App name: short, shown in launcher and Package Manager (`XSBC-Maemo-Display-Name`).

## Assets and density

- Design at **480×854 1×**; there is no @2x on the N9. Don't ship 1080p artwork.
- Use SVG (icons/line art), 9-slice bitmaps (frames/buttons), WebP/JPEG (photos), PNG-24 with
  alpha only where needed (icons). Keep imagery inside the 480 px width or deliberately
  full-bleed.
- No drop shadows/blur on moving or scrolling content (SGX530 cost); rely on flat layered
  surfaces and the theme's own shadows. See `components-and-patterns.md` performance recipes.
- Launch image: a content-free skeleton of the landing page, not a logo splash (rules in
  `patterns-and-copy.md`).
- Non-visual feedback: vibration/sound to confirm actions or alert when the screen is
  inactive (device may be in pocket/bag); adapt to app/device state; respect silent profile.

## Sources

- UX pages: `pages/Hardware.html`, `pages/Visual_Principles.html`, `pages/Colour.html`,
  `pages/Use_of_text.html`, `pages/Logos.html`, `pages/Non-visual_feedback.html` under
  <https://n9.mpw.sh/developers/ux/>
- Qt Components UI Guidelines: <https://n9.mpw.sh/developers/html/qt-components/qt-components-meego-interfaceguide.html>
- Font sizes in different Harmattan releases: <https://n9.mpw.sh/developers/html/guide/html/Developer_Library_Best_practices_for_application_development_Font_sizes_in_different_Harmattan_releases.html>
- Icons, launcher icon kit, CoreUI toolkit: `iconography.md`

## CoreUI Toolkit 1.6.0 (fonts + specs)

The **CoreUI Toolkit 1.6.0** download (<https://n9.mpw.sh/developers/ux/downloads/NokiaN9_CoreUI_Toolkit_1.6.zip>)
contains **NokiaPureTextV1.12/** with `NokiaPureText.ttf` (Regular), `NokiaPureTextBold.ttf`,
`NokiaPureTextLight.ttf` + release notes (Dalton Maag, 17 Mar 2011; TrueType-outline OpenType;
328-char standard set + Vietnamese; manually hinted), plus 8 Illustrator spec boards (tools/tabs,
list items, buttons/controls, headers/dividers, sheet, text input/editor, dialogs/menus, colour
story). Install the TTFs for mockups only — they are Nokia's, don't redistribute. See
`coreui-toolkit.md` for every board's contents and measured sizes (toolbar 72/56 px, sheet header
72/64 px, etc.).

---

# Typography & colour — full spec (Qt Components constants + usage)

Source: Nokia **Qt Components for MeeGo** `src/meego/UIConstants.js`,
`style/ToolButtonStyle.qml`, `style/TabButtonStyle.qml`, `style/ButtonStyle.qml` and docs
(`nemomobile/qt-components`, Nokia BSD-licensed; same family as the `com.nokia.meego 2.0`
components). These are the real constants behind the components; use them instead of inventing
numbers.

## 1. Font family & weights

- **Nokia Pure Text** — files `NokiaPureText.ttf` (Regular), `NokiaPureTextBold.ttf`,
  `NokiaPureTextLight.ttf` (v1.12, CoreUI zip). In Qt/QML the family is **`Nokia Pure Text`**
  with `font.weight: Font.Light / Font.Normal / Font.Bold` (the Light face is exposed via weight
  in the theme; never set a different `font.family`).
- On-device: system font, already installed; in mockups install the TTFs from the CoreUI zip.
- Fallback/custom: a brand display font is permitted only if applied consistently across the
  whole app (Nokia rule) — never mix two text families in one screen. Don't ship Nokia Pure TTFs
  in your package; don't relicense them.

## 2. The complete size ladder (`UIConstants.js`)

| Token | px | Typical use |
|---|---|---|
| `FONT_XLARGE` | 32 | page header / view title (Light), query-dialog title, empty-state headline |
| `FONT_LARGE` | 28 | sub-header / big numbers, large list emphasis |
| `FONT_SLARGE` | 26 | **list-item title (Bold)**, sheet/list section title |
| `FONT_DEFAULT` | 24 | **body text (Light)**, tab labels (Normal → Bold when selected), input text, sheet header title, dialog body |
| `FONT_LSMALL` | 22 | **list subtitle / preview (Light)**, field label (Light), **button labels (Bold)**, toolbar text buttons (Bold) |
| `FONT_SMALL` | 20 | timestamps, metadata, captions, inline helper text |
| `FONT_XSMALL` | 18 | group headers (Bold), minor meta, count bubbles |
| `FONT_XXSMALL` | 16 | smallest legal text: micro badges, dense counters — avoid for reading text |

Rules: pick sizes only from this ladder (16/18/20/22/24/26/28/32); **never below 16 px**; body
text is 24, not 14–16; bold is for titles/actions only; Light for body and headers.

## 3. Role matrix (what to use where)

| Element | Size / weight | Colour (light theme / inverted) |
|---|---|---|
| Page / view header title | 32 Light, 1 line, `elide` | primary text (theme foreground) |
| Group / section header | 18 Bold (sometimes grey) | secondary text |
| List title | 26 Bold, 1 line, `elide: Text.ElideRight` | primary |
| List subtitle / preview | 22 Light, 1–2 lines, elide on line 2 | secondary (`#a6a8ab` light / `#8c8c8c` dark) |
| List meta / time / caption | 18–20 Light | secondary; accent only for unread |
| Button label | 22 Bold, `Font.MixedCase` | per button style (dark on light, white on accent) |
| Toolbar text button | 22 Bold | theme |
| Tab label | 24 Normal; **Bold when checked** | theme; selected emphasised |
| Text field text | 24 (theme text font) | primary; hint = secondary |
| Field label / placeholder | 22 Light | secondary |
| Dialog title (Query) | 32 Light, centred | primary (white on dark overlay) |
| Dialog body | 24 Light, centred, wraps | secondary/primary |
| Sheet button | 22 Bold | Cancel = neutral capsule, verb = accent |
| Empty-state headline | 32–40 Light, 2–3 lines centred | primary/secondary on dark empty state |
| Helper / error / footnote | 18–20 Light | secondary; error = red/orange |

## 4. Line height, wrapping, elision, casing

- **Line heights (PR1.2+):** 24 px text → **32 px** line height; 32 px text → **42 px**. For
  wrapped multi-line labels set `lineHeightMode: Text.FixedHeight; lineHeight: font.pixelSize * 1.3`
  (24 × 1.3 ≈ 32, 32 × 1.3 ≈ 42).
- **Single-line titles/labels:** `maximumLineCount: 1; elide: Text.ElideRight`. Never wrap a
  header or list title over two lines (the "giant ALL-CAPS wrapped title" is the anti-example in
  `do-dont.md`).
- **Two-line list previews** (inbox style): `wrapMode: Text.Wrap` (or WordWrap),
  `maximumLineCount: 2`, `elide: Text.ElideRight` (on the 2nd line).
- **Truncation glyph:** `…` is added by Qt at the elide; **don't** put `...` in the string. In
  active-process labels ("Loading", "Saving") never use dots either — dots mean truncation/more.
- **Casing:** `Font.MixedCase` everywhere (button labels, tabs, titles). Use sentence case for
  copy and titles ("All chats", "Sync method"); **never** `Font.AllUppercase` (the long all-caps title
  screen in `do-dont.md`). Product names/acronyms stay as branded.
- **Alignment:** body text left; single-line list items left with right-aligned meta column;
  dialog/empty-state text centred; numbers in lists right-aligned.
- **Emphasis:** one Bold title + one Light subtitle per row; avoid bold inside bold; links use
  the accent colour, not underline by default.

## 5. Colour tokens (Qt Components `UIConstants.js`)

| Token | value | meaning |
|---|---|---|
| `COLOR_FOREGROUND` | `#191919` | primary text, light theme |
| `COLOR_SECONDARY_FOREGROUND` | `#a6a8ab` | subtitles, previews, meta (light) |
| `COLOR_BACKGROUND` | `#E0E1E2` | component canvas constant (surfaces in the UI read near-white/light grey in screenshots) |
| `COLOR_SELECT` | `#4591ff` | stock selection/selection highlight (apps use their own accent per the colour story) |
| `COLOR_DISABLED_FOREGROUND` | `#b2b2b4` | disabled text (light) |
| `COLOR_INVERTED_FOREGROUND` | `#ffffff` | primary text, inverted theme |
| `COLOR_INVERTED_SECONDARY_FOREGROUND` | `#8c8c8c` | secondary text, inverted |
| `COLOR_INVERTED_BACKGROUND` | `#000000` | inverted canvas |
| button tokens | fg `#000000` (light) / `#ffffff` (dark) / secondary `#8c8c8c` / disabled `#B2B2B4` / background `#000000` | component button styling |
| `OPACITY_DISABLED` | `0.5` | disabled controls |

- **Use the theme**, not raw hex, in QML (`com.nokia.meego 2.0` components already read these);
  the table is for custom items, mockups and checks.
- **Accent / highlight colour:** one per app from the N9 palette (blue, cyan, green, purple,
  magenta, orange, amber/red…), applied via the colour story (see `coreui-toolkit.md` H board):
  header/selected tabs, active controls, progress fill, selection ring, primary buttons, unread
  badges, links. Secondary text never uses the accent; error text uses red-orange, not the accent.
- Contrast: secondary text is lighter than it looks on a bright day — don't go paler than the
  tokens; never put dark-grey text on the saturated accent; on accent fill use white.

## 6. Localisation, RTL & accessibility

- **Reserve 30–50 % extra width/height** for translated strings in labels, buttons, tabs and
  headers; test with the longest language you support. Elision is the fallback, not the plan.
- Use `qsTr()` for every visible string (including `text` in `Label`/`Button`/`MenuItem`),
  `qsTr("... %1").arg(x)` for plurals; don't concatenate sentences from fragments.
- **RTL** mirrors layout, sliders and progress bars — use anchors, never assume "left = start".
- Keep tap targets ≥ 64 px; text at ≥ 16 px (body 24); don't rely on colour alone (pair unread
  with a count badge, online with a dot + label where needed).
- The platform keyboard handles input languages; don't build your own except field-specific
  input hints (numeric fields get the numpad automatically).

## 7. Typography Do / Don't (from the real screens in `do-dont.md`)

| Do | Don't |
|---|---|
| List title **26 Bold** sentence case, one line + `…`; preview **22 Light** grey, `…` | 32 px+ **ALL-CAPS** list titles wrapping to 2 lines, tiny previews |
| Header **32 Light**, one line, 16 px left; a compact trailing glyph/chip | giant grey header title + a white **Refresh pill** fighting it for attention |
| Body **24 Light**, line height 32 (×1.3), 16 px margins | long paragraph as bold 18 with tight leading and no margins |
| Field label 22 Light; hint secondary; value 24 primary | huge white textarea with a 16 px grey placeholder in the corner |
| Button label **22 Bold MixedCase**; tab label 24 Normal / Bold checked | two different button label styles for the same action, or 16 px "Send" squeezed at the edge |
| Emphasis by one bold role + colour token; one accent colour | writing in CAPS for emphasis, or red/green colouring of normal text |
| Test long strings, CJK/RTL and long numbers | assuming English widths; ellipsis on primary content like names |
