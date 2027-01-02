# N9 patterns, dialogues, feedback and copywriting

Sources: Nokia N9 UX Guidelines → Pattern Library (`Navigation_Structures`, `Backstack`,
`Deleting`, `Empty_States`, `Error_Handling`, `Fast_Scroll`, `Full_Screen`, `Launch_Image`,
`Multiple_Selection`, `Portrait_vs_Landscape`, `Saving_confirmation`, `Search_and_Filter`,
`Sheets`, `Text_Input`) and Core UI pages (`Dialogue_and_Menus`, `System_Banners`, `Spinners`,
`Tone_and_Language`, `Status_Bar`), mirrored at <https://n9.mpw.sh/developers/ux/>.

## 1. Navigation structures

Choose one and stay consistent:

| Model | Rules |
|---|---|
| **Tab bar** | Bottom (or top) bar with **up to 5 options**, only for **distinct, stable app modes/views**. Never put the Action Menu or actions ("New message") in the tab bar — use content buttons. Tabs are **sticky**: each tab remembers its last view, search state, login. Selected tab highlighted always; tapping the selected tab returns to that tab's top level. |
| **Drill-down** | Categories → content; Back appears as you go deeper. Layouts can be lists, grids or split views; categories and content items can coexist at a level — differentiate them visually if they behave differently (drill-down vs open detail). |
| **Tab bar + Back** | For deeper hierarchies needing persistent top-level access: **4 tabs + a dedicated persistent Back spot**. Back is shown **disabled/inactive at top level**, active deeper. **Back is historical within the selected tab**, never crosses tabs. |

**Backstack rules**
- The app's top-level page has **no Back button**; subsequent pages do.
- **Back always returns to the screen the user was just viewing** (history, not hierarchy).
- Returning to the top-level page **clears history** (Back resets/disables).
- With `PageStack`/`PageStackWindow`: `pageStack.push(page)` / `pageStack.pop()`; toolbar Back
  calls `pageStack.pop()`.

## 2. Dialogues and menus

| Type | Use for | Rules |
|---|---|---|
| **Query Dialogue** | Critical/time-sensitive question or confirmation | Always show the title; optional extra text/icon; **max 3 actions**; with ≥2 actions the buttons are **stacked vertically**, **primary action first**; must be dismissed by tapping a button. |
| **Generic Dialogue** | A set of simple actions/options for an object | Title row (1 line max) + **close (X) button**; content rows up to 2 lines; optional avatar/icon; single/multiple taps only — **no sliders, switches or progress** (use a Sheet); dismissed by tapping X or an action. |
| **Action Menu** | 2–5 actions **for the current view** | Lives as the **right-most toolbar item**; single column in both orientations; **2–5 options**, each starting with a verb, best **"verb + object" in 2–3 words** ("Add name", "Show email", "Delete items"); **one-click only** (no submenus; only an irreversible-delete confirmation may appear); never used for navigating to other app sections or hiding the app (Swipe does that). The menu is dismissible by tapping an action, the menu icon, or the space above it. One distinct Action Menu per view is fine. |
| **Object Menu** | Actions on a specific item | Triggered by **long-press** on the object. |
| **View filter** | Filtering the current content | Dialogue-like chooser of filter criteria. |
| **Sheet** | Complex / multi-step sub-task (compose mail, add contact, edit) | See below. |

**Order of options** (menus, dialogues, sheets): **positive options top / right, negative options
bottom / left.** Order: **primary actions** (Call, View, Play) → **secondary** (Send Message,
Set as Wallpaper) → **Share** (if relevant) → **negative** (Delete, Remove, Unsubscribe).

**Swipe behaviour:** swiping between apps works normally even with open dialogues/menus; when
returning to Open Applications the dialogue/menu is still shown in the app window.

### Sheets

- A **self-contained full-screen view that slides up from the bottom**; it may or may not cover
  the status bar; dismissed by sliding back down. **Never has a bottom toolbar.**
- **Top button bar with at least one text button** (no icons). Typically two: **Cancel** (negative)
  + the actual verb ("Next", "Send", "Connect") — **never "Back"** in a sheet. Buttons only
  active when valid.
