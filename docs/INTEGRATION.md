# Optional Caelestia integration

The normal installation is independent. At start the launcher checks the running `caelestia` configuration for the drawers IPC target. It reads shell.json and watches the state scheme. On this Fedora installation the available calls are `drawers isOpen`, `drawers toggle`, `drawers list` and `notifs isDndEnabled`. These provide no stream of notification events or per-output drawer state. The notch does not scrape history, take over the D-Bus service or register shortcuts.

## Forwarding popups and drawer changes

This optional **untested** source adapter is for maintainers of a user-owned Caelestia checkout. The installer does not patch any files. Keep system-managed QML untouched. Use a separate checkout compatible with your installed plugins and retain the unmodified checkout for rollback.

1. Put `integrations/caelestia/NotchBridge.qml` beside `services/Notifs.qml` in that checkout.
2. Instantiate `NotchBridge { id: notchBridge }` inside the Notifs singleton.
3. In the notification server's existing handler, pass its popup decision through the bridge. For the older QML store, replace the expression `popup: root.shouldShowPopup(),` with `popup: notchBridge.forward(notif, root.shouldShowPopup()),`. For the native store at the referenced Caelestia commit, use the following handler.

```qml
onNotification: notif => store.add(notif, notchBridge.forward(notif, root.shouldShowPopup()))
```

4. Set `notifApps` in the notch config to an array of app-name substrings. Set `notifsTakeOver` to false for initial testing to keep corner popups. Run the notch in Caelestia mode. After a reload of the adapted host, check launcher and dashboard visibility and use a test notification from an allowed app. Undo the handler and component changes and remove the bridge file to revert.

The bridge uses a session-local Unix socket below XDG_RUNTIME_DIR, scoped to WAYLAND_DISPLAY. It forwards summary, body, image, icon, application name and urgency for allowed popups. It does not save the payload or put it in process arguments. Only use it within a trusted user session. It reconnects every ten seconds when disconnected. While disconnected or when all outputs are unavailable it preserves normal popups. A disconnect between sending and displaying can lose a takeover popup. Existing history remains with Caelestia. The adapter covers new notifications, with replacement behavior dependent on the host handler. It does not control the lock screen or existing widgets.

In standalone mode notification and drawer forwarding are unavailable. Caelestia's internal media tab selection, timer sidebar and shared bar material are unavailable across process boundaries. For the recording circle, the launcher uses the verified drawer query and toggle when available. Timer and stopwatch circles open a local adaptation of the Novae timer pane.

## Authentication

Novae's Polkit.qml registers a session agent and retries if another agent owns the session. Embedding its password UI would require managing authentication sessions here. The notch deliberately never registers an agent, receives a password or tells another agent to quit. Keep the desktop's established agent. The upstream showPolkit key is retained for compatibility and does not enable password prompts here.
