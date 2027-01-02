# Nokia N9 in 2025/2026 — Guides, Repos, Hacks & Updates

> Research snapshot: **29 Dec 2026**. The N9 (MeeGo 1.2 Harmattan, PR1.3 = 40.2012.21-3) is a 2011 phone, but a small community is actively keeping it usable and even porting its OS forward.
> Start at **§1 Quick start path**, then browse the sections you need.

---

## 1. Quick start path (what to actually do)

1. **Check firmware**: `Settings → About phone`. Aim for **PR 1.3** (variant 001/003/009/339/...). Flashing cannot downgrade.
2. **Flash (only if needed)** to PR 1.3 using Nokia's `flasher` 3.12.1 or the browser-based **Harmattan-WebFlasher** (local clone: `./Harmattan-WebFlasher`).
3. **Install the fixed N9 RepoMirror** (`n9repomirror_0.7.5_armel.deb`) so the dead Nokia repos are replaced by live mirrors.
4. **Enable Developer Mode** (`Settings → Security → Developer Mode`). Terminal + root (`devel-su`, default password `rootme` — change it).
5. **Install the Aegis hack** (CODeRUS `aegis-install`, the modern replacement for Inception) → gives `aegis-dpkg`, `aegis-apt-get`, `aegis-install`.
6. **Install the TLS 1.2 patch** (WunderWungiel, v0.0.2, Dec 2025) → Qt apps (stock browser, etc.) and libcurl3/apt-get can talk modern HTTPS again.
7. **Pick an app source**: **MeeShop GUI** (new OpenRepos client, bundles its own TLS) or WunderWungiel's mirrors / APT repo.
8. **Install modern apps** from §5 (MeeTube, MeeGram, WhatsApp/Signal/Briar, OSM maps, MeeCast…).
9. Optional: **N9QTweak**, open-mode kernel, **ubiboot**.

---

## 2. Flashing & firmware

| Resource | Link | Notes |
|---|---|---|
| WunderWungiel "Flashing Nokia N9" guide | https://wunderwungiel.pl/MeeGo/guides/flashing-n9/ | Best current English walkthrough: variants, flasher commands, errors (`cmt-mcusw` legacy image, Downgrade disallowed, driver issues). |
| Flasher 3.12.1 downloads (Win / Mac / Linux deb) | https://wunderwungiel.pl/MeeGo/flasher/ | Arch: AUR `flasher-harmattan`. |
| **Harmattan-WebFlasher** (WebUSB, browser-based) | https://github.com/WunderWungiel/Harmattan-WebFlasher | Chromium-only; no install; replaces `flasher`. *Experimental*: flashing tested only on simulated devices. Local clone in `Harmattan-WebFlasher/`. |
| Firmware files (MEGA folder) | https://mega.nz/folder/rEl12Y4C#8mZ4yMp-8ItGY5QawfYorg | Main images (PR1.3 etc.). |
| eMMC files | https://disk.yandex.com/d/x2JCqlnwS0JM9A | For full wipe/flash. |
| maemo.org wiki "Flashing N9" | https://wiki.maemo.org/Flashing_N9 | Older background info. |
| Firmware source mirror list | https://wunderwungiel.pl/MeeGo/n9mirror/ · https://wunderwungiel.pl/MeeGo/harmattan-dev.nokia.com/ · https://wunderwungiel.pl/MeeGo/cdrom.iso | Original Nokia repo mirror, SDK repo mirror, source ISO. |
| 0xFFFF (flash-tool research, N950/N9) | https://github.com/pali/0xFFFF | Protocol reference used by WebFlasher. |

Useful flasher commands:
```sh
flasher -i                                  # identify current firmware
flasher -F main.bin -f                      # replace OS, keep user data
flasher -F main.bin -F mmc.bin -f           # comprehensive reset (wipes everything)
flasher -F main.bin -F mmc.bin --erase-user-data=secure --erase-mmc=secure   # secure erase
# Chinese/refurb N9 with cmt-mcusw failure:
flasher -F DFL61_HARMATTAN_40.2012.21-3_PR_LEGACY_003-OEM1-958_ARM.bin --flash-only=cmt -f
```
Tips: use **USB 2.0** ports and the original cable; close Nokia Suite/Phoenix; on Windows install the Nokia RNDIS driver.

---

## 3. Repo mirrors, Developer Mode, root, Aegis

