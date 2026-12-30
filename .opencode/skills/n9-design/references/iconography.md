# N9 Iconography — the actual specs

Sources: Nokia N9 UX Guidelines → *Icons* page, **NokiaN9_Icon_Guidelines.pdf** (1.6 MB),
**2011 MEEGO Launcher Icon Creation Kit** (inside `NokiaN9_Icon_Templates.zip`: the
`2011_MEEGO_LAUNCHER_ICON_CREATION_KIT_CS3` folder with `.ait/.psd` templates + creation-kit
PDF + `graphic style/meego_launcher_glyph_gradient.ai`), Nokia's *User Interface Guidelines*
for Qt Components. Downloads:
<https://n9.mpw.sh/developers/ux/downloads/NokiaN9_Icon_Guidelines.pdf> ·
<https://n9.mpw.sh/developers/ux/downloads/NokiaN9_Icon_Templates.zip> ·
<https://n9.mpw.sh/developers/ux/downloads/NokiaN9_CoreUI_Toolkit_1.6.zip>

## Three icon families

| Family | Where used | Spec |
|---|---|---|
| **Launcher icon** | App grid (4 columns), switcher, store | 80×80 px canvas (`<app>80.png`) |
| **In-app icon** | lists, content, pickers | 64×64 px bounding box (container 40×40) |
| **Toolbar icon** | bottom toolbar / view header actions | platform `iconId` set, monochrome |

