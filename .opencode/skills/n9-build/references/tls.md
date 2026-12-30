# TLS on the Nokia N9 — Qt 5 (TLS 1.3), device patch, Qt 4 fallback

## A. Qt 5 apps: TLS 1.3 for free (default, do this)

`qt5-harmattan` ships its own **OpenSSL 3.5** inside `/opt/qt5` and QtNetwork negotiates
**TLS 1.3 / TLS 1.2**. Trust: current Mozilla roots in `/opt/qt5/ssl/certs`, then the phone's
own certificate store (including user-installed certs).

Requirements:
- qmake: `QT += network`; CMake: `find_package(Qt5 5.15 REQUIRED COMPONENTS Network)` and link
  `Qt5::Network`; QML: `import QtNetwork 5.15` only if the app uses it from QML.
- Never bundle OpenSSL 1.0.2u / `libQtNetwork.so.4` with a Qt 5 app. Never rely on the system
  `/usr/lib/libQtNetwork.so.4` from a Qt 5 binary.

Startup diagnostic (C++):

```cpp
#include <QSslSocket>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QUrl>
#include <QDebug>

qDebug() << "TLS library:" << QSslSocket::sslLibraryVersionString()
         << "supportsSsl:" << QSslSocket::supportsSsl();

auto *nam = new QNetworkAccessManager(&app);
QObject::connect(nam, &QNetworkAccessManager::finished, [](QNetworkReply *r) {
    qDebug() << r->url() << "status:" << r->attribute(QNetworkRequest::HttpStatusCodeAttribute)
             << "protocol:" << r->sslConfiguration().sessionProtocol()
             << "cipher:" << r->sslConfiguration().sessionCipher().name()
             << "error:" << r->error();
});
nam->get(QNetworkRequest(QUrl(QStringLiteral("https://example.com/"))));
```

Expected on a healthy N9: `TLS library: OpenSSL 3.5.x`, HTTP 200, protocol `TlsV1_3` (or
`TlsV1_2` against older servers), no `QSslError`.

QML side: `XMLHttpRequest` with `https://` URLs uses the same QtNetwork stack.
Check certificate errors only for diagnostics (`reply->sslErrors()` / `QSslError`), never
ship `ignoreSslErrors()` unconditionally.

## B. Device-side TLS 1.2 patch (WunderWungiel v0.0.2) — optional, system Qt 4/curl only

For system Qt 4 apps (`libqt4-network`), `libcurl3` (apt-get), etc. **Not needed by Qt 5 apps.**
Adds no TLS 1.3 (OpenSSL 1.0.2u from Dec 2019) and uses CA certs from Feb 2024.

- Guide: <https://wunderwungiel.pl/MeeGo/guides/tls-1-2-patch/>
- Download: <https://wunderwungiel.pl/MeeGo/files/TLS%201.2%20for%20N9.tar.gz>
  - size **21,317,056** bytes
  - sha256 `6881bd4e1b899d8fbf37407e234dc1479c81db908d6a8381ede46efd298358a6`
- Contents (top level): `README.txt`, `wunderw-perl-opt_5.38.0-1_armel.deb` (Perl 5.38 for optify),
  `openssl-local_1.0.2u_armel.deb` (OpenSSL 1.0.2u to `/usr/local/ssl`), `packages/`:
  `libqt4-network_4.7.4~git20120327-0maemo1+0m8_armel.deb`,
  `libcurl3_7.21.0-1maemo4+0m6_armel.deb`, `libsasl2-2`, `libsasl2-modules`, `libcryptsetup0`,
  `cryptsetup`, `libaccounts-glib0`, `libaccounts-glib-tools`, `libaegis-crypto1`,
  `aegis-crypto-tools`, `libaegis-certman0`, `aegis-certman-tools`, `aegis-certman-common-ca`,
  `libsignoncrypto-qt`.
- **Requirements:** PR 1.3 only. Use `aegis-dpkg -i` or
  `AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i`. Never plain `dpkg -i` on stock Aegis.
- **Order (from README.txt):**
  1. `wunderw-perl-opt_5.38.0-1_armel.deb`
  2. `openssl-local_1.0.2u_armel.deb`
  3. `packages/*.deb`
  4. optional reboot
- Uninstall (README, untested): reinstall originals
  `aegis-apt-get install --reinstall libsignoncrypto-qt libsasl2-modules libsasl2-2 libqt4-network libcryptsetup0 libaegis-crypto1 libaegis-certman0 libaccounts-glib0 libaccounts-glib-tools cryptsetup aegis-crypto-tools aegis-certman-tools aegis-certman-common-ca`;
  reboot; `apt-get remove openssl-local`; `rm -r /usr/local/ssl`.
- Safety: verify sha256 before extracting; never run on a phone without explicit user approval;
  it is orthogonal to `/opt/qt5` (Qt 5 keeps its own OpenSSL 3.5).

Script sketch (approval-gated):

```sh
# on the build host
curl -L -o tls12.tar.gz 'https://wunderwungiel.pl/MeeGo/files/TLS%201.2%20for%20N9.tar.gz'
echo '6881bd4e1b899d8fbf37407e234dc1479c81db908d6a8381ede46efd298358a6  tls12.tar.gz' | sha256sum -c
mkdir -p tls12 && tar xzf tls12.tar.gz -C tls12
cd 'tls12/TLS 1.2 for N9'
scp -r . user@<phone>:/home/user/MyDocs/tls12/
ssh user@<phone> 'cd /home/user/MyDocs/tls12 && devel-su sh -c "
  AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i wunderw-perl-opt_5.38.0-1_armel.deb &&
  AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i openssl-local_1.0.2u_armel.deb &&
  AEGIS_FIXED_ORIGIN=com.nokia.maemo dpkg -i packages/*.deb"'
```
(If the Aegis-install hack is installed, `aegis-dpkg -i` can replace the env-var form. Verify
PR 1.3 on the phone first via Settings → About phone or `flasher -i`.)

Verification on device: `curl --version` / `curl -v --tlsv1.2 https://example.com` (after patch),
or from a Qt 4 app using `QSslSocket::supportsSsl()` + HTTPS request. Qt 5 app verification is
the Qt 5 diagnostic in §A (unaffected by the device patch).

## C. Qt 4 app fallback — bundle TLS 1.2 inside the app

Only for legacy Qt 4.7.4 apps. Full guide: `references/qt4-tls12-bundling-guide.md` (bundled in this skill). Summary:

- Cross-compile OpenSSL 1.0.2u for armel (`--prefix=/opt/<app>`, `--openssldir=/opt/<app>/ssl`).
- Take a TLS-1.2-enabled `libQtNetwork.so.4.7.4` from WunderWungiel's patch package
  (`libqt4-network_…armel.deb`) or rebuild `qt4-x11` `src/network` with TLS 1.2 enabled.
- Install `libcrypto.so.1.0.0`, `libssl.so.1.0.0`, `libQtNetwork.so.4.7.4` into
  `/opt/<app>/lib/`, symlink `libQtNetwork.so.4`, embed `-Wl,-rpath,/opt/<app>/lib
  -Wl,--enable-new-dtags`; app `postinst` creates symlink.
- Bundle a current Mozilla `cacert.pem` in resources and call
  `QSslSocket::addDefaultCaCertificates(...)` + `QSslConfiguration::defaultConfiguration()`
  with `QSsl::AnyProtocol`.
- Verify with `ldd /opt/<app>/bin/<app> | grep -E 'ssl|crypto|QtNetwork'` → must show
  `/opt/<app>/lib/…`.

Do **not** combine §C with Qt 5 builds.