| What | Link | Notes |
|---|---|---|
| **N9 RepoMirror (fixed)** v0.7.5 (3 Dec 2025) | https://openrepos.net/content/wunderwungiel/fixed-n9-repomirror · direct: https://wunderwungiel.pl/MeeGo/apt-repo/pool/main/n9repomirror_0.7.5_armel.deb | Replaces dead Nokia repos with `wunderwungiel.pl/MeeGo/n9mirror` + `harmattan-dev.nokia.com`. Needed for Developer Mode on a fresh flash. Original by Ancelad; fix by WunderWungiel (OpenRepos dropped TLS 1.0/1.1). |
| Developer Mode guide | https://wunderwungiel.pl/MeeGo/guides/developer-mode/ | Install N9RepoMirror → `Settings → Security → Developer Mode` → phone reboots → Terminal + SDK Connection appear. |
| Aegis-install hack (CODeRUS) | https://talk.maemo.org/showthread.php?t=90750 | The current way to install arbitrary `.deb`: `aegis-dpkg -i`, `aegis-apt-get install`, `aegis-install`. Replaces legacy **Inception** (`/usr/sbin/pasiv`). |
| Old N9RepoMirror / mirrors | http://coderus.openrepos.net/n9mirror · http://mirror.thecust.net/harmattan-dev.nokia.com/ | Older mirrors; WunderWungiel's are the maintained ones now. |
| Root shell | `devel-su` in Terminal, default pass **`rootme`**, then `passwd root` / `passwd user` | SSH: `ssh user@RM696`. Remove open-mode warning: `disclaimer-cal remove View-openmode`. |

---

## 4. TLS patches, modern base packages, package sources

| Resource | Link | Notes |
|---|---|---|
| **TLS 1.2 patch for N9** v0.0.2 (9 Dec 2025) | https://wunderwungiel.pl/MeeGo/guides/tls-1-2-patch/ · tarball: https://wunderwungiel.pl/MeeGo/files/TLS%201.2%20for%20N9.tar.gz | Adds TLS 1.2 to Qt apps (stock browser/Grob, Helium Reborn, Warehouse…) and **libcurl3** (so `apt-get` works). PR1.3 only; read README.txt. |
| **WunderN9 Repo** (modern opt-prefixed packages) | https://wunderwungiel.pl/MeeGo/wundern9/ | curl 8.4, OpenSSL 1.1.1w + 1.0.1t, Python 3.11, bash 5.2, OpenSSH 9.5p1, nginx 1.25, wget 1.21.4, git-adjacent tools, sqlite 3.43, ca-certificates 2023, `dosbox`, `viu`. Install via `wunderw-wundern9-repo-installer`. |
| WunderWungiel apt-repo + Repo Installer | https://wunderwungiel.pl/MeeGo/apt-repo/ (repo-installer_0.0.6) | For use with MeeCatalog / `aegis-apt-get`. |
| WunderWungiel's MeeGo hub | https://wunderwungiel.pl/MeeGo | Index of guides, mirrors, flasher, ISO. |
| **MeeShop GUI** (IarChep) | https://openrepos.net/content/iarchep/meeshop-gui · https://github.com/IarChep/MeeShopGUI · deb: https://wunderwungiel.pl/MeeGo/apt-repo/pool/main/meeshopgui_0.0.2_armel.deb | Modern OpenRepos client, "spiritual successor to Warehouse", **no TLS fix needed** (bundles modern TLS). Still in development. |
| MeeShop CLI (archived Jan 2025) | https://github.com/WunderWungiel/MeeShop | Older Python 3 CLI app store (OpenRepos + Ovi Store via Wayback + RSS). Predecessor of MeeShop GUI. |
| OpenRepos mirror (browse/download via browser) | https://wunderwungiel.pl/MeeGo/openrepos/ | Plain-HTTP-friendly mirror of OpenRepos packages. |
| OpenreposProxy | https://github.com/WunderWungiel/OpenreposProxy | nginx config to proxy OpenRepos.net to plain HTTP for old clients. |
| OpenRepos.net itself | https://openrepos.net/ | Still hosts N9 packages, but old clients (Warehouse) break on TLS 1.0/1.1 removal. |
| Package Manager Hack (Jun 2026) | https://codeberg.org/WunderWungiel/Package-Manager-Hack | Patched Nokia package manager source (GitHub copy: WunderWungiel/Package-Manager-Hack). |
| Aegis/apt install one-liners | `aegis-apt-get install <pkg> -y --force-yes` · `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i <file>.deb` | Some modern .debs (e.g. MeeTube) document the `AEGIS_FIXED_ORIGIN` env var form. |

