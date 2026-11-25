# Clipboard history

Super+V opens a searchable clipboard history in the existing GTK status-bar card
system. Match its live appearance colors, typography, spacing, border and placement
above the taskbar on the pointer’s monitor. The application launcher and
PCManFM-Qt’s right-click context menus, including the desktop background, both
contain **Clipboard History** and open the same card.

- Capture text copied during the desktop session, newest first, without an entry
  or text-size retention limit. Ignore empty copies and images. Consecutive or
  recent duplicate copies are deduplicated.
- Choose an entry to copy its complete original text, including whitespace and
  trailing newlines. Paste normally in the destination application.
- Escape or clicking outside cancels without changing the clipboard.
- Show **History is empty** when there are no entries and **No matching copies**
  for a search without results. Support mouse selection, Enter to copy and arrow
  keys to navigate. Keep the list scrollable; load matching previews in batches
  of 100 with **Show more copies** to reach older entries without a search. Show
  the visible and matching counts. Stored history remains unlimited.
- Offer **Clear history…**, followed by an explicit confirmation. Clearing removes
  saved history, leaving the current clipboard unchanged.
- Keep history in the user’s private
  `$XDG_RUNTIME_DIR/labwc-clipboard/cliphist/` directory. History resets on reboot
  and may also reset after a full logout when the user runtime directory is
  removed. Restarting the watcher or reloading Labwc preserves it.
  Copied passwords can be saved too: sensitive-content detection is not reliable
  with the installed Wayland clipboard tools. Clear history after copying secrets.
- Use Debian’s `cliphist`, existing `wl-clipboard`, Python 3, GTK 3 and GtkLayerShell. Run one
  watcher as a user systemd service. Labwc autostart restarts it to refresh the
  session connection. Restart on failure; repeated starts must not create
  duplicate watchers.

Build from the existing desktop snapshot, record this specification’s exact
commit in `desktop/BUILD-MANIFEST.json`, and preserve unrelated desktop settings.
Install only the changed files and new package; reload Labwc without logging out.

References: [cliphist](https://github.com/sentriz/cliphist),
[PCManFM-Qt custom actions](https://github.com/lxqt/pcmanfm-qt/wiki/custom_actions),
[folder menu integration](https://github.com/lxqt/libfm-qt/blob/2.1.0/src/foldermenu.cpp).