Nokia's Icons page also states a general rule: **recommended minimum size for icons is 65×65 px**
(the templates handle exact pixel sizing — don't design below it).

## Launcher icon (80×80)

- **Bounding box / canvas: 80×80 px**, **icon shape (squircle): 78×78 px**, transparent
  background, saved as **PNG-24 with transparency**.
- Structure layers: **canvas → highlight → glyph**. One **light source**, one **focal zone**.
- **Focal zone: 54×54 px**, centred — put the glyph there. Elongated elements may exceed the
  focal zone by a few pixels, but stay inside the 78×78 shape.
- **Glyph:** white; optional **glyph gradient** (use the kit's `GLYPH GRADIENT` graphic style from
  `meego_launcher_glyph_gradient.ai`) plus a **drop shadow** (exact settings are shown in the
  creation-kit PDF). White glyph on a coloured background is the canonical look.
- **Background:** either a **precast** background from the kit or an **individual** background
  (photo/illustration/pattern) clipped by the kit's **squircle mask**. Make the background
  artwork **larger than 78×78 px** before masking so edges stay smooth (no flat/distorted edges).
- **Templates** (Adobe Illustrator `.ait` and Photoshop `.psd`):
  - `1_Meego_icon_template_PRECAST_background` — pick a background layer, place glyph on the
    `PLACE YOUR GLYPH HERE` layer, shadow + gradient applied automatically. Easiest, safest.
  - `2_Meego_icon_template_INDIVIDUAL_background` — own background under the `CLIPPING PATH
    (MASK)` / `MASK LAYER`, white glyph layer on top.
  - Photoshop: scale proportionally (Shift), glyph layer named `PLACE YOUR GRAPHIC HERE`; PNG
    export via “Save for Web & Devices” → PNG-24 + transparency.
- **Colour:** the launcher icon should carry the app's **highlight colour** — the same accent is
  repeated in the app's event-feed entries, open-app thumbnail and chrome so users recognise the
  app across Home views.
- **Shape language:** rounded-square / "squircle" (superellipse) — never iOS-style plain rounded
  rectangles, circles, or unclipped square art. The squircle echoes throughout Harmattan (contact
  avatars, lock-screen notifications, magnifier, loading).
- **Craft rules:** one clear idea per glyph; no text-heavy icons (the name is shown under it);
  avoid tiny details that vanish at 78 px; keep contrast between glyph and background; avoid
  purely dark/grey low-contrast art.

### Quick prototype icon with Pillow (placeholders only)

```python
from PIL import Image, ImageDraw, ImageFont
img = Image.new('RGBA', (80, 80), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
d.rounded_rectangle([2, 2, 77, 77], radius=14, fill=(0, 137, 150, 255))   # squircle-ish, 78 px box with AA margin
font = ImageFont.truetype('NokiaPureText-Bold.ttf', 30)                     # from the CoreUI Toolkit / device
text = 'N9'
b = d.textbbox((0, 0), text, font=font)
d.text(((80 - (b[2]-b[0])) / 2 - b[0], (80 - (b[3]-b[1])) / 2 - b[1]), text, font=font, fill=(255, 255, 255, 255))
img.save('app80.png')
```
For anything real, use the AI/PSD templates (squircle mask + highlight + glyph gradient/shadow).
Install target: `/usr/share/icons/hicolor/80x80/apps/<app>80.png`; `.desktop` `Icon=` points there.

## In-app icons (NokiaN9_Icon_Guidelines.pdf)

- **Bounding box: 64×64 px** · **squircle: 62×62 px** · **container: 40×40 px** — the pictogram
  must **never exceed the 40×40 container** · **inner box: 32×32 px** — construct the pictogram
  to sit perfectly on it, centred.
- **Strokes / strike-throughs:** 3 px (sometimes 4 px); **stroke ends fully circular**.
- **Strike-throughs:** 3 px thick, rotated **30°** from top-right to bottom-left.
- **Rotation:** primary objects rotated **30° (±)** where a dynamic angle is wanted.
- **Negative space:** minimum **2 px** between elements.
- **Rounded corners:** 2 px for regular outer shapes, 1 px for smaller objects, 4 px for
  irregular shapes.
- List-icon suggestions and an object-rotation/angle sheet are in the icon guidelines PDF.
- Render in one colour (themed white/dark); make sure they read in both light and inverted theme.

## Toolbar icons

- Use the **platform icon set** through `ToolIcon { iconId: "…" }` — e.g. `"toolbar-back"`,
  `"toolbar-view-menu"`. **Back is always the left-most item; Action Menu is always right-most.**
- Custom toolbar icons: monochrome, same visual weight/stroke thickness as the platform set,
  no colour, no photos, no detail below ~2 px. Up to **five actions** in the toolbar (including
  Back and Menu).
- Meltemi (`mt-components`) has its own `ToolBar`, `ToolIcon`, `BackIcon` set — keep one family
  per app.

## Review checklist for icons

- [ ] Launcher icon is 80×80 PNG-24 with transparency, squircle 78×78, glyph inside the 54×54
      focal zone, reads at small size, uses the app highlight colour.
- [ ] Used the kit's precast template or own background clipped by the squircle mask
      (artwork >78×78, no flat edges), white glyph + gradient/shadow per kit.
- [ ] In-app icons: 64×64 box, pictogram ≤40×40 container, on 32×32 inner box, 3 px strokes with
      round caps, 2 px negative space, 30° primary rotation, rounded corners 2/1/4 px.
- [ ] Toolbar uses platform `iconId`s where possible; Back bottom-left, Menu bottom-right;
      ≤5 actions; all icons monochrome and legible in light + inverted theme.
- [ ] No iOS/Android icon style, no text-heavy glyphs, no inconsistent icon family mix.
- [ ] Nokia template/artwork copyright notices preserved; don't redistribute Nokia artwork as
      your own.

---

## Addendum — verified visually from the PDF pages and icon kit (30 Dec 2026)

I rendered and viewed all **13 pages** of `NokiaN9_Icon_Guidelines.pdf` and the **19-page**
`2011_MEEGO_LAUNCHER_CREATION_KIT.pdf`, plus the PSD/AI templates. Confirmations and additions:

- The PDF is actually **three mini-guidelines** (June 2011): **"Launcher icons guidelines 1.1"**
  (green cover), **"In-App Icons"** (blue cover), **"Toolbar guidelines 1.1"** (magenta cover).
  Each says: "a gathering of thoughts and suggestions… guide and assist, not to tell and demand."
- **Launcher icon look (page 2–4):** squircle **78×78 in an 80×80 bounding box**, built from
  **Canvas → Highlight → Glyph**. The example (green phone icon) shows a **saturated vertical
  gradient** (lighter top → darker bottom), a soft inner **highlight** shape near the top, and a
  **white 3D glyph with a soft drop shadow** and gentle bevel. The "one light source" is from
  **above**; a light→dark value bar illustrates the vertical gradient. **Focal zone 54×54 px**
  (dashed green squares on examples). Example sheet (p4, 21 icons): green phone, blue message
  bubble, blue contact silhouette, blue "@", blue globe, purple flower, purple music note, purple
  play, pink music-store bag, white calendar "12" with orange top bar, white clock/check with
  orange hand, grey search lens, dark-grey gear, white camera lens, green compass "N", green car,
  blue shopping bag, orange RSS, orange list lines, white lined notes with paper-clip, yellow
  signature note. (Full app-set "Join us…" page in the kit PDF: Phone, Contacts, Search, Web,
  Maps, Drive, Ovi Music, Store, Messages, Mail, Calendar, Clock, Accounts, Nokia.com, User
  Guide, Settings, Camera, Gallery, Music, Video, Calculator, Documents, Feeds, Notes.)
- **Kit templates (inside the zip):**
  - `templates/1_…_PRECAST_background.psd` (80×80 canvas; composite shows the pre-made
    yellow-orange squircle 78×78) and `.ait` — layers include `PLACE YOUR GLYPH HERE`, precast
    background groups (blue/green/purple/orange-yellow/grey…), and guides
    `DO NOT EDIT: FOCAL ZONE`, `HIGHLIGHT`, `BOUNDING BOX (80×80)`.
  - `templates/2_…_INDIVIDUAL_background.psd` (80×80, transparent with the mask only) and `.ait` —
    layers: `PLACE YOUR BACKGROUND HERE`, `CLIPPING PATH (MASK)` (the squircle), `PLACE YOUR
    GLYPH HERE`; background artwork must be **larger than 78×78** before masking.
  - `graphic style/meego_launcher_glyph_gradient.ai` — loads the `GLYPH GRADIENT` visual style.
  - Shadow via Illustrator Drop Shadow / PSD `Gradient Overlay` layer effect (can be switched
    off). Export: **Save for Web & Devices → PNG-24 with transparency** (AI CS5 works; older AI
    → use the PSD template).
- **In-app icons (PDF p6–9):** bounding box **64×64**, squircle **62×62**, container **40×40**
  ("Pictograms NEVER exceed this"), inner box **32×32** ("ideally fit within"), **2 px negative
  space**, **rotation 30° (±)** for the primary object — secondary angled objects snap to
  whole-number angles (e.g. mountains / magnifier at **45°**); **rounded corners 2 px** (regular
  outer shapes), **1 px** (smaller objects), **4 px** (irregular shapes); **strokes 3 px**
  (PDF p6/p7 say 3, "sometimes 4"; the web diagram `creating_in_app_icon.png` showed 4 — prefer
  the PDF: 3 px rule, stroke ends **fully circular**), **strike-throughs 3 px thick**, rotated
  **30° from top-right to bottom-left**, with a **2 px shadow below**; **arrows = 4 px strokes**
  with fully rounded ends, outer shape snapped to the pixel grid (not the construction points).
  Pictograms are centred and built on the **pixel grid with whole-pixel measurements** (p9). The
  look: a **flat white pictogram** on a **soft grey squircle tile**, shown as a small 22–24 px
  list icon.
- **Toolbar icons (PDF p11–13):** **bounding box 40×40 px**, pictogram centred on the pixel grid,
  **negative space 2 px**, primary object rotation **30° (±)**, arrows **4 px strokes with fully
  rounded corners**, rounded corners **3 px** for regular shapes. Toolbar icons must exist for
  **dark and light backgrounds** in three states: **Normal, Selected, Dimmed** (white icons on
  dark, black icons on light, dimmed = grey). Style reference file named on the board:
  `meego-icons-master-doc.ai`; test your set by dropping it into a toolbar strip to check
  **visual balance** (example: back, undo, redo, compose, menu). Example sheet shows 20+ monochrome
  glyphs (contacts, share, paperclip, download, search, music note, folder, gear, grid, star,
  image, pencil, tag, edit, scissors, chat, delete, ×, +, …) each in 3 states on dark and light.
