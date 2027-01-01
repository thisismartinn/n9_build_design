# Reader layouts, account states and resume

Use this guide for lists with rich metadata, settings with multiple sources
and sign-in flows that open a browser. Adapt the examples to the task and
the space available in each orientation.

## Give the title room

When a tag or category disappears behind an ellipsis, check whether it
shares a narrow column with a thumbnail. Give the category and tags the
full row width before reducing the type size.

```text
Local news · Latest

Transport  [Service update]
Evening trains resume          ┌───────┐
after track repairs            │ image │
Alex ⋅ 2 hours ago             │       │
12 replies ⋅ 340 views         └───────┘
```

- Put the current destination and sort in the header. Keep technical source
  names in Settings unless the source affects what the user can safely do.
- Give the category and tags a full-width `Flow` above the thumbnail.
  Move a tag to the next line when needed. Cap a single long tag at the
  available width minus its padding and allow the text itself to wrap.
  Use `Text.PlainText` for user-supplied names, tags and titles.
- For a compact feed, try Nokia Pure 24 Bold for titles, 20 Bold for author and time,
  and 20 Regular for tags and counts. Keep the whole row tappable. Use the
  standard sizes in [Typography](typography-and-visual.md) for ordinary lists.
- At 480 px, two 16 px margins leave 448 px for tags. A 96 px thumbnail
  and 12 px gap leave 340 px for the title, byline and counts. Bind these
  widths to the actual parent. Reclaim the gap when there is no thumbnail.
  Size the row from the tag block plus the taller of the text and image,
  including spacing and padding. Let the detail view show the whole title.
- Preserve the meaning of numbers. Distinguish hidden or unavailable
  counts from a genuine “0 replies”. Try a long
  author, multiple tags, a single unbroken tag and six-digit counts together.

## One source, one set of controls

Use a **Source** row with the current value. Open a native `SelectionDialog`
and initialize its selection from the active source each time. Commit a
choice on acceptance. If setup or a privacy prompt is required, keep the
previous source active until that succeeds. Cancelling must leave the feed
and saved preference intact. Never silently send a failed request to a
different provider.

Keep the dialog outside the scrolling column. Apply
`visible: status !== DialogStatus.Closed` as described in
[QML pitfalls §7](qml-pitfalls.md#7-a-closed-or-never-opened-querydialog--selectiondialog-still-takes-taps).
Test the rows underneath the closed picker before and after opening it.

| Situation | What the user sees |
| --- | --- |
| First setup | Show “Set up account” or “Connect to server”. Collect only the fields this source needs. |
| Public browsing | “Browsing without an account” and available sign-in methods. Describe the device each method needs. |
| Saved credentials, no active session | “Restore saved sign-in”. Wait for verification before showing an account name. |
| Signed in | “Signed in as Alex” when verified, otherwise “Signed in”. Show Sign out and a separate row for connection settings. |
| Offline or another provider | Show that provider's instructions and controls. Hide unrelated account fields. |

Use immediate changes for simple preferences. A connected pair of fields
can use a separate editor with explicit confirmation and a way to cancel.
Separate **Sign out** from **Remove connection settings**. Clear private results
when the session ends. Keep reusable connection settings on sign-out.
If deleting saved credentials fails, say so and offer a retry.

## Show what happened after a paste

1. Show one approval step at a time. Explain which device opens the link.
   A loopback address returns to the device running the browser. With a QR
   code on another phone, the user may still need to transfer the complete
   return address privately even if the resulting page cannot load.
2. Mask the pasted value. Check the registered address, current attempt
   and required fields locally. Use specific feedback such as “This link
   belongs to a different sign-in. Use the latest QR code.” Keep the action
   disabled while the input is incomplete. Never echo a code in an error.
3. When the link matches, offer **Finish sign-in**. On submission clear
   the field, dismiss the keyboard, show “Verifying account” in view and
   prevent repeat submissions. Only the service can confirm the grant.
4. Keep success or a recoverable error visible. Offer a direct route to
   the personal feed. Treat saving the session as a separate choice.
   If the optional profile request fails or the old grant lacks permission,
   keep the working session. Discard late profile replies after sign-out.

## Verify on the phone

- Open an item, scroll, swipe away and tap the launcher twice.
  Expect one task at the same item and scroll offset. Repeat after rotating.
  A process killed by the OS is a separate cold-start case.
- Watch a minute roll over. Change Wi-Fi while the app is behind another
  window, return, and compare the clock and indicators with the system.
  Tap the bar to check that the system menu still opens.
- Keep `PageStackWindow` in charge of the status bar. In the examined Qt 5
  port the component reads a shared pixmap and uses XDamage notifications
  while active. If the image freezes, check focus and visibility transitions.
  Prefer event-driven updates. If testing a foreground refresh fallback,
  stop it in the background and measure its effect on battery life.
  Treat private component methods as version-specific implementation details.

## Evidence and limits

Reviewed 1 January 2027. A device photo showed clipped tags and metadata.
A separate device report described stale indicators. The cause of the
stale indicators and the effectiveness of a refresh fallback remain
unconfirmed. Desktop tests with simulated replies covered source switching
and profile labels. Verify touch handling, live authorization and system
updates on hardware.

The [Qt 5 Harmattan component patches](https://github.com/zsavajji/qt5-harmattan/tree/cbeeec95e36c8c156abdd002db2fc09df2e63cf0/patches/qt-components)
and the patched `mdeclarativestatusbar.cpp` in the SDK document how this
runtime receives status updates.