---

## 5. Modern apps that work (2025/2026)

### Browser
- Stock **Grob** browser + TLS 1.2 patch (works for light/medium HTTPS sites).
- **Helium Reborn** — https://openrepos.net/content/mau97/helium-reborn-browser
- **Opera Mobile 12** — https://openrepos.net/content/hooddy/opera-mobile-harmattan · **Opera Mini** via phoneME (J2ME) — https://github.com/WunderWungiel/phoneMECreator
- For serious modern browsing the community increasingly points at **Maemo Leste + Firefox ESR 153** (see §8).

### YouTube / video / media
- **MeeTube** v0.8.5 (IarChep, 19 Jul 2026) — https://github.com/IarChep/MeeTube/releases | [innertube-cpp](https://github.com/IarChep/innertube-cpp) | Standalone YouTube client; bundles libcurl + OpenSSL 3 + GStreamer 0.10; 360p/480p/720p, subtitles, seeking, sign-in. Install: `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i meetube_0.8.5_armel.deb`.
- **JTube** 2.90.1 (Dec 2025, WunderWungiel) — https://openrepos.net/content/wunderwungiel/jtube — YouTube downloader via phoneME.
- cuteTube2 (upstream MeeTube grew from) — https://github.com/marxoft/cutetube2
- DOSBox for N9 — in WunderN9 repo.

### Messaging (the biggest 2026 leap)
- **Telegram**:
  - **MeeGram** (TDLib/Qt native app; v2 **Jan 2025**, repackaged by WunderWungiel) — https://openrepos.net/content/insider/meegram · https://openrepos.net/content/wunderwungiel/meegram · https://github.com/qtinsider/meegram2/releases (group chats reportedly flaky).
  - **MeeTelegram / pybridge** (Telegram inside the stock Messages app; pytelegram daemon with ~58 MB RAM) — https://openrepos.net/ (pybridge), tests build: https://openrepos.net/content/lisafass/meetelegram-tests.
  - Web fallback: **MPGram** — http://mp.nnchan.ru/ (also https://github.com/shinovon/mpgram-web).
- **WhatsApp** — **harbour-whatsapp-meego** by smatkovi (Sep 2026): https://github.com/smatkovi/harbour-whatsapp-meego — linked-device login (whatsmeow Go backend), media, voice notes, stock Messages integration via pybridge patch. OpenRepos build by aviarus: https://openrepos.net/content/aviarus/harbour-whatsapp. Protocol library in progress: [IarChep/baileys-cpp](https://github.com/IarChep/baileys-cpp) (C++23 WhatsApp Web client incl. calls).
- **Signal** — **Fluesterwind** by smatkovi (v1.3, Sep 2026): https://github.com/smatkovi/fluesterwind — Rust `presage`/libsignal daemon + Qt 4.7 UI; linked-device QR at `/pair/qr`; `.deb` in repo. Integrates into Messages via Brücke.
- **Briar (Bramble protocol)** — **harbour-briar** by smatkovi: https://github.com/smatkovi/harbour-briar — Rust reimplementation, works over Wi-Fi & Bluetooth, groups, attachments; Messages-app integration.
- **Brücke / nachrichtenbruecke** (Dec 2026) — https://github.com/smatkovi/nachrichtenbruecke — Rust Telepathy connection manager replacing Python pybridge for WhatsApp, Signal, Briar (keeps Telegram/Matrix on pybridge daemons): ~18 MB RAM saved, fixes chat-list bugs.
- **Matrix** — via pybridge/pymatrix in the stock Messages app.

