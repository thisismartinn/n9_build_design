# Rust on Nokia N9 / MeeGo Harmattan

Checked 1 Jan 2027. **Verdict:** use Rust as a **static helper service behind a
Qt/QML UI**, not (yet) as an all-Rust GUI or an in-process `qmetaobject-rs` app.
Static musl Rust programs run on a real N9 (§6, our own test programs). For
published apps built this way there are only their authors' statements (§2). They
use Qt 4.7 + QML 1; a Rust helper behind the Qt 5.15 stack from this
skill has not been run (inferred).

## 1. Why static musl (not the normal GNU target)

Harmattan ships **glibc 2.10.1** and Linux **2.6.32**. Standard Rust GNU targets
(`armv7-unknown-linux-gnueabihf`) assume a much newer glibc/kernel, so a
dynamically linked Rust binary from rustup will not start on the N9. The
answer (also what smatkovi's `n9-osmkarte` `tools/rust.env` does): build a **static
binary against musl** — it links nothing from the phone, so neither glibc 2.10
nor the armel softfp userland matters.

| Target | When |
|---|---|
| `armv7-unknown-linux-musleabihf` + `-C target-cpu=cortex-a8` | **Preferred for static helper daemons** (what `n9-osmkarte`'s build scripts use): hard-float + NEON on the Cortex-A8; safe because the binary links no phone libraries. This build ran on a real N9 (§6). |
| `armv7-unknown-linux-musleabi` | Plain armel soft-float static binary (the `rust.env` default for N9/N950); use if you want the classic armel ABI. |

## 2. Published N9 apps with a Rust part

What each author says, read on GitHub on 1 Jan 2027. None of these READMEs or release pages gives
a log, and none of the apps was run for this skill.

| App (`smatkovi`) | Rust part | UI | What the author says about phones |
|---|---|---|---|
| [n9-osmkarte](https://github.com/smatkovi/n9-osmkarte/releases) | `osm-dienst`, static: search, routing, opening hours, tile cache on `127.0.0.1`, own TLS + CA bundle | Qt 4.7 / QML 1, lines over stdin/stdout | release notes: **not tested on the device** (0.1.0 in its title, 0.2.0 to 0.6.0 in the notes; 0.1.1 says nothing). Take it as build and code reference, not as proof |
| [Fluesterwind](https://github.com/smatkovi/fluesterwind) | `presage`/libsignal daemon | Qt 4.7 | README: runs on N9 and N950 (version 1.3) |
| [harbour-briar](https://github.com/smatkovi/harbour-briar) | Briar/Bramble reimplementation, static musl | Qt + Messages | README: running and tested on an N9 and an N950; the MeeGo interface only looked at by hand |
| [harbour-sagswien](https://github.com/smatkovi/harbour-sagswien) | `sagswien-fetch`, static, **rustls** | Qt (Sailfish and N9) | README: on the N9 this program fetches the data |
| [nachrichtenbruecke](https://github.com/smatkovi/nachrichtenbruecke) | Telepathy connection manager | stock Messages | README: running against accounts on the N9; also says delivery into Messages and sending from it are not yet checked |

## 3. Toolchain recipe (from `n9-osmkarte/tools/`)

This is what that project's build scripts do; it is not a tested-on-phone claim about the app.

Needs a Linux host (the musl.cc toolchains are Linux x86_64 binaries — use a
container or VM on macOS). Rustup target plus C cross compilers for crates with
C code (OpenSSL, etc.):

```sh
# Rust target
rustup target add armv7-unknown-linux-musleabihf

# C cross toolchain for build scripts / -sys crates (musl headers included)
curl -sSfLO https://musl.cc/armv7l-linux-musleabihf-cross.tgz
tar xzf armv7l-linux-musleabihf-cross.tgz

# cc-rs env vars for the target (triple upper-cased, dashes -> underscores)
export CC_armv7_unknown_linux_musleabihf="$PWD/armv7l-linux-musleabihf-cross/bin/armv7l-linux-musleabihf-gcc"
export AR_armv7_unknown_linux_musleabihf="$PWD/armv7l-linux-musleabihf-cross/bin/armv7l-linux-musleabihf-ar"
export CFLAGS_armv7_unknown_linux_musleabihf="-mcpu=cortex-a8 -mfpu=neon -mfloat-abi=hard -O2"
export CARGO_TARGET_DIR="$PWD/target-arm"

cargo build --release --target armv7-unknown-linux-musleabihf
```

Rust flags (`tools/rust.env`):

```
CARGO_TARGET_ARMV7_UNKNOWN_LINUX_MUSLEABIHF_RUSTFLAGS=
  -C linker-flavor=ld.lld -C link-self-contained=yes -C target-cpu=cortex-a8 -L native=<dir-with-libatomic.a>
```

- **OpenSSL 3 on 32-bit ARM needs `-latomic`** (64-bit atomics). Rust's
  self-contained linker set has no `libatomic.a`, so copy it from the musl.cc
  toolchain (`armv7l-linux-musleabihf-cross/lib/libatomic.a`) into a directory
  and add only that directory with `-L native=…` (do not put the toolchain's
  `libc.a` in the search path).
- Equivalent values in `.cargo/config.toml`:

```toml
[target.armv7-unknown-linux-musleabihf]
rustflags = [
  "-C", "linker-flavor=ld.lld",
  "-C", "link-self-contained=yes",
  "-C", "target-cpu=cortex-a8",
]
```

- Verify: `file <bin>` → `ELF 32-bit LSB executable, ARM, EABI5 … statically linked`;
  `readelf -l <bin> | grep INTERP` → nothing; `readelf -A <bin>` → VFP/NEON as expected.
- `rustls` avoids OpenSSL and `libatomic`, but its usual crypto providers (`aws-lc-rs`, `ring`)
  still contain C, so keep a C cross compiler (building `ring` here needed clang and the musl
  headers; `rustls` itself was not built). `sagswien-fetch` uses it (§2). In a Qt 5 app,
  first consider giving the helper no TLS at all (`helper-process.md` §2).
- For N9/N950 soft-float static builds swap the target for
  `armv7-unknown-linux-musleabi`, use the `arm-linux-musleabi-cross` toolchain,
  and drop the hard-float/NEON CFLAGS; the `tools/rust.env` in `n9-osmkarte`
  shows both.

## 4. Architecture: Qt UI + Rust service

Two IPC styles are in use (the first also carries a Go helper that loads and sends on a real N9,
`helper-process.md` §2; Fluesterwind's README describes the second):

1. **stdin/stdout line protocol** (in n9-osmkarte's code): the Rust service
   reads one line per request and writes one line per response; the Qt side
   (`meego/src/Dienst.h`) keeps a `QProcess` and parses lines. Simple, no port,
   no network permissions, dies with the UI.
2. **localhost HTTP** on `127.0.0.1` (tile cache / larger binary payloads):
   bind `127.0.0.1` on a port chosen at startup and pass the port to QML;
   `QNetworkAccessManager` is already available in Qt 5.15 (TLS 1.3 built in).

Packaging checklist:

- Install the static helper under `/opt/<app>/bin/<helper>` next to the Qt binary
  and launch it from C++ (`QProcess`), not from QML directly.
- Add the helper to the Aegis manifest if it lives outside the app's existing
  `/opt/<app>/bin/<app>` path (WebMee's `_aegis` requests `UID::user`/`GID::users`
  for both its binaries). Test on a closed-mode phone if you rely on credentials;
  the Qt 5 port's credentials are untested there.
- Use `QProcess::setProcessChannelMode`/`readyRead` or a `QSocketNotifier`; handle
  the helper crashing/restarting; UTF-8 for the line protocol.
- Keep the helper's own CA bundle inside the package if it uses TLS: the 2011
  phone store lacks modern roots (ISRG Root X1 etc.).

**When is Rust worth it with Qt 5.15?** Qt 5.15 already has OpenSSL 3.5/TLS 1.3,
`QNetworkAccessManager`, `QJsonDocument` and SQLite. Use Rust for things the Qt
stack lacks: libsignal/Presage, Matrix/crypto, heavy parsers, existing Rust
libraries, or a shared daemon that also runs on Sailfish/Linux. On the old Qt 4
stack Rust was also the standard way to get modern TLS (as in the apps above).

## 5. In-process Rust + Qt / pure-Rust GUI

- **`qmetaobject-rs` / Rust as a Qt plugin**: no published Harmattan recipe. It
  needs target Qt headers and dynamic linking against glibc 2.10; stock Rust
  targets cannot link that. A custom nightly `-Z build-std` target built against
  the Harmattan sysroot is possible — PocketJS's closed N9 PR (#300) did exactly
  that (`armv7-nokia-n9-eabihf`, hard-float ABI matching the SDK's Qt libraries)
  — but it is experimental, not a supported workflow. See `references/pocketjs.md`.
- **Pure-Rust GUI without Qt**: no maintained Harmattan look/feel toolkit. You
  would own the window, input, Harmattan swipe model, fonts and widgets (e.g.
  raw X11 via `x11rb` + software rendering). Possible as a research project; not
  the fast path for an N9 app.
- **Practical default:** keep the UI in Qt 5.15 QML (`com.nokia.meego 2.0`, per
  this skill) and put Rust behind the line protocol. Add a `QProcess` service
  wrapper in C++ so QML only sees a clean object/signal API.

## 6. Kernel support: not promised upstream, runs on a real N9 (checked 1 Jan 2027)

- [Platform support](https://doc.rust-lang.org/rustc/platform-support.html) lists
  `armv7-unknown-linux-musleabi`/`hf` as Tier 2 without host tools and names no kernel version.
- The [2022 announcement](https://blog.rust-lang.org/2022/08/01/Increasing-glibc-kernel-requirements/)
  raised the Linux minimum from 2.6.32 to 3.2, and says that for tier 2 or 3 targets with no
  distributed toolchain the requirement is not accurately tracked. So the documents do not settle
  whether a given toolchain's binary runs on the N9.
- **Seen on a real N9** (1 Jan 2027, kernel `2.6.32.54-dfl61-20121301`, `armv7l`): Rust 1.100.1
  programs, static musl hard-float, `target-cpu=cortex-a8`, start and run: threads and channels,
  random numbers, clocks and sleep, file write/sync/rename, a child process, tokio (epoll, timers,
  worker threads, loopback) and a Unix socket pair. A large encryption library with a SQLite
  store starts, creates a store and runs.
- Not part of that run: networking beyond loopback, DNS, TLS. Test again after changing the
  toolchain or adding a crate that calls the kernel in new ways.
- Beforehand the same list ran under `qemu-arm` patched to refuse newer system calls
  (`testing-without-a-phone.md` §8), where the refused `clock_gettime64`, `getrandom`, `statx` and
  `accept4` were fallen back from.
- What crypto costs on the phone in Rust, Go, ring and OpenSSL: `helper-process.md` §6.

## 7. Caution

- Do not mix a static musl binary with glibc shared libraries in one process —
  that is why the helper stays a separate process.
- Verify ABI with `readelf -A` if you link anything from the SDK; Harmattan's
  `armel` Qt/MeeGo Touch libraries actually use the VFP-register (hard-float)
  argument convention (noted in PocketJS PR #300), while `armel` as a Debian
  architecture name suggests softfp. Static musl binaries sidestep this entirely.
- `tools/rust.env` values are from `smatkovi/n9-osmkarte` (checked 1 Jan 2027);
  adapt paths to your toolchain location.