- Never spawn more than one additional sheet (a second → reconsider; a third → redesign). A sheet
  may spawn a query dialogue (e.g. "Save as draft?").
- **Composers as sheets:** hide non-mandatory fields; enable the primary action only when
  required info is entered; focus first text field automatically **only for new items**, not
  edits; default close is slide-down, completing a composer can slide right into the new item.
- Default controls inside sheets (pickers, switches, combo-box dialogues) rather than custom
  widgets.

## 3. Saving and confirmation

- **Automatic (implicit) save:** for simple, easily reversible changes — settings, toggles,
  pickers, search filters. **No Save/Confirm button**; changes save when the user taps Back.
- **Manual (explicit) confirm:** for complex or irreversible flows — adding an account/contact,
  composing/sending mail, cropping/editing, sharing. Provide **Save/Confirm (verb) + Cancel**;
  there is no Back in this mode. The confirming action is **inactive until the user has edited
  something**; Cancel is always available. For time-consuming/irreversible loss (e.g. leaving
  a composed mail) offer a prompt such as **"Save as draft?"**.
- **Deleting:** irreversible deletes get a Query Dialogue confirmation; negative action goes
  bottom/left.

## 4. Empty states

- **First-time run (no data ever):** show educational content about what the app does and how to
  add content — plus the action that starts the flow.
- **User-cleared (user emptied the list):** simple, direct message **centred in the content
  area** ("No notes yet"), controls/toolbars stay visible and may be made inactive. Keep the
  tone warm (see §8).

## 5. Error handling

N9 doesn't supply error UI for apps — you own it. **Avoid the error by design if you can**;
otherwise pick one of three presentations:

| Presentation | When | Rules |
|---|---|---|
| **Inline message** | Form validation, wrong input | Show **immediately below the control/item** that caused it, **as soon as the user leaves the field** (or after tapping submit). Keep the primary action **disabled until basic validation passes**. Multiple problems → one summarising message. |
| **Information banner** (`InfoBanner`) | User should know but need not act | Auto-dismisses after a timeout; one short line. |
| **Dialogue** (`QueryDialog`) | User must notice and/or act to fix | Critical only. |

**Writing errors:** no engineering language; say **what happened** and **what to do next**; offer
a solution, not just the problem. Example from Nokia: "Memory full. Please delete some documents
and try again." (good) vs "Unable to save document. Try again." (unhelpful). Before showing an
error for an empty mandatory field, try restoring a previous value, filling it from a related
field, or a sensible default.

## 6. Launch image, loading and progress

**Launch image** (not a splash screen!): a **skeleton of the landing page** that gives instant
visual feedback while the real page loads.
- Timing targets from Nokia: image in memory in **<100 ms**; appear on screen with normal launch
  motion within **300 ms**; landing page visible in **≤400 ms**; landing page **crossfades in
  ≤250 ms**. Swipe/dialogues already work while it shows.
- Must **preserve the app's layout structure**, **remove all content**, remove **calls to action**,
  **no localisable strings**, toolbar buttons disabled, no tab icons/highlights, no elements
  that crossfade badly; avoid pure black/grey/white — keep iconic elements. JPEG for complex
  images, PNG for simple ones. Each deep-link entry point can have its own launch image; a
  state-saving app may replace it with the last-used state.
- Qt 5 reality: there is **no applauncherd boosting** for Qt 5 apps (boosters preload Qt 4);
  compile QML into the binary and keep the first page light — the launch image helps mask the
  rest.

**Spinners** (`BusyIndicator`) — four placements:
1. **Special pane** spinner — right side inside the **View Header** (refresh/scan);
2. **In-content** — inline on the right inside list items/text fields while that item loads;
3. **Modal loading** — centred over the loading content (whole view or query dialog);
4. **Sheet** spinner — inside a sheet's content.
**Progress bar** (`ProgressBar`) for determinable progress (downloads, transfers) — can live in
content, launcher or a sheet. Prefer a determinate bar whenever duration is known.

**The user's own action never turns into a placeholder.** Show what they sent or saved at once and keep
it on screen while the server's copy comes back. If the copy arrives in a form the app has to process
first (decrypt, parse, download), keep showing the local one, matched exactly to what was sent; do not
swap a readable row for "loading" or "unavailable" text.

