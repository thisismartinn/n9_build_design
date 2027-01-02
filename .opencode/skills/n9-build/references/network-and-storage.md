# Networking and storage on a phone with a flaky link and slow flash

For any app that talks to a server or saves data. Lessons from building an app with Qt 5.15 on
Harmattan. Checked 1 Jan 2027. Evidence levels are defined in `testing-without-a-phone.md`.

## 1. Qt sends a POST or PUT again by itself when the connection drops

- **Symptom:** the server receives an upload or other non-idempotent request twice (or more) although
  the app retries nothing; duplicate files; upload progress jumps back to 0 and a stall timer can fire
  on a moving transfer.
- **Cause:** `QNetworkAccessManager` re-sends a request when the connection closes before an answer,
  by rewinding the body device. Observed with Qt 5.15.19 and a server that reads the whole body and
  closes:

| Body passed to `post()` | Requests received | Reply error |
|---|---|---|
| `QByteArray` | 2 | `RemoteHostClosedError` |
| `QBuffer` | 2 | same |
| `QBuffer` subclass with `reset()` returning false | 2 (Qt treats `QBuffer` specially and never calls it) | same |
| `QFile` | 2 | same |
| `QFile` subclass with `reset()` returning false | **1** | `ContentReSendError` (205) |
| plain `QIODevice` subclass (not `QBuffer`) with `reset()` returning false | **1** | `ContentReSendError` |

- **Fix:** for anything that must not happen twice, pass a device that refuses to rewind. Use client
  transaction ids where the API has them. Classify `ContentReSendError` as "offline" and apply your
  own retry policy.

```cpp
class SendOnceFile : public QFile {          // never a QBuffer subclass
public:
    using QFile::QFile;
    bool reset() override { return false; }
};
auto *f = new SendOnceFile(path);
f->open(QIODevice::ReadOnly);
req.setHeader(QNetworkRequest::ContentLengthHeader, f->size());
QNetworkReply *r = nam.post(req, f);
f->setParent(r);
```

  A `QByteArray` overload of `post()` / `put()` is not protected.
- **Catch it:** a local `QTcpServer` that reads the body, closes, and counts requests. Use a fresh
  `QNetworkAccessManager` per case: the automatic retry budget belongs to the connection, so a shared
  one makes later cases look safe.
- **Evidence:** reproduced under qemu with the ARM Qt libraries.

## 2. What may fail for good, what stays queued

- **Symptom:** queued changes or uploads (for example unsent messages) fail permanently after a tunnel
  or Wi-Fi change; or retry for ever
  against a server or proxy that refuses the body size.
- **Cause:** outages, 429 and 5xx are not the user's error. A server or proxy that answers 413 and
  hangs up without reading the body is seen by Qt as status 0, the same as a lost connection.
- **Fix:**
  - Keep items queued for offline, DNS, timeout, TLS, 5xx and 429 (honour `retry_after`), with a
    backoff capped near 60 s and a timer of its own that does not depend on a sync loop.
  - Fail at once only on real refusals.
  - For uploads with status 0, count attempts only while a cheap endpoint of the same server still
    answers (3 worked), then offer Retry.
  - No total timeout on uploads: an idle timeout restarted by upload progress.
  - Repeat failed start-up probes; drop cached server answers after resume or lost contact.

```cpp
req.setTransferTimeout(0);                    // no total timeout
idle.setSingleShot(true); idle.start(idleMs);
QObject::connect(reply, &QNetworkReply::uploadProgress, reply, [&](qint64 sent, qint64) {
    if (sent > last) { last = sent; idle.start(); }
});
QObject::connect(&idle, &QTimer::timeout, reply, &QNetworkReply::abort);
QObject::connect(reply, &QNetworkReply::finished, &idle, &QTimer::stop);
```

- **Evidence:** host only, against a local server.

## 3. Bound sync responses, and check a new server feature against a second count

- **Symptom:** on the phone a list screen showed a handful of items out of hundreds; the full classic
  first sync then took about 20 s with nothing to show.
- **Cause:** a server's newer, lighter list endpoint listed only a few items while the older one
  listed all. A large account also makes a large first response.
