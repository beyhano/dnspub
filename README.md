# dnsrust Releases

Public binary distribution repository for **dnsrust** (high-performance Rust DNS server, ad-blocker, local split-horizon resolver, and management dashboard).

## Prebuilt Binaries

All Linux releases are **fully static `musl` binaries** with zero runtime library dependencies (compatible with Alpine, Debian, Ubuntu, Fedora, Arch, OpenWrt, and minimal containers):

- `linux-x86_64.tar.gz` — 64-bit Intel/AMD Linux (static `musl`)
- `linux-aarch64.tar.gz` — 64-bit ARM Linux (Raspberry Pi 3/4/5, ARM VPS, static `musl`)
- `linux-armv7.tar.gz` — 32-bit ARMv7 hard-float Linux (Raspberry Pi 2/3/Zero 2, static `musl`)
- `linux-i686.tar.gz` — 32-bit x86 Linux (static `musl`)
- `windows-x86_64.zip` — 64-bit Windows
- `SHA256SUMS.txt` — mandatory SHA-256 verification manifest

## Quick Linux Install (systemd & Alpine OpenRC)

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
```

Install with custom version or ports:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --version latest --dns-port 5300 --http-port 8080
```

Uninstall (preserves `/etc/dnsrust` and `/var/lib/dnsrust`; add `--purge` to delete all data):

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --uninstall
```

## Manual Install (Alpine / Containers / Non-systemd)

Download the archive matching your CPU architecture from [GitHub Releases](https://github.com/beyhano/dnspub/releases), verify against `SHA256SUMS.txt`, extract, and run `./dnsrust`.