**System banners** (popup right below the status bar, up to 3 lines + icon) are reserved for
device/system notifications (low battery etc.) — apps use `InfoBanner` instead.
**Status bar** indicators (battery, time; operator/network/notifications/transfers/internet/
Bluetooth/location/presence/silent/call/alarm when applicable) are system-owned; tapping it
opens Settings Shortcuts.

## 7. Lists, searching and text input

- **List items:** small 64 px, default 80 px; picture, title (bold 26), subtitle (light 22),
  count bubbles, framed single/multi items, avatars 64/80 px; drill-down or action rows.
- **Group headers and dividers:** group headers separate sections (alphabetical contacts);
  dividers separate list rows with complex content (inbox); simple lists don't need dividers.
- **Fast scroll** (long lists): show rail + handle on load/scroll, let them time out; touching
  the rail/right edge reveals the alphabet/chronological index and a magnifier whose item moves
  (not against the frame). (System `SectionScroller` where available in the component set.)
- **Search & filter:** two patterns — **Quick filter** (search field scrolls with the list, or
  is revealed by pulling down; filters the visible list) or **Search tab** (advanced: searches
  multiple sources/online). Never hide search behind a hamburger.
- **Text input:** virtual keyboard is uppercase by default (shift → lowercase), letters magnify on
  tap; **numeric fields trigger the numpad automatically**; keyboard appears on focus, opens in
  the current orientation and reflows on rotate; closes when tapping outside the field or
  "Done"; drag to select, long-press for magnifier, copy/paste appear on selection; word
  suggestions and misspelled-word highlighting; swiping the keyboard switches enabled languages
  with a 1-second caption. Focus first field only when creating new content.

## 8. Tone and language ("Nokia N9 speaks human")

1. **Human, not engineering.** Straightforward, conversational; avoid engineering terms, obscure
   acronyms and jargon; read copy aloud.
   - "Unable to open Gallery" → **"The Gallery won't open"**
   - "Verify settings" → **"Now check your settings"**
   - "Synchronise your calendar with the device" → **"Sync your calendar"**
2. **Get to the point.** Short, snappy, scannable — but not curt.
   - "Sending another file via Bluetooth is not possible until previously sent file has been transferred" → **"Can't send this file until the other one has been sent"**
   - Long unsubscribe legalese → **"Can't delete tips and offers. Try sending STOP to 12342 (you might be charged)"**
3. **Polite.** "Please"/"sorry" occasionally; ask questions instead of giving orders.
   - "Enter the characters you see in the image below. Characters are not case sensitive." → **"What letters and numbers can you see below?"**
   - "Unable to recover your password. Try again later" → **"Can't get your password. Please try later"**
   - "Calculation limit exceeded" → **"Sorry, that sum's too big"**
4. **Friendly but not overly.** Address the user as "you"; occasionally "we". Small warmth beats
   curtness: **"Add an address"** not "Add address"; **"No notes yet"** not "No notes". Avoid
   exclamations like "oops", "eek", "oh dear".
5. **Switched on.** Common tech words (email, Wi-Fi settings, Bluetooth, status updates,
   hotspots, roaming, RSS feeds) are fine; esoteric jargon (e.g. "SIM not provisioned MM#2") is
   not.

