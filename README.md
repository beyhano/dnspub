# dnsrust Releases

Public binary distribution and installer repository for **dnsrust** — a high-performance, zero-unsafe Rust DNS server, ad/tracker blocker, local split-horizon resolver, optional IPv4 DHCP server, and embedded web dashboard (**EN / TR / DE**) supporting **UDP, TCP, DNS-over-TLS (DoT), DNS-over-QUIC (DoQ), and DNS-over-HTTPS (DoH)**.

## Quick Linux Install (`systemd` & Alpine `OpenRC`)

Works with POSIX `/bin/sh` (`bash` is not required). Automatically detects CPU architecture, verifies `SHA256SUMS.txt`, creates a non-root `dnsrust` user, configures privileged port binding (`53`, `67/68`, `853`), and installs a `systemd` or Alpine `OpenRC` service:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
```

Install a specific release/channel or custom ports (for example, `latest` rolling pre-release or DNS port `5300`):

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --version latest --dns-port 5300 --http-port 8080
```

> **Port 53 note (Ubuntu/Debian):** If `systemd-resolved` is already listening on port `53`, either disable its stub listener or pass `--dns-port 5300`.

## First Run

1. Open the management dashboard at `http://<server-ip>:8080`.
2. Configure authentication (recommended) under **Settings → Security**, or pre-seed `ADMIN_USERNAME` / `ADMIN_PASSWORD` in `/etc/dnsrust/dnsrust.env`.
3. Point your router or devices to `<server-ip>` as their DNS server (or enable the built-in **DHCP** tab — includes automatic UDP 68 Rogue DHCP conflict protection).
4. *(Optional)* Switch `DATABASE_URL` in `/etc/dnsrust/dnsrust.env` from SQLite (WAL mode by default) to `postgres://` or `mysql://` for multi-million query-log retention.

## How to Update

### Option 1: One-Click Self-Update from the Web Panel (Recommended)

1. Open `http://<server-ip>:8080` → **Settings → System & Remote Updates**.
2. Choose your channel (`stable` or `latest`) and click **Check for Updates**.
3. Click **Apply Update** — `dnsrust` downloads the matching package from `beyhano/dnspub`, verifies `SHA256SUMS.txt`, atomically swaps the binary, and restarts automatically.

### Option 2: CLI Upgrade

Re-run the installer command. Your configuration (`/etc/dnsrust/dnsrust.env`) and database (`/var/lib/dnsrust/`) are preserved:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
```

Switch to the rolling `latest` pre-release build:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --version latest
```

## Configuration, Service & Logs (Linux)

| Item | Path |
|------|------|
| Environment Config | `/etc/dnsrust/dnsrust.env` |
| Data & SQLite DB | `/var/lib/dnsrust/` |
| Binary & Symlink | `/opt/dnsrust/dnsrust` → `/usr/local/bin/dnsrust` |
| Systemd Unit | `/etc/systemd/system/dnsrust.service` |
| OpenRC Service & Log (Alpine) | `/etc/init.d/dnsrust` · `/var/log/dnsrust.log` |

**Debian / Ubuntu / Fedora / Arch / Raspberry Pi OS (`systemd`):**
```sh
sudo systemctl status dnsrust
sudo systemctl restart dnsrust
sudo journalctl -u dnsrust -f
```

**Alpine Linux (`OpenRC`):**
```sh
sudo rc-service dnsrust status
sudo rc-service dnsrust restart
tail -f /var/log/dnsrust.log
```

## Uninstall (Linux)

Removes the service and binary while keeping `/etc/dnsrust` and `/var/lib/dnsrust`:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --uninstall
```

Remove everything including configuration, database, and service user:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --uninstall --purge
```

## Windows Installation

1. Download `dnsrust-<tag>-windows-x86_64.zip` and `SHA256SUMS.txt` from [GitHub Releases](https://github.com/beyhano/dnspub/releases).
2. Verify the archive checksum and extract:
   ```powershell
   Get-FileHash dnsrust-<tag>-windows-x86_64.zip -Algorithm SHA256
   ```
3. Copy `.env.example` to `.env`, adjust ports if needed, and run `dnsrust.exe`.
4. Open `http://127.0.0.1:8080`. One-click self-update from **Settings → System & Remote Updates** works out of the box (`UPDATE_RESTART_MODE=respawn`).

## Prebuilt Binaries & Manual Install

All Linux releases are **fully static `musl` binaries** with zero runtime library dependencies (compatible with Alpine, Debian, Ubuntu, Fedora, Rocky/Alma, Arch, Raspberry Pi OS, OpenWrt, and minimal containers).

| Platform | Archive |
|----------|---------|
| Linux x86_64 (64-bit Intel/AMD, static `musl`) | `dnsrust-<tag>-linux-x86_64.tar.gz` |
| Linux ARM64 (Raspberry Pi 3/4/5, ARM VPS, static `musl`) | `dnsrust-<tag>-linux-aarch64.tar.gz` |
| Linux ARMv7 (32-bit ARM hard-float, static `musl`) | `dnsrust-<tag>-linux-armv7.tar.gz` |
| Linux i686 (32-bit x86, static `musl`) | `dnsrust-<tag>-linux-i686.tar.gz` |
| Windows x86_64 (64-bit standalone `.exe`) | `dnsrust-<tag>-windows-x86_64.zip` |
| Checksums | `SHA256SUMS.txt` |

Manual / container install: download the archive matching your CPU architecture from [GitHub Releases](https://github.com/beyhano/dnspub/releases), verify with `sha256sum -c SHA256SUMS.txt`, extract, copy `.env.example` to `.env`, and run `./dnsrust`.

## Changelog / Sürüm Geçmişi

- **English:** [CHANGELOG.md](CHANGELOG.md)
- **Türkçe:** [CHANGELOG.tr.md](CHANGELOG.tr.md)
- **Release Notes:** [GitHub Releases](https://github.com/beyhano/dnspub/releases)
