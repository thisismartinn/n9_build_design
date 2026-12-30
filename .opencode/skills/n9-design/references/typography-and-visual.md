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
