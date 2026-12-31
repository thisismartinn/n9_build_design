# A helper process behind a Qt 5 UI: toolchain, protocol, budgets, compute cost

For any app that keeps part of its work in a second process. Lessons from an app with a
crypto-heavy Go helper spoken to over stdin/stdout. Checked 1 Jan 2027. Rust toolchain details are
in `rust-on-harmattan.md`. Evidence levels are defined in `testing-without-a-phone.md`.

## 1. Go helpers run on the N9; pin Go 1.22.x (1.23 at most)

- **Symptom:** you need a library that exists only in Go; it is unclear which Go release still runs on
  the phone's kernel, and current modules quietly require a newer one.
- **Cause:** Harmattan runs Linux **2.6.32**. Go 1.23 is the last release that supports it; Go 1.24
  needs 3.2 ([1.23 notes](https://go.dev/doc/go1.23#linux),
  [1.24 notes](https://go.dev/doc/go1.24), read 1 Jan 2027). `qemu-user` cannot test this.
- **Fix:** build static, pin the toolchain, pin dependencies to tags whose `go.mod` fits it, and use
  pure-Go crypto to avoid cgo.

```sh
export GOTOOLCHAIN=go1.22.12 CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7
go build -trimpath -buildvcs=false -ldflags '-s -w' -o helper ./cmd/helper
file helper        # ELF 32-bit LSB executable, ARM ... statically linked
```

- **Catch it:** `file` must say statically linked. `readelf -A` prints nothing for a Go binary, so the
  ABI check used for Rust does not apply.
- **Evidence:** Go 1.22.12 programs built this way have run on a real N9 (again on 1 Jan 2027,
  kernel 2.6.32.54). 1.23 should work by the release notes; not tried on a phone.

## 2. Let Qt do all the HTTPS; give the helper no network

- **Symptom:** a helper with its own TLS needs a CA bundle, certificate checks, proxy and offline
  handling, and widens the trusted surface around the keys it holds.
- **Cause:** Qt 5 on Harmattan already has OpenSSL 3.5 and current roots; a second stack duplicates it.
- **Fix:** Qt starts the helper with `QProcess`; one JSON object per line each way. The helper asks for
  HTTP and Qt performs it with `QNetworkAccessManager`.

```
helper->app  {"id":"e1","method":"http.request","params":{"method":"POST","url":"https://host/path","headers":{},"body":"{}"}}
app->helper  {"id":"e1","result":{"status":200,"headers":{},"body":"{}"}}
app->helper  {"id":"e1","error":{"code":"NETWORK","data":{"kind":"offline"}}}
```

  Rules on the Qt side: allow only `https` to the configured host and port; same concurrency limit and
  priorities as the app's own requests; never log headers or bodies. Rules for the process: a cleared
  environment (`HOME`, `TMPDIR`), no secrets in `argv`, stderr is redacted diagnostics only, exit on
  stdin EOF.

  In Go, an IPC `RoundTripper` lets existing SDK code run unchanged (send binary bodies as base64):

```go
type ipcTransport struct{ call func(ctx context.Context, method string, params, result any) error }

func (t ipcTransport) RoundTrip(r *http.Request) (*http.Response, error) {
	// build params from r (method, URL, headers, body), then
	var res HTTPResponse // {status, headers, body}
	if err := t.call(r.Context(), "http.request", params, &res); err != nil {
		return nil, err
	}
	return &http.Response{StatusCode: res.Status, Header: header(res.Headers), Request: r,
		Body: io.NopCloser(strings.NewReader(res.Body))}, nil
}
```

- **Evidence:** this design loads and sends on a real N9.

## 3. Robustness rules for the line protocol

| Rule | Why |
|---|---|
| A frame cap on both sides (4 MiB worked); split batches well under it (about 25 items / 1 MiB) | a large server answer otherwise cannot be handed over |
| Pass large blobs as **file paths** inside one private directory, never over the pipe | size, copies |
| A timeout on every call; fail all pending calls when the process exits | no callback hangs |
| Restart at most 3 times in 60 s, and redo session set-up after a restart | no crash loop |
| Serialise only operations that truly conflict | one global queue makes every request wait for the slowest HTTP call |
| Never run reply callbacks from the owner's destructor | they reach already-destroyed siblings |
| If the server forgets data once a sync token advances, the helper flushes to disk before replying, or the app writes its own backlog before moving the token | a kill must not lose data |

```cpp
~Helper() {                                  // no callbacks from here
    pending.clear();
    proc.closeWriteChannel();                // helper flushes and exits on EOF
    if (!proc.waitForFinished(1500)) { proc.kill(); proc.waitForFinished(1000); }
}
```

**Evidence:** host only (the destructor crash was found by a host integration run).

## 4. Sweep plaintext leftovers at start

- **Symptom:** after a kill during decryption, the clear-text temporary file stayed on flash until the
  same feature was used again.
- **Cause:** clean-up ran in destructors and on close, which a kill skips.
- **Fix:** all transient plaintext in **one private directory** with per-purpose prefixes; sweep it at
  start and at sign-out, keeping only files a persisted queue still names (pending uploads). Jail the
  helper's file paths to that directory.

```cpp
queue.load();                                          // first: what must survive
wipe(dir + "/tmp", {"dl*", "view*"});                  // downloads, viewer files
sweep(dir + "/tmp/out", queue.stagedFiles());          // keep queued uploads only
```

- **Catch it:** plant files, start the app, list the directory.
- **Evidence:** host only.

## 5. Size and memory budgets

Set budgets and print them from the package script. Values from one app (Qt 5 UI with compiled QML +
Go helper that imports `net/http`); **there is no on-phone memory figure yet**.

| What | Measured |
|---|---|
| Stripped ARM Go helper | 6.5–6.75 MiB (gzip 2.7 MB); `-gcflags=all=-l` 5.94 MiB but slower crypto |
| Floor of such a helper | about 1 MiB of `crypto/tls`/`x509` pulled in by `net/http` even without sockets, about 0.7 MiB runtime |
| Qt app binary with compiled QML | 1.2 MB early, 2.3 MB later |
| `.deb` / `Installed-Size` | 3.7 MB / 9208 KiB (budget chosen: 10 MiB) |
| App RSS, **x86-64 host** | 26 MB before the application object; 47–49 MB after a first sync of several hundred synthetic records |
| Helper RSS, x86-64 host | 12–15 MB |
| Helper `VmHWM` under qemu | about 30 MiB, qemu included |

UPX was left off (start-up cost, no page sharing). Measure on the device before claiming a RAM budget:

```sh
dpkg-deb -f app.deb Installed-Size      # KiB
ssh user@<phone> 'for n in app helper; do grep -E "VmRSS|VmPeak" /proc/$(pidof $n)/status; done; free -m'
```

## 6. What crypto costs on the Cortex-A8 (timed on a real N9)

**Seen on a real N9**, 1 Jan 2027: kernel `2.6.32.54-dfl61-20121301` `armv7l`, CPU governor
`ondemand`, 1 GHz maximum, `MemTotal` 1008656 kB. Synthetic data. This is **one run** with a
governor that changes the clock: do not read much into small differences.

| Column | Build |
|---|---|
| Go | 1.22.12, `CGO_ENABLED=0`, `GOARM=7`; standard library, `golang.org/x/crypto` 0.32, a large encryption library's pure-Go implementation |
| Go + voi | the same with `curve25519-voi` for Ed25519 verification and X25519 |
| Rust, ring | 1.100.1, static musl hard-float, `target-cpu=cortex-a8`; `ed25519-dalek` 3, `x25519-dalek` 3, RustCrypto, the Rust implementation from a large encryption library; `ring` 0.17 |
| OpenSSL | the phone runtime's `/opt/qt5` libcrypto, OpenSSL 3.5.8 (25 Aug 2026) |

Microseconds per operation, lower is better; `-` means not measured.

| Operation | Go | Go + voi | Rust | ring | OpenSSL |
|---|---|---|---|---|---|
| Ed25519 verify | 7128.1 | 4438.2 | 2045.2 | 2021.0 | 2756.1 |
| Ed25519 sign | 4353.2 | - | 702.9 | - | 815.4 |
| X25519 shared secret | 5640.5 | 4471.8 | 1956.9 | - | 2110.2 |
| X25519 new key + shared secret | - | - | 2658.5 | 1012.6 | - |
| HMAC ratchet step | 39.2 | - | 8.5 | 5.9 | 36.2 |
| AES-CBC decrypt, 1 KiB | 150.4 | - | 116.1 | - | 46.8 |
| Group-ratchet decrypt, one record | 6997.9 | 5053.2 | 2289.2 | - | - |
| Group-ratchet decrypt, 21 older records | 181223.5 | 140655.5 | 48258.4 | - | - |
| Group-ratchet session serialise | 447.9 | - | 256.3 | - | - |
| New pairwise outbound session | 28873.1 | 17199.0 | 7370.3 | - | - |
| First pairwise record decrypt (key set-up) | 17505.7 | 14191.5 | 6126.8 | - | - |
| Hash + decrypt a 1 MiB attachment | 195037.8 | - | 122375.4 | 108709.7 | 44064.7 |
| SHA-256, 1 MiB | 80373.8 | - | 28739.7 | 14087.1 | 14887.4 |
| AES-256-CTR, 1 MiB | 115505.6 | - | 95026.2 | - | 29541.0 |

The whole Go engine on a made-up server on `127.0.0.1`, **milliseconds per record** (one encrypted
item, for example a chat message):

| Records | Go | Go + voi |
|---|---|---|
| New | 10.96 | 7.39 |
| Older, loaded from history | 12.53 | 11.93 |

What follows from it:

- One signature verification in pure Go is about 7 ms. Batch and cache: verify only what is shown,
  and do not repeat work per record that can be kept per session (inferred).
- Bulk hashing and AES belong in OpenSSL, already on the phone: hashing and decrypting an
  attachment was about 4.4 times faster than in Go and 2.8 times faster than in RustCrypto. Small
  operations gain less or nothing (one HMAC step: 36 µs in OpenSSL, 8.5 µs in Rust).
- Swapping the library inside Go (voi) is much less work than a rewrite, but it still changes a
  crypto library: review it. Verify took 38% less time, yet the engine took only about a third less
  per new record and about 5% less per older one. Time a whole operation before promising a
  speed-up.
- The Rust public-key, group-ratchet and pairwise rows are about 2 to 3 times faster than Go + voi. Those are
  other libraries as well as another language, and no whole engine in Rust was timed.
- Crypto alone rarely explains a delay of several seconds; time the whole path first.

**Instruction counts were a weak predictor.** Before the phone run the same operations were counted
under `qemu-arm` (Cortex-A8 model, instruction-counting plugin). The counts promised more from voi
(verify in about half of Go's time; on the phone 62%) and less from Rust on bulk data (AES above Go
and the attachment level with Go; on the phone both clearly below). Use counts to compare builds
while developing, and the phone for any figure.

## 7. Before rewriting the helper in Rust

Size probes (static ARM musl): a program linking a large encryption library was 2.0 MB with a
memory store and 5.1 MB with a SQLite store, without any app code — so size alone is not a reason against. A
current Rust toolchain's programs, and such a library with a SQLite store, run on a real N9
(`rust-on-harmattan.md` §6). Weigh the rewrite (and migrating stored sessions) against the gain for
the operations your app actually does (§6). **Evidence:** sizes from the build; start-up seen on a
real N9.