**Action-menu / button vocabulary:** "Add name" (not "Enter name"), "Show email" (not "Display
email"), "Delete contact", "Edit tags", "Import contacts"; sheet buttons one word where
possible: **Save / Cancel**, **Add / Cancel**, **Send / Cancel**, **Connect / Cancel**, **Done**.

## 9. Orientation, full screen and multitasking

- The framework rotates UI automatically; **default is portrait**. Games/immersive content may
  default to landscape. Rotating must not change the task or content; optimise/reshuffle assets
  subtly per orientation (e.g. Calendar view); check both orientations in both themes.
- Full screen is for immersive content (video, camera, games, reader); the status bar stays for
  everything else. Swipe still returns Home; in full screen, swipe works the same.
- **Deleting:** swipe-to-close (top, when enabled by user) or long-press in Open Applications;
  apps must not rely on a close button.

## 10. Localisation

- All UI strings through `qsTr()`; **reserve 30–50 % extra width** for translations; RTL mirrors
  the UI (sliders, progress, layout). The N9 ships many languages; use the platform keyboard
  languages rather than building your own.

## 11. Deleting objects

- **Confirmation prompt only when deletion causes major loss or can't be recovered.** If the
  action is harmless or easily recovered (e.g. deleting a clock alarm), **no prompt**. Deleting
  an image should prompt if there's no "deleted items" folder.
- **Always give follow-up feedback** after deletion so the user sees it worked:
  - from a list → the item is clearly removed from the updated list;
  - from inside an email/detail → return to the previous list with the object removed;
  - from a gallery → stay in the gallery, show the next picture.
- **Where the Delete action lives:**
  - **Object view + toolbar:** if there is no Action Menu, place Delete at the **far right** of
    the toolbar; if an Action Menu exists, place Delete **immediately to the left of the
    Action Menu**.
  - **Object view via Action Menu** (a Delete entry in the menu).
  - **Object / list / grid via Object Menu** (long-press the object or list item).
  - **List / grid via multiple-selection mode** (see §12).

## 12. Multiple selection

- Entered from the **Action Menu** through an action on multiple objects (e.g. "Delete multiple
  items", "Add to album").
- In multi-selection mode: a **View Header appears displaying the action name**; the **action
  button and a Cancel button live in the Toolbar**; the user **taps items to select** them
  (list or grid).
- Where available, a **"Select all" / "Deselect all" toggle sits in the View Header**.
- Pressing the toolbar action applies it and **returns to the original app view**; a
  confirmation dialogue may appear first where applicable.
- **Beware heavy actions** across many items (e.g. applying a filter to all photos). If the
  action takes long, show a **Modal Loading Spinner over the app view in multi-selection mode**,
  then return to the original view. Sometimes simply **not offering "Select all"** is the right
  design choice for expensive actions.

## 13. Full-screen content

- For immersive experiences (video, camera, games, slideshows, reading) a **Full Screen mode**
  is allowed: **fade out all controls** (title, status bar, extra controls).
- **Controls are a tap away:** the overlay is **not shown by default** and **times out after
  5 seconds**; tapping the screen shows controls again (show/hide toggle).
- Provide **application navigation where needed and a clear way to exit**.
- **Swipe to exit** remains available from any edge in normal full-screen content.
- **Games / complex gesture apps** may **disable Swipe during play** and re-enable it through an
  intermittent or **"paused" state**: provide a **persistent control** that enables Swipe (e.g.
  a pause button), and always give a **clear visual indication** that Swipe is available (graphic
  or informative transition).

## 14. Settings pages: information and wording

**Information must not look like a setting.** An explanation, a limit or a status set as a list row
looks tappable, and people tap it. Write it as dim, wrapped description text under the control or group
it explains: no row height, divider, chevron or press highlight.

```qml
Label {
    width: parent.width
    wrapMode: Text.Wrap
    textFormat: Text.PlainText
    font.pixelSize: 20
    color: "#8c8c8c"      // your theme's secondary text colour; check it in both themes
    text: qsTr("Changes apply the next time you open the app.")
}
```

**Say what it does for the person.** No internal words (cache, daemon, API, token, polling): write
"Keep screen on", "The display stays lit while this page is open. Uses more battery." rather than
"Disable display blanking". Do not claim more than the code does.

**A row's description shows the current value.** "Every 15 minutes", "Showing 20 recent items". Where
the title already says it all ("Pause alerts" beside a switch), leave the description out.

**One outcome, one page.** Settings that together decide one thing (what an alert shows, how often the
app looks for news, when it stays quiet) belong on one page under group headers, not split over two
pages with similar names.

**Subtitles fit two lines at 480 px, and test it.** Check every page in portrait with the real strings
and padded ones; a layout checker (`long-lists-and-text-input.md` §11) or screenshots at 480 × 854 will
find the cut one. Shorten the copy before shrinking the type.

**Evidence:** design rules; the checks were run on a host only.
