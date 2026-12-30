# Bundling TLS 1.2 into a Qt 4 / QML App for Nokia N9 (MeeGo Harmattan)

This guide explains how to bundle **OpenSSL 1.0.2u**, a patched **`libQtNetwork.so.4`**, and up-to-date **Root CA certificates** directly inside your Nokia N9 `.deb` package (`/opt/<your-app>/lib/`). This allows `QNetworkAccessManager` and QML `XMLHttpRequest` to connect to modern HTTPS endpoints using TLS 1.2 on stock PR 1.3 devices without requiring system-wide modifications.

---

## Why Stock Harmattan Fails on Modern HTTPS

1. **Outdated System OpenSSL:** MeeGo 1.2 Harmattan ships with an older OpenSSL 1.0.0 release that only supports up to TLS 1.0.
2. **Qt 4.7.4 SSL Restrictions:** Harmattan's `libQtNetwork.so.4.7.4` disables TLS 1.2 negotiation in its `QSslSocket` OpenSSL backend and is ABI-incompatible with OpenSSL 1.1.x or 3.x.
3. **Expired Root Certificates:** Stock `/etc/ssl/certs/` lacks modern root CAs (such as ISRG Root X1 for Let's Encrypt), causing `sslErrors()` even after TLS 1.2 is enabled.

---

## Step 1: Cross-Compile OpenSSL 1.0.2u for Harmattan (`armel`)

OpenSSL 1.0.2u is the final 1.0.x release that supports TLS 1.2 while preserving the `1.0.0` SONAME expected by Qt 4.7.

Using the Harmattan MADDE toolchain (`arm-none-linux-gnueabi`), compile OpenSSL 1.0.2u with an isolated `/opt/<your-app>` prefix:

```bash
export PATH=/path/to/Madde/toolchains/arm-2009q3-67-arm-none-linux-gnueabi-x86_64/bin:$PATH
export CROSS_COMPILE=arm-none-linux-gnueabi-

./Configure linux-armv4 shared \
  --prefix=/opt/yourapp \
  --openssldir=/opt/yourapp/ssl \
  -march=armv7-a -mtune=cortex-a8 -mfpu=neon -mfloat-abi=softfp

make depend
make -j$(nproc)
make INSTALL_PREFIX=/path/to/staging install_sw
```

Copy the resulting shared libraries (`libssl.so.1.0.0` and `libcrypto.so.1.0.0`) into your project's `libs/` directory.

---

## Step 2: Obtain a TLS 1.2-Enabled `libQtNetwork.so.4.7.4`

Choose one of the following two methods to provide a `QtNetwork` library that negotiates TLS 1.2:

### Option A: Extract from the Community TLS 1.2 Patch (Fastest)
1. Download the community TLS 1.2 `.deb` package for Nokia N9 (Wunder Wungiel's TLS 1.2 patch).
2. Extract the archive contents on your build machine:
   ```bash
   dpkg-deb -x tls12-patch.deb ./extracted_patch
   ```
3. Copy `libQtNetwork.so.4.7.4` (and optionally its pre-built `libssl.so.1.0.0` / `libcrypto.so.1.0.0`) into your project's `libs/` folder.

### Option B: Patch and Rebuild `QtNetwork` from Harmattan Source
1. Obtain Nokia's Harmattan Qt 4.7.4 source package (`qt4-x11`).
2. In `src/network/ssl/qsslsocket_openssl.cpp`, update the SSL context initialization so `QSsl::AnyProtocol` and `QSsl::SecureProtocols` do not set `SSL_OP_NO_TLSv1_2` and allow `SSLv23_client_method()` to negotiate TLS 1.2.
3. Compile `src/network` against your OpenSSL 1.0.2u headers and copy `libQtNetwork.so.4.7.4` into your project's `libs/` folder.

---

## Step 3: Configure Your `.pro` File for Bundling and `rpath`

Update your `qmake` project file (`.pro`) to install your bundled libraries into `/opt/yourapp/lib` and embed `-rpath` into your executable so the dynamic linker loads your bundled `.so` files before `/usr/lib/`:

```qmake
TARGET = yourapp
PREFIX = /opt/yourapp

# Bundle patched QtNetwork & OpenSSL 1.0.2u
bundled_libs.path = $$PREFIX/lib
bundled_libs.files = \
    $$PWD/libs/libcrypto.so.1.0.0 \
    $$PWD/libs/libssl.so.1.0.0 \
    $$PWD/libs/libQtNetwork.so.4.7.4

# Create SONAME symlinks during build
QMAKE_POST_LINK += ln -sf libQtNetwork.so.4.7.4 $$OUT_PWD/libQtNetwork.so.4

# Force binary to resolve shared libraries from /opt/yourapp/lib first
QMAKE_LFLAGS += -Wl,-rpath,$$PREFIX/lib -Wl,--enable-new-dtags

INSTALLS += bundled_libs
```

---

## Step 4: Debian Packaging (`debian/rules` and `debian/postinst`)

Ensure `dpkg-shlibdeps` does not fail when scanning your bundled libraries and that required `.so` symlinks exist on the target device after installation.

### `debian/rules`
Override `dh_shlibdeps` to include your bundled library folder in the search path:

```makefile
override_dh_shlibdeps:
	dh_shlibdeps -l$(CURDIR)/debian/yourapp/opt/yourapp/lib
```

### `debian/postinst`
Create the `libQtNetwork.so.4` symlink upon package installation:

```sh
#!/bin/sh
set -e

if [ "$1" = "configure" ]; then
    ln -sf /opt/yourapp/lib/libQtNetwork.so.4.7.4 /opt/yourapp/lib/libQtNetwork.so.4
fi

exit 0
```

Make sure `debian/postinst` has executable permissions (`chmod +x debian/postinst`).

---

## Step 5: Bundle Modern Root CA Certificates in C++

Embed a current Mozilla CA bundle (`cacert.pem`) inside your Qt resource file (`resources.qrc`) and register it at application startup before creating any `QNetworkAccessManager` or QML view.

1. Place `cacert.pem` inside your project (e.g., `certs/cacert.pem`) and add it to `resources.qrc`:
   ```xml
   <RCC>
       <qresource prefix="/certs">
           <file>certs/cacert.pem</file>
       </qresource>
   </RCC>
   ```

2. Load the certificates and enforce `QSsl::AnyProtocol` in `main.cpp`:
   ```cpp
   #include <QApplication>
   #include <QSslSocket>
   #include <QSslConfiguration>
   #include <QSslCertificate>
   #include <QFile>

   int main(int argc, char *argv[])
   {
       QApplication app(argc, argv);

       // Load bundled Root CA certificates
       QFile certFile(":/certs/cacert.pem");
       if (certFile.open(QIODevice::ReadOnly)) {
           QList<QSslCertificate> certs = QSslCertificate::fromDevice(&certFile, QSsl::Pem);
           QSslSocket::addDefaultCaCertificates(certs);
           certFile.close();
       }

       // Allow OpenSSL 1.0.2u to negotiate TLS 1.2
       QSslConfiguration sslConfig = QSslConfiguration::defaultConfiguration();
       sslConfig.setProtocol(QSsl::AnyProtocol);
       QSslConfiguration::setDefaultConfiguration(sslConfig);

       // Initialize QML DeclarativeView / QNetworkAccessManager here...
       return app.exec();
   }
   ```

---

## Step 6: Verify on the Nokia N9

After installing your `.deb` package on the N9, connect over SSH and verify that your binary resolves the bundled libraries rather than the stock system libraries:

```bash
ldd /opt/yourapp/bin/yourapp | grep -E "ssl|crypto|QtNetwork"
```

Expected output:
```text
libQtNetwork.so.4 => /opt/yourapp/lib/libQtNetwork.so.4
libssl.so.1.0.0 => /opt/yourapp/lib/libssl.so.1.0.0
libcrypto.so.1.0.0 => /opt/yourapp/lib/libcrypto.so.1.0.0
```
