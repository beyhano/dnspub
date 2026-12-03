# dnsrust Releases

Public binary distribution repository for **dnsrust** — a high-performance Rust DNS server, ad/tracker blocker, local split-horizon resolver, optional DHCP server, and web management dashboard supporting **UDP, TCP, DNS-over-TLS (DoT), DNS-over-QUIC (DoQ), and DNS-over-HTTPS (DoH)**.

## Prebuilt Binaries

All Linux releases are **fully static `musl` binaries** with zero runtime library dependencies (compatible with Alpine, Debian, Ubuntu, Fedora, Rocky/Alma, Arch, Raspberry Pi OS, OpenWrt, and minimal containers):

- `linux-x86_64.tar.gz` — 64-bit Intel/AMD Linux (static `musl`)
- `linux-aarch64.tar.gz` — 64-bit ARM Linux (Raspberry Pi 3/4/5, ARM VPS, static `musl`)
- `linux-armv7.tar.gz` — 32-bit ARMv7 hard-float Linux (Raspberry Pi 2/3/Zero 2, static `musl`)
- `linux-i686.tar.gz` — 32-bit x86 Linux (static `musl`)
- `windows-x86_64.zip` — 64-bit Windows
- `SHA256SUMS.txt` — mandatory SHA-256 verification manifest

## Quick Linux Install (`systemd` & Alpine `OpenRC`)

Works with POSIX `/bin/sh` (`bash` is not required). Automatically detects CPU architecture, verifies `SHA256SUMS.txt`, creates a non-root `dnsrust` user, configures privileged port-53 binding, and installs a `systemd` or Alpine `OpenRC` service:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
```

Install a specific release/channel or custom ports (for example, `latest` pre-release or port `5300`):

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --version latest --dns-port 5300 --http-port 8080
```

## How to Update

### Option 1: One-Click Self-Update from the Web Panel (Recommended)
1. Open the management dashboard at `http://<server-ip>:8080`.
2. Go to **Settings → System & Remote Updates**.
3. Select your release channel (`stable` or `latest`) and click **Check for Updates**.
4. Click **Apply Update** — `dnsrust` downloads the matching architecture package from `beyhano/dnspub`, verifies its SHA-256 checksum against `SHA256SUMS.txt`, atomically swaps the binary, and restarts automatically.

### Option 2: CLI Upgrade
Re-run the installer command. Your configuration (`/etc/dnsrust/dnsrust.env`) and database (`/var/lib/dnsrust/`) are preserved:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
```

To switch to the rolling `latest` pre-release build:

```sh
curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh -s -- --version latest
```

## Configuration, Service & Logs (Linux)

- **Environment config:** `/etc/dnsrust/dnsrust.env`
- **Data & SQLite DB:** `/var/lib/dnsrust/`
- **Binary:** `/opt/dnsrust/dnsrust` (symlinked to `/usr/local/bin/dnsrust`)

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
2. Verify the archive checksum (`Get-FileHash dnsrust-<tag>-windows-x86_64.zip -Algorithm SHA256`) and extract.
3. Copy `.env.example` to `.env`, adjust ports if needed, and run `dnsrust.exe`.
4. Open `http://127.0.0.1:8080`. One-click self-update from **Settings → System & Remote Updates** works out of the box (`UPDATE_RESTART_MODE=respawn`).

## Manual Install (Containers / Other Init Systems)

Download the archive matching your CPU architecture from [GitHub Releases](https://github.com/beyhano/dnspub/releases), verify against `SHA256SUMS.txt`, extract, copy `.env.example` to `.env`, and run `./dnsrust`.