### Maps, weather, travel
- **n9-osmkarte** (smatkovi, Dec 2026) — https://github.com/smatkovi/n9-osmkarte — OpenStreetMap map/search/places/opening hours/routing/turn-by-turn navigation/public transport, **offline areas** with on-device BRouter routing + GTFS timetables (Rust daemon `osm-dienst` with its own TLS). Aimed at replacing Nokia Maps; its [release notes](https://github.com/smatkovi/n9-osmkarte/releases) say not tested on the device (checked 1 Jan 2027).
- **MeeCast** (OpenWeatherMap; widget for lockscreen/events) — https://wunderwungiel.pl/MeeGo/openrepos/meecast_1.1.33_armel.deb · city pack: https://github.com/smatkovi/meecast-cities
- **Gismeteo** — https://wunderwungiel.pl/MeeGo/openrepos/gismeteo_1.0.0_armel.deb
- **railplanner-sfos-meego** — https://github.com/smatkovi/railplanner-sfos-meego (offline Interrail/Eurail)
- **MAPD** old offline map downloader (fixed build) — via https://wunderwungiel.pl/MeeGo/Repository/Applications/

### Camera, photos, other 2026 apps (smatkovi)
- **n9-nightcam** — https://github.com/smatkovi/n9-nightcam (sport / night modes)
- **n9-fotoschliff** — https://github.com/smatkovi/n9-fotoschliff (raw stack developing, tone mapping)
- **n9-aurora** — https://github.com/smatkovi/n9-aurora (aurora forecast/alerts)
- **sr** — https://github.com/smatkovi/sr (Sveriges Radio)
- **Quickddit** (Reddit, legacy) — https://github.com/accumulator/Quickddit
- Mail: stock client still works with IMAP/SMTP over SSL/TLS (no STARTTLS; Exchange/Outlook EAS is dead). Gmail needs IMAP enabled + app password-style setup.

### Terminal / CLI / system tools (smatkovi, Dec 2026)
- **wget-n950** — https://github.com/smatkovi/wget-n950 (GNU wget 1.25 with TLS 1.2/1.3)
- **rsync-n950** — https://github.com/smatkovi/rsync-n950
- **nmon-n950** — https://github.com/smatkovi/nmon-n950
- **harmattan-black** — https://github.com/smatkovi/harmattan-black (black bg / white text for stock apps)

---

## 6. Tweaks, hacks, bootloaders, tools

| Tool | Link | Notes |
|---|---|---|
| **N9/50 QuickTweak** v9.8.8 | https://openrepos.net/content/schturman/n950-quicktweak · wiki: https://wiki.maemo.org/N9QTweak | Collection of tweaks (FasterN9, Inception installer, extra repos, Harmoji keyboard enabling, splash images…). PR1.3 + base theme only. |
| **Harmoji / emojifix** | https://github.com/harmattan/emojifix | Fixes N9 bug that silently drops SMS containing emoji; adds emoji keyboards. |
| **Open-mode kernel** | via forum/ubiboot docs | Disables Aegis; easier on fresh flash; prerequisite for ubiboot. |
| **ubiboot** | https://wiki.maemo.org/Ubiboot | Boot menu / alternative OS (Maemo Leste etc.). |
| **phoneME** (J2ME runtime) | https://github.com/WunderWungiel/phoneMECreator | Runs Java MIDlets (Opera Mini, JTube). |
| **N9QTweak wiki** | https://wiki.maemo.org/N9QTweak | Tweak list (A–II) with explanations. |
| **swipenokia.com app** | https://openrepos.net/content/minodesign/swipenokiacom | In-phone info/links for N9 setup & maintenance. |

---

## 7. Hardware, batteries, safety & reality checks

- **Battery**: Nokia **BV-4D** (1450 mAh, 3.7 V). Replacements sold as BV-4D / "CS-NK808SL" (note: listings sometimes mislabel it BL-4D — verify connector/size). iFixit guide: https://www.ifixit.com/Guide/Nokia+N9+Battery+Replacement/113179 (T3 Torx, screen/cover removal).
- **USB**: prefer USB 2.0 ports + original cable; USB 3 ports cause flashing/recovery flakiness.
- **Cellular (important in 2025/2026)**: N9 is **GSM/UMTS (2G/3G) only** — no LTE, **no VoLTE, no Wi-Fi calling**. As carriers shut down 2G/3G (many markets 2024–2026), voice/SMS/emergency calling stops working there. Treat the N9 as Wi-Fi-first / offline device unless your carrier still runs 2G/3G for it. Check your local shutdown schedule before relying on it as a phone.
- **Security**: PR1.3 is from 2012; TLS 1.2 patch + bundled-modern-TLS apps help, but don't treat it as a secure daily driver for banking/2FA.
- **Nokia services**: Ovi Store, Nokia account, Maps/Drive activation, AccuWeather, Twitter/Facebook/Skype built-ins, Exchange EAS — all dead. Replace via §5.
- **Performance**: 1 GHz OMAP3630, 1 GB RAM; prefer native Qt apps with bundled TLS (MeeTube, n9-osmkarte, MeeShop GUI) over web wrappers.

