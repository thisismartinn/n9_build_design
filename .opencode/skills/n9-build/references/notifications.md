# System notifications over D-Bus

**Seen on a real N9** (1 Jan 2027), with `dbus-send` typed in an SSH shell: a banner appeared, the
notification sound played, and the notification's action opened the camera. The person with the
phone reports that the gesture which runs the action is a **swipe**, not a tap. `su - user` was not
permitted there and was not needed.

| | |
|---|---|
| Bus | session bus; address from `/tmp/session_bus_address.user` |
| Service (used as the interface name too) | `com.meego.core.MNotificationManager` |
| Object path | `/notificationmanager` |
| Methods | `notificationUserId`, `addNotification`, `notificationIdList`, `removeNotification(uu)` |

`addNotification` takes, in order: `u` userId, `u` groupId, `s` eventType, `s` summary, `s` body,
`s` action, `s` imageURI, `u` count, `s` identifier.

These are the commands that were run on the phone, with texts and identifiers made neutral:

```sh
. /tmp/session_bus_address.user; export DBUS_SESSION_BUS_ADDRESS
N="--session --print-reply --dest=com.meego.core.MNotificationManager /notificationmanager com.meego.core.MNotificationManager"
NUID=$(dbus-send $N.notificationUserId | awk '/uint32/{print $2}'); echo "id: $NUID"
dbus-send $N.addNotification uint32:$NUID uint32:0 string:x-nokia.message.omb string:"Test" string:"Hello" string:"" string:"" uint32:1 string:example-test
dbus-send $N.addNotification uint32:$NUID uint32:0 string:x-nokia.message.omb string:"Tap me" string:"Should open the camera" string:"com.nokia.maemo.CameraService / com.nokia.maemo.meegotouch.CameraInterface showCamera" string:"" uint32:1 string:example-tap
```

Seen: banner, sound, and the action opened the camera on a swipe (not a tap, whatever the example
text says). The action string names a D-Bus call as service, path, interface and method. The event
type `x-nokia.message.omb` is the one that was used; its name says message, and no other type was
tried.

**Not run** (no result recorded; the arguments for `notificationIdList` and the order for
`removeNotification` are inferred):

```sh
dbus-send $N.notificationIdList uint32:$NUID
dbus-send $N.removeNotification uint32:$NUID uint32:<notificationId>
```

**Not tested:** sending from an app (including what an installed app may need under Aegis), what
the lock screen shows, and `updateNotification`. Keep an in-app banner or inbox until your app has
sent one on a phone. This is not the Qt 4 Notification/Events Feed API, which the Qt 5 runtime does
not ship (`api-map.md`).

## A sound of your own (inferred from source and packaging; not verified on a phone)

- An event type does not name a sound file. It is a file in
  `/usr/share/meegotouch/notifications/eventtypes/<type>.conf` whose `feedbackId=` picks a system
  feedback, for example:

```ini
iconId=/usr/share/icons/hicolor/80x80/apps/example80.png
feedbackId=chat
persistent=true
userRemovable=true
```

- For your own sound, package a **second type without `feedbackId`**, use it when the user has chosen
  your sound, and play the sound from the app after `addNotification` succeeds.
- You then have to respect the profile yourself: `com.nokia.profiled`, object `/com/nokia/profiled`,
  method `get_profile` on the session bus. Play only for a profile known to ring (`general` and
  `outdoors` were assumed to; `silent` and `meeting` not). If the call fails, fall back to the type with
  the system sound.
- The app must be running to play it. If it is about to exit, use the type with the system sound.