- **Fix:**
  - Compare a new endpoint's result with an independent count and fall back automatically
    (remember the choice).
  - Cap the response size (16 MiB was used). If it is over, ask again with the **same** token and half
    the per-item limit (for example entries per conversation); never skip the token.
  - Ask for little on the first sync (5 entries per item, 25 later), use server filters and load
    sub-records lazily, give the first request no long poll and a long transfer timeout, and show
    real progress.

```cpp
if (bytes > kMaxResponse && limit > 1) {
    limit /= 2;            // same paging token, nothing skipped
    retrySync();
    return;
}
```

- **Evidence:** the short list and the 20 s were seen on a real N9; the cap and halving are host only.

## 4. Do not rewrite a megabyte cache every few seconds

- **Symptom:** while updates kept arriving, a single JSON cache of about 1.1 MB (synthetic account,
  several hundred records) was serialised, written and synced on the main thread every 7 s:
  about 9 MB a minute, 550 MB per foreground hour.
- **Cause:** a short debounce on a single-file cache.
- **Fix:** delay by importance — 2 min after real changes, 5 min when only a sync token moved, 5 s
  while no token is on disk yet, 1 s when deleted content must leave the file, immediately on going to
  the background and on quit; write nothing for an unchanged response. Keep token and data in one
  atomic `QSaveFile`, so a kill only causes data to be fetched again. Cache each record's serialised
  form so only changed ones are rebuilt. Log size, serialise ms and write ms.

```cpp
void markDirty(int delayMs) {            // the earliest deadline wins
    if (!timer.isActive() || timer.remainingTime() > delayMs) timer.start(delayMs);
}
// when Qt.application.active turns false, and on aboutToQuit: save() now
```

- **Evidence:** bytes measured on a host; flash write time on the N9 was not measured.

## 5. Wi-Fi or mobile data? Qt cannot tell

- **Cause (inferred from source):** the runtime ships without the NetworkManager and ConnMan bearer
  plugins, and Qt 5.15's generic plugin skips WLAN interfaces and does not identify mobile data, so
  `QNetworkConfiguration::bearerType()` cannot be used for "only on Wi-Fi" choices.
- **Fix:** ask Harmattan's connection daemon, `com.nokia.icd2` on the **system** bus (object
  `/com/nokia/icd2`, same interface name): connect to the `state_sig` signal, then call `state_req`,
  whose reply is the number of signals that will answer (0 = not connected). A signal with eight
  arguments describes one connection: the fourth is the network type (Wi-Fi types begin with `WLAN`),
  the sixth the network id, the last the state (2 = connected). The header is `icd/dbus_api.h`.
- Treat anything unknown, including a failed call, as **not Wi-Fi**. Do not store or log network ids.
- **Evidence:** not verified on a phone, and neither is whether an installed app needs an Aegis
  credential for this call.

## 6. A user's wait is mostly round trips: do them before the tap

- **Symptom:** an action that needs several server answers in a row (look something up, fetch keys,
  upload, post) takes seconds on the phone, though each step is quick on the host.
- **Cause:** every request costs its own round trip over TLS. On one N9 small requests took roughly
  0.3-0.9 s each, and an upload of about 80 KB took 3 s. Emulation with a local server shows none of it.
- **Fix:** once the user has clearly started (is typing, has picked a file), do the steps that do not
  depend on the final input. Run the ones that can overlap a long transfer beside it. Keep it safe:
  - check again at the moment of the real action; the early result only saves work;
  - one preparation at a time, and have the action wait for a running one instead of repeating it;
  - throttle, and back off after a failure: typing must not become a request loop;
  - track what made it stale per object, not with one global counter, or unrelated traffic throws
    every preparation away;
  - give it a shorter timeout than the action it serves;
  - say in your docs if the early step already tells the server or other people something.
- **Measure first:** log how long each step took (§11 of `testing-without-a-phone.md`) and fix the
  steps that the phone's own numbers show.
- **Evidence:** the step timings are from a real N9. The effect of preparing early was tested on a
  host only.