---

## 8. Beyond the original N9 (2026 frontier)

### Maemo Leste (real Linux on the N9/N950)
- Wiki page (WIP, last edited Sep 2026): https://leste.maemo.org/Nokia_N9 — partitioning, ubiboot install.
- Image index (N9 images are from **2021** and considered stale; N950 from 2020): http://maedevu.maemo.org/images/n9/
- 2025 Daedalus release: https://maemo-leste.github.io/maemo-leste-2025-daedalus-release.html
- smatkovi's recent N950/N9 work:
  - https://github.com/smatkovi/n950-maemo-leste (kernel patches, device tree, display FIFO, audio, GNSS, build/boot)
  - https://github.com/smatkovi/firefox-n950 (Firefox ESR 153 with WebRender on PowerVR SGX530)
  - https://github.com/smatkovi/embedlite-n950 (Gecko EmbedLite browser, Qt shell)
  - https://github.com/smatkovi/webrender-gles2 (WebRender on GLES2 write-up/driver tools)
  - https://github.com/smatkovi/n950-battery-rescue
- Known issue thread: https://github.com/maemo-leste/bugtracker/issues/535

### Harmattan running on newer hardware / emulators
- **harmattan-qemu** (YZune, Sep–Dec 2026) — https://github.com/YZune/harmattan-qemu · site https://yzune.github.io/harmattan-qemu/ — QEMU-based N9/Harmattan emulator for Apple Silicon Macs (also experimental Linux x86_64); runs original Home, Calculator, Notes, Maliit keyboard; needs user-supplied PR1.3 firmware/kernel.
- **ReN9-MeeGo org** (Dec 2026) — https://github.com/orgs/ReN9-MeeGo/repositories — rootfs builder that runs Harmattan in containers on Ubuntu Touch/Droidian phones or QEMU; arm64 work; matching reconstructions of closed PR1.3 components: `meego-rootfs-builder`, `settings-applets`, `meegotouchhome`, `meegotouchhome-nokia`, `duicontrolpanel`, `meegotouch-controlpanelapplets`, `meegotouch-systemui`, `mcompositor-swipe`, `meego-im-settings-applet`, `telephony-headers`.
- **Native OnePlus 6T port** (demo Dec 2026 by Bilibili @寒武纪的新房客): MeeGo PR1.3 boots natively with working GPU driver; not yet open-sourced (per news reports — IT之家 https://www.ithome.com/1/044/884.htm).
- **Project AmiiGo** (Oct 2026) — https://github.com/Ezorith/Project-AmiiGo — Harmattan home screen rebuilt as an Android launcher.

---

## 9. Community & places to follow updates

- **Developer guidelines & toolchains** — see the companion file **`N9-MEEGO-DEVELOPMENT-GUIDE.md`** (official docs mirrors, API/UX guidelines, Qt SDK / Docker n9-build / GCC 14 toolchain, Aegis packaging). Quick links: https://n9.mpw.sh/developers/ · https://n9.mpw.sh/developers/html/ · https://github.com/mpwsh/n9-build · https://github.com/zsavajji/harmattan-toolchain
- **maemo.org wiki — "Resurrect your N9"** (the master list of what works/doesn't, apps, tweaks): https://wiki.maemo.org/Resurrect_your_N9
- **talk.maemo.org** forums: https://talk.maemo.org/ (N9 subforum; threads for Aegis hack t=90750, N9RepoMirror t=96018, TLS patch t=101495).
- **OpenRepos.net**: https://openrepos.net/tags/n9 · https://openrepos.net/content/iarchep/meeshop-gui · https://openrepos.net/content/wunderwungiel/fixed-n9-repomirror
- **Reddit**: https://www.reddit.com/r/nokia_n9/ (active "Buying N9 in 2026" threads).
- **Telegram**: https://t.me/maemomeegoapps (MeeGo/Maemo Channel, app drops) · https://t.me/linuxmobile_world (WunderWungiel's group).
- **GitHub accounts/orgs to watch**:
  - https://github.com/WunderWungiel (MeeGo mirrors, flasher, WebFlasher, TLS patch, repos)
  - https://github.com/IarChep (MeeShopGUI, MeeTube, innertube-cpp, baileys-cpp)
  - https://github.com/smatkovi (WhatsApp/Signal/Briar/OSM/nightcam/Leste work)
  - https://github.com/ReN9-MeeGo, https://github.com/YZune, https://github.com/harmattan (old collaboration org)

---

## 10. Timeline of notable 2025–2026 updates

| Date | Item |
|---|---|
| Jan 2025 | MeeGram 2 (Telegram/TDLib) releases; OpenreposProxy; WunderWungiel MeeShop archived → MeeShop GUI era |
| Aug–Dec 2025 | Fixed N9RepoMirror iterates 0.7.3 → 0.7.4 → **0.7.5** (Dec 3) |
| Dec 2025 | **TLS 1.2 patch 0.0.2** (adds libcurl3/apt TLS 1.2); JTube 2.90.1 |
| Apr 2025 → | WunderN9 repo packages (Apr 2024 base, Perl update Dec 2025) |
| Sep 2026 | Fluesterwind (Signal) 1.3; harbour-whatsapp-meego; smatkovi Leste/Firefox N950 work; **harmattan-qemu** published |
| Oct 2026 | Project AmiiGo (Android Harmattan launcher) |
| Dec 2026 | **n9-osmkarte** (OSM navigation), n9-nightcam, n9-fotoschliff, wget/rsync/nmon-n950, **nachrichtenbruecke** (Brücke), **ReN9-MeeGo** org + arm64 rootfs builder, **Harmattan-WebFlasher** (Dec 27), OnePlus 6T native port demo |
| Jul 2026 | **MeeTube 0.8.5** (.deb release) |

---

## 11. Qt 5 on Harmattan (2026) and LLM porting prompt

- **Qt 5.15 for Harmattan** — https://github.com/zsavajji/qt5-harmattan — Qt 5.15 (KDE patch collection) under `/opt/qt5` next to system Qt 4; `com.nokia.meego 2.0`, stock keyboard, OpenSSL 3.5 / TLS 1.3, Sensors, Multimedia (video/camera need `GRP::video`), Quick Controls 2, Positioning, Bluetooth, Contacts; app guide in `docs/developing.md`; needs Qt SDK 1.2.1 MADDE sysroot + (currently) source build via `harmattan-toolchain`.
- **Meltemi components** — https://github.com/zsavajji/mt-components — Meltemi QML component gallery/showcase on the same Qt 5.15 port (`imports/QtQuickComponents/Mt`, `Savvy`, `SPhone`), v0.7, runtime ≥ 5.15.19-9.
- **WebMee (modern web engine)** — https://github.com/zsavajji/webmee — WPE WebKit 2.44.4 + JIT + GPU compositing wrapped in a Qt 4.7.4/QML1 shell that looks like the stock browser (renders flexbox/CSS grid/custom properties; JS off by default; `WebMee_0.3.1_armel.deb`); standalone browser app, or reuse its engine protocol (stdio + XComposite → GLES2 texture) in your own shell — see `.opencode/skills/n9-build/references/webmee.md`.
- **Rust on Harmattan** — static `musl` helper daemons (`armv7-unknown-linux-musleabihf`, `-C target-cpu=cortex-a8`) behind a Qt/QML UI, as in smatkovi's apps (Fluesterwind, Briar and `sagswien-fetch` are described by their author as running on the N9; `n9-osmkarte` releases say untested on the device); musl.cc toolchain + `libatomic` recipe and IPC/packaging notes — see `.opencode/skills/n9-build/references/rust-on-harmattan.md`. Project: https://github.com/smatkovi/n9-osmkarte
- **PocketJS (Rust + QuickJS UI runtime)** — https://github.com/pocket-nexus/pocketjs — MIT; N9 port PR #300 (HalfSweet, Aug 2026) built offline with a Qt 4 MeeGo Touch/GLES2 host + custom `armv7-nokia-n9-eabihf` target, but was closed unmerged on 3 Dec 2026 (404 commits behind, hardware validation pending); no N9 target in main — see `.opencode/skills/n9-build/references/pocketjs.md`.
- **TLS 1.2 patch for apps (Qt 4 bundling guide)** — `.opencode/skills/n9-build/references/qt4-tls12-bundling-guide.md` (bundled in this repo; OpenSSL 1.0.2u + patched `libQtNetwork.so.4.7.4` + CA bundle under `/opt/<app>/lib`). Device-level patch: WunderWungiel v0.0.2 (see §4).
- **General LLM prompt — read any app (Android, iOS, Symbian, J2ME, web/PWA/Electron, Flutter/React Native, desktop, mod) and assess bringing it to the N9** — `docs/n9-porting-assessment-prompt.md`.
- **LLM prompt for cloud env + BB OS 7 → Harmattan Qt 5 port + TLS** — `docs/meego-bb7-porting-prompt.md`.

---

## 12. Known dead / unreliable (don't waste time)

- Ovi/Nokia Store, Warehouse (expired cert), Nokia Account, Nokia Maps/Drive activation, Exchange EAS, AccuWeather stock app, Twitter/Facebook/Skype/Dropbox/Flickr built-ins, original N9RepoMirror (TLS), Inception (superseded by Aegis-install).
- Stock browser on heavy modern sites even with TLS patch; Gmail/Outlook login flows that require modern JS/OAuth.
- Maemo Leste N9 image from 2021 (needs the 2026 community rebuilds above).

---

## 13. Transferring files to/from the N9

| Method | How | Best for |
|---|---|---|
| **USB mass storage** | Plug USB cable → on phone choose **Use as mass storage** → phone appears as drive ("Nokia N9"); files go to `MyDocs` (root = `/home/user/MyDocs`, e.g. `Downloads/`). Prefer USB 2.0 port / good cable. | Any file, bulk transfers, no setup |
| **Bluetooth** | Pair PC ↔ N9, send file via OBEX (macOS: Bluetooth File Exchange; Linux: `bluetooth-sendto`); accept on phone, tap the notification. | Single small files, `.deb` |
| **SSH / SCP** (Dev Mode) | Wi-Fi: `scp file user@<phone-ip>:/home/user/MyDocs/` · USB **SDK mode**: phone = `192.168.2.15` (host `usb0` = `192.168.2.14`), user `developer` / password from SDK Connectivity (docs: `ssh developer@192.168.2.15`). Old sshd may need legacy options: `scp -O -o KexAlgorithms=+diffie-hellman-group1-sha1 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa …`. Or `n9 setup/send --device <ip>` from mpwsh/n9-build. | Dev/CI deploys, scripts |
| **Local HTTP server** (recommended "web hosting") | On PC: `python3 -m http.server 8000 --directory ~/n9share`; on N9 browser open `http://<PC-LAN-IP>:8000/`. Plain HTTP = works without TLS patch. | On-device downloads of your own files |
| **Existing N9 mirrors** | `wunderwungiel.pl/MeeGo/` (+ `/MeeGo/openrepos/`, `/MeeGo/Repository`, `/MeeGo/apt-repo/`), `n9.mpw.sh` (packages/firmware/docs), `openrepos.net` (via MeeShop GUI/MeeShop). | Packages already mirrored / publishing your `.deb` |
| **Public file hosts** | Plain direct-link hosts work on stock browser only if **HTTP** or after the **TLS 1.2 patch**; most (GitHub Releases, archive.org, catbox.moe, file.io, temp.sh, gofile) are HTTPS TLS 1.2+ and JS-heavy landing pages fail. Avoid Drive/Dropbox/Mega/WeTransfer on-device. | Sharing over internet |
| **Telegram** | Upload to a channel/saved messages; download on N9 via MeeGram (or MPGram web). | Passing `.deb` to phone/community |
| **Self-hosted HTTP** | Cheap VPS/RPi + nginx or `python3 -m http.server` on port 80 → `http://host/file.deb` works on unpatched N9 browser. | Permanent public plain-HTTP links |

Installing after transfer: enable `Settings → Applications → Installations → Allow installations from non-Store sources`; tap the `.deb` (notification / File Manager) or in Terminal: `cd /home/user/MyDocs && devel-su` → `aegis-dpkg -i file.deb` (Aegis hack) or `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i file.deb`. Browser downloads land in `MyDocs/Downloads` (tap the completed-download notification). No microSD slot on the N9.

---

## 14. Wi-Fi "Can't authenticate" on the N9

The N9 only knows WPA/WPA2-Personal (and WPA2-Enterprise); it has **no WPA3**, no PMF-required, no Wi-Fi 6/6E/7. Almost all "can't authenticate" cases are router-side security settings or a stale saved network.

**Router (try first):**
- Security = **WPA2-Personal (AES/CCMP) only**. Not WPA3, not "WPA2/WPA3 mixed/transition", not WPA/WPA2 mixed + TKIP. No WEP.
- 802.11w / PMF = **Off** (or optional); WPS = Off; MAC filtering = Off; band steering / Smart Connect = Off.
- Give 2.4 GHz and 5 GHz **separate SSIDs**; try the 2.4 GHz one. 802.11 mode = **b/g/n mixed** (not ax-only / "Wi-Fi 6 only"); fixed channel 1/6/11.
- SSID: plain ASCII, no emoji/non-ASCII/trailing space; passphrase 8–20 ASCII letters/digits (avoid odd symbols).

**Phone:**
- Toggle Wi-Fi off/on, then airplane mode on/off, then reboot the N9.
- Forget the network: **Settings → Internet connection → Edit networks** → long-press the network → remove; or via status menu → Wi-Fi list. Re-add by typing the passphrase (don't rely on auto-join).
- Hidden SSID: don't use one (or choose "Hidden WLAN" and type SSID exactly).
- Wrong date/time only matters for certificate-based (Enterprise) Wi-Fi → fix Settings → Time and date.
- Enterprise/eduroam: PEAP + MSCHAPv2, manual username `user@realm`, anonymous identity, cert validation off or install the CA cert; if RADIUS needs TLS 1.2+, install the TLS 1.2 patch first (§4). Easiest workaround: modern phone hotspot or travel router in WPA2-PSK mode.
- Logs (Developer Mode + "Logging" bundle): `logread -f` / `dmesg | tail` while retrying — look for `wpa_supplicant: WPA: 4-Way Handshake failed`, `auth_failures`, `deauth reason`.
- Saved networks live in GConf: `gconftool-2 -R /system/osso/connectivity/IAP` (list). Last resort reset (wipes saved networks AND APNs — back up first): `gconftool-2 -R /system/osso/connectivity > /home/user/MyDocs/conn-backup.txt`, then `gconftool-2 --recursive-unset /system/osso/connectivity/IAP` and reboot.
- Hardware sanity: turn Bluetooth off while testing (shares 2.4 GHz radio); check that another device can join the same SSID.

---

## 15. Agent skills in this workspace (`.opencode/skills/`)

| Skill ID | Name | What it does |
|---|---|---|
| `n9-build` | N9 Harmattan Build (Qt 5 + TLS 1.3) | Build/package/deploy Qt 5.15 Harmattan apps (`zsavajji/qt5-harmattan`), SDK setup, `com.nokia.meego 2.0` + mt-components, **WebMee modern web engine (WPE WebKit 2.44.4)**, Aegis credentials, armel `.deb` packaging, **TLS 1.3 (OpenSSL 3.5 built in)** + optional device TLS 1.2 patch + Qt 4 fallback. Ships `references/qt5-harmattan-developing.md`, `references/tls.md`, `references/best-practices.md` (power, performance, IPC, QML tips, shaders, GStreamer, settings/GConf, accounts, fonts, startup + full Developer Library map), `references/api-map.md` (API Topics/Libraries tree + Qt 4→Qt 5 availability matrix), `scripts/package-deb.sh`, `templates/hello-qt5/`. |
| `n9-design` | N9 Harmattan Design (UX & UI) | Harmattan swipe model, screen anatomy, 480×854 layouts, typography/colour/**iconography**, states, motion/haptics, SGX530 performance budgets, design workflow + 31-point review checklist. Ref detail: `ux-guidelines.md`, `typography-and-visual.md`, `iconography.md`, `patterns-and-copy.md`, `core-ui-framework.md`, `components-and-patterns.md`, `visual-aesthetic.md` (aesthetic learned from the real screenshots/PDFs), `coreui-toolkit.md` (CoreUI 1.6 AI boards + Nokia Pure Text), `checklists.md`. |

Usage: OpenCode discovers them automatically in this directory (mention `@n9-build` / `@n9-design` or just describe the task). To make them global, copy the folders to `~/.config/opencode/skills/`.
