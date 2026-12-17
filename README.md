# Static PHP 8.6.0 Binaries for macOS (Apple Silicon & Intel)

Self-contained, static **PHP 8.6.0** (`cli` + `php-fpm`, Zend OPcache v8.6.0, 48+ bundled extensions) for both **Apple Silicon (`arm64` / `aarch64`)** and **Intel (`x86_64`)** Macs.

- **Zero Homebrew dependencies**: No `libicu`, `openssl`, or `pcre2` dylib breakage when running `brew upgrade`.
- **SHA-256 verified**: Every download is cryptographically verified before extraction.
- **Side-by-side friendly**: Installs cleanly into `~/.php86` without touching your system or Homebrew PHP.

---

## Quick Install (1 Line)

```bash
curl -fsSL https://raw.githubusercontent.com/robelsust/macos-php-86-static/main/install.sh | bash
```

To install into a custom directory:

```bash
PHP86_INSTALL_DIR=/opt/php86 curl -fsSL https://raw.githubusercontent.com/robelsust/macos-php-86-static/main/install.sh | bash
```

Then verify:

```bash
~/.php86/bin/php -v
~/.php86/sbin/php-fpm -v
~/.php86/bin/php -m
```

---

## Included Extensions (48+ Core Modules)

`bcmath`, `bz2`, `calendar`, `ctype`, `curl`, `dom`, `exif`, `fileinfo`, `filter`, `gd`, `iconv`, `intl`, `mbstring`, `mysqli`, `mysqlnd`, `openssl`, `pcntl`, `pdo`, `pdo_mysql`, `pdo_pgsql`, `pdo_sqlite`, `phar`, `posix`, `readline`, `session`, `simplexml`, `soap`, `sockets`, `sodium`, `sqlite3`, `tokenizer`, `xml`, `xmlreader`, `xmlwriter`, `xsl`, `zip`, `zlib`, and **Zend OPcache v8.6.0**.

---

## Verified Release Archives & SHA-256 Checksums

| Architecture | SAPI | Download URL | SHA-256 |
|---|---|---|---|
| **Apple Silicon (`aarch64`)** | `php` (CLI) | `https://stratosapp.dev/download/php/php-8.6.0-cli-macos-aarch64.tar.gz` | `66157602aa49b70f71e9ca070ece10f1573600fd4264a842b20af4f95e085783` |
| **Apple Silicon (`aarch64`)** | `php-fpm` | `https://stratosapp.dev/download/php/php-8.6.0-fpm-macos-aarch64.tar.gz` | `eefe3caa96d13c2e5f10a766a28c432b845dad4d06461e3754f09171228fb23e` |
| **Intel (`x86_64`)** | `php` (CLI) | `https://stratosapp.dev/download/php/php-8.6.0-cli-macos-x86_64.tar.gz` | `2059f612b8797be9d2af7862b804cc3d9abaa7aeef2ceb610d35f680bcdb3ebc` |
| **Intel (`x86_64`)** | `php-fpm` | `https://stratosapp.dev/download/php/php-8.6.0-fpm-macos-x86_64.tar.gz` | `1577db5ff4c13255168ba742dc543f3af963bb8a7b6ce1d941e5e93972ebb683` |

---

## How These Binaries Were Built

Compiled from [`static-php-cli` v3](https://github.com/crazywhalecc/static-php-cli) on GitHub Actions macOS runners (`macos-15` & `macos-15-intel`).

To fix Intel (`macos-x86_64`) link failures against OpenSSL 4.x (`Undefined symbols: _ENGINE_by_id` caused by Homebrew's `/usr/local/include/openssl/engine.h` leaking into `libcurl`'s `openssl.c`), we patched `src/Package/Target/curl.php` and opened the upstream fix at [crazywhalecc/static-php-cli#1343](https://github.com/crazywhalecc/static-php-cli/pull/1343). Full debugging write-up [here](https://dev.to/stratos_mac/how-we-built-static-php-860-binaries-for-apple-silicon-intel-macos-and-fixed-an-openssl-4--57pl).

---

## Prefer a Native macOS GUI?

These binaries are built and hosted by [Stratos](https://stratosapp.dev) — a native Swift macOS local dev stack (free core tier, zero Docker VM) that runs PHP 8.0–8.6.0 side-by-side on isolated PHP-FPM Unix sockets with automatic HTTPS `.test` domains, MailCatcher, and MySQL/PostgreSQL/Redis.

## License

MIT — PHP itself is licensed under the [PHP License v3.01](https://www.php.net/license/3_01.txt).
