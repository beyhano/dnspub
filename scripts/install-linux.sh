#!/bin/sh
set -eu

# dnsrust Universal Linux Installer & Upgrader (POSIX sh)
# Installs prebuilt static musl (x86_64 / aarch64 / armv7 / i686) binary from GitHub Releases
# with mandatory SHA-256 verification. Supports systemd (Debian/Ubuntu/etc.)
# and OpenRC (Alpine Linux) automatically.
#
# Quick install:
#   curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo sh
#
# Options (via env vars or flags):
#   --version <vX.Y.Z|stable|latest>   Release to install (default: stable)
#   --dns-port <port>                  DNS UDP/TCP port (default: 53)
#   --http-port <port>                 Admin UI & DoH port (default: 8080)
#   --uninstall                        Stop service and remove binary/unit (keeps config & DB)
#   --purge                            Used with --uninstall to also remove /etc/dnsrust and /var/lib/dnsrust

REPO="${DNSRUST_REPO:-beyhano/dnspub}"
VERSION="${DNSRUST_VERSION:-stable}"
DNS_PORT="${DNSRUST_DNS_PORT:-53}"
HTTP_PORT="${DNSRUST_HTTP_PORT:-8080}"
APP_DIR="${DNSRUST_APP_DIR:-/opt/dnsrust}"
DATA_DIR="${DNSRUST_DATA_DIR:-/var/lib/dnsrust}"
CONFIG_DIR="${DNSRUST_CONFIG_DIR:-/etc/dnsrust}"
SERVICE_USER="${DNSRUST_USER:-dnsrust}"
SYSTEMD_FILE="/etc/systemd/system/dnsrust.service"
OPENRC_FILE="/etc/init.d/dnsrust"
OPENRC_LOG="/var/log/dnsrust.log"
SYSCTL_FILE="/etc/sysctl.d/99-dnsrust.conf"
SYMLINK_PATH="/usr/local/bin/dnsrust"

UNINSTALL=0
PURGE=0
TMP_DIR=""

cleanup() {
  if [ -n "${TMP_DIR}" ] && [ -d "${TMP_DIR}" ]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT INT TERM

log() {
  printf '\033[1;34m[dnsrust]\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33m[dnsrust][warn]\033[0m %s\n' "$*" >&2
}

err() {
  printf '\033[1;31m[dnsrust][error]\033[0m %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage: sudo sh install-linux.sh [options]

Options:
  --version <stable|latest|vX.Y.Z>  Release tag or channel to install (default: stable)
  --dns-port <port>                 DNS UDP/TCP listen port (default: 53)
  --http-port <port>                HTTP management UI & DoH port (default: 8080)
  --uninstall                       Remove dnsrust service and binary (keeps data/config)
  --purge                           With --uninstall, also delete /etc/dnsrust and /var/lib/dnsrust
  -h, --help                        Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --version)
      [ $# -ge 2 ] || err "--version requires an argument"
      VERSION="$2"
      shift 2
      ;;
    --dns-port)
      [ $# -ge 2 ] || err "--dns-port requires an argument"
      DNS_PORT="$2"
      shift 2
      ;;
    --http-port)
      [ $# -ge 2 ] || err "--http-port requires an argument"
      HTTP_PORT="$2"
      shift 2
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    --purge)
      PURGE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      err "Unknown option: $1 (use --help for usage)"
      ;;
  esac
done

require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    err "Please run as root (e.g. with sudo or doas)."
  fi
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || err "Required command not found: $1"
}

has_systemd() {
  command -v systemctl >/dev/null 2>&1 && [ -d /run/systemd/system ]
}

has_openrc() {
  command -v rc-service >/dev/null 2>&1 && command -v rc-update >/dev/null 2>&1
}

create_service_user() {
  if id "${SERVICE_USER}" >/dev/null 2>&1; then
    return 0
  fi

  log "Creating system user '${SERVICE_USER}'..."
  _nologin="$(command -v nologin 2>/dev/null || true)"
  if [ -z "${_nologin}" ]; then
    if [ -x /sbin/nologin ]; then
      _nologin="/sbin/nologin"
    elif [ -x /usr/sbin/nologin ]; then
      _nologin="/usr/sbin/nologin"
    else
      _nologin="/bin/false"
    fi
  fi

  if command -v useradd >/dev/null 2>&1; then
    useradd --system --no-create-home --shell "${_nologin}" "${SERVICE_USER}"
  elif command -v adduser >/dev/null 2>&1; then
    if command -v addgroup >/dev/null 2>&1; then
      addgroup -S "${SERVICE_USER}" 2>/dev/null || true
      adduser -S -D -H -s "${_nologin}" -G "${SERVICE_USER}" "${SERVICE_USER}"
    else
      adduser -S -D -H -s "${_nologin}" "${SERVICE_USER}"
    fi
  else
    err "Neither useradd nor adduser found; cannot create user '${SERVICE_USER}'."
  fi
}

delete_service_user() {
  if ! id "${SERVICE_USER}" >/dev/null 2>&1; then
    return 0
  fi

  if command -v userdel >/dev/null 2>&1; then
    userdel "${SERVICE_USER}" 2>/dev/null || true
  elif command -v deluser >/dev/null 2>&1; then
    deluser "${SERVICE_USER}" 2>/dev/null || true
    if command -v delgroup >/dev/null 2>&1; then
      delgroup "${SERVICE_USER}" 2>/dev/null || true
    fi
  fi
}

do_uninstall() {
  require_root
  log "Stopping and removing dnsrust service..."

  if has_systemd; then
    systemctl stop dnsrust.service 2>/dev/null || true
    systemctl disable dnsrust.service 2>/dev/null || true
  fi
  if has_openrc; then
    rc-service dnsrust stop 2>/dev/null || true
    rc-update del dnsrust default 2>/dev/null || true
  fi

  rm -f "${SYSTEMD_FILE}" "${OPENRC_FILE}" "${SYMLINK_PATH}"
  rm -rf "${APP_DIR}"

  if has_systemd; then
    systemctl daemon-reload 2>/dev/null || true
  fi

  if [ "${PURGE}" -eq 1 ]; then
    log "Purging config (${CONFIG_DIR}) and data (${DATA_DIR})..."
    rm -rf "${CONFIG_DIR}" "${DATA_DIR}" "${OPENRC_LOG}" "${SYSCTL_FILE}"
    delete_service_user
  else
    log "Preserved config (${CONFIG_DIR}) and data (${DATA_DIR}). Re-run with --uninstall --purge to remove them."
  fi

  log "dnsrust uninstalled."
  exit 0
}

if [ "${UNINSTALL}" -eq 1 ]; then
  do_uninstall
fi

require_root
require_cmd curl
require_cmd tar
require_cmd sha256sum
require_cmd awk
require_cmd sed
require_cmd grep

ARCH="$(uname -m)"
case "${ARCH}" in
  x86_64|amd64)
    ASSET_SUFFIX="linux-x86_64.tar.gz"
    ;;
  aarch64|arm64)
    ASSET_SUFFIX="linux-aarch64.tar.gz"
    ;;
  armv7l|armv7|armhf)
    ASSET_SUFFIX="linux-armv7.tar.gz"
    ;;
  i386|i486|i586|i686|x86)
    ASSET_SUFFIX="linux-i686.tar.gz"
    ;;
  *)
    err "Unsupported Linux architecture '${ARCH}'. Prebuilt binaries target x86_64, aarch64, armv7, and i686."
    ;;
esac

resolve_tag() {
  if [ "${VERSION}" = "stable" ]; then
    _api_url="https://api.github.com/repos/${REPO}/releases/latest"
  elif [ "${VERSION}" = "latest" ]; then
    _api_url="https://api.github.com/repos/${REPO}/releases/tags/latest"
  else
    printf '%s\n' "${VERSION}"
    return 0
  fi

  if [ -n "${GITHUB_TOKEN:-}" ]; then
    _json="$(curl -fsSL \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      -H "Authorization: Bearer ${GITHUB_TOKEN}" \
      "${_api_url}")"
  else
    _json="$(curl -fsSL \
      -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" \
      "${_api_url}")"
  fi

  _tag="$(printf '%s\n' "${_json}" | sed -n 's/^[[:space:]]*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "${_tag}" ] || err "Failed to resolve release tag from ${_api_url}"
  printf '%s\n' "${_tag}"
}

detect_host_ip() {
  _ip=""
  if command -v hostname >/dev/null 2>&1; then
    _ip="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
  fi
  if [ -z "${_ip}" ] && command -v ip >/dev/null 2>&1; then
    _ip="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") {print $(i+1); exit}}' || true)"
  fi
  if [ -z "${_ip}" ] && command -v hostname >/dev/null 2>&1; then
    _ip="$(hostname -i 2>/dev/null | awk '{print $1}' || true)"
  fi
  if [ -z "${_ip}" ]; then
    _ip="127.0.0.1"
  fi
  printf '%s\n' "${_ip}"
}

TAG="$(resolve_tag)"
ARCHIVE_NAME="dnsrust-${TAG}-${ASSET_SUFFIX}"
BASE_DOWNLOAD_URL="https://github.com/${REPO}/releases/download/${TAG}"

TMP_DIR="$(mktemp -d)"
log "Downloading ${ARCHIVE_NAME} and SHA256SUMS.txt (${REPO} @ ${TAG})..."

curl -fsSL "${BASE_DOWNLOAD_URL}/${ARCHIVE_NAME}" -o "${TMP_DIR}/${ARCHIVE_NAME}"
curl -fsSL "${BASE_DOWNLOAD_URL}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"

log "Verifying SHA-256 checksum..."
EXPECTED_LINE="$(grep -E "[[:space:]]\*?(\./)?${ARCHIVE_NAME}$" "${TMP_DIR}/SHA256SUMS.txt" | head -n 1 || true)"
[ -n "${EXPECTED_LINE}" ] || err "SHA256SUMS.txt does not contain an entry for ${ARCHIVE_NAME}"

(
  cd "${TMP_DIR}"
  printf '%s\n' "${EXPECTED_LINE}" | sha256sum -c -
)

log "Extracting binary..."
tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "${TMP_DIR}"
EXTRACTED_BIN="$(find "${TMP_DIR}" -maxdepth 3 -type f -name 'dnsrust' | head -n 1 || true)"
[ -n "${EXTRACTED_BIN}" ] || err "Binary 'dnsrust' not found inside ${ARCHIVE_NAME}"

create_service_user

mkdir -p "${APP_DIR}" "${DATA_DIR}" "${CONFIG_DIR}" "$(dirname "${SYMLINK_PATH}")"

if has_systemd && systemctl is-active --quiet dnsrust.service; then
  log "Stopping running dnsrust systemd service for upgrade..."
  systemctl stop dnsrust.service
elif has_openrc && [ -x "${OPENRC_FILE}" ] && rc-service dnsrust status >/dev/null 2>&1; then
  log "Stopping running dnsrust OpenRC service for upgrade..."
  rc-service dnsrust stop
fi

cp "${EXTRACTED_BIN}" "${APP_DIR}/dnsrust.tmp"
chown "${SERVICE_USER}:${SERVICE_USER}" "${APP_DIR}/dnsrust.tmp"
chmod 0755 "${APP_DIR}/dnsrust.tmp"
mv -f "${APP_DIR}/dnsrust.tmp" "${APP_DIR}/dnsrust"

chown -R "${SERVICE_USER}:${SERVICE_USER}" "${APP_DIR}" "${DATA_DIR}"
chmod 0755 "${APP_DIR}"
chmod 0750 "${DATA_DIR}"
ln -sf "${APP_DIR}/dnsrust" "${SYMLINK_PATH}"

ENV_FILE="${CONFIG_DIR}/dnsrust.env"
if [ ! -f "${ENV_FILE}" ]; then
  log "Writing default environment file to ${ENV_FILE}..."
  cat > "${ENV_FILE}" <<EOF
# Database connection (sqlite://, postgres://, or mysql://)
DATABASE_URL=sqlite://${DATA_DIR}/dnsrust.db?mode=rwc

# DNS & HTTP listeners
DNS_UDP_ADDR=0.0.0.0:${DNS_PORT}
DNS_TCP_ADDR=0.0.0.0:${DNS_PORT}
DNS_DOT_ADDR=0.0.0.0:853
DNS_DOQ_ADDR=0.0.0.0:853
HTTP_ADDR=0.0.0.0:${HTTP_PORT}

# Optional TLS certificate & key for DoT/DoQ (port 853) and HTTPS/DoH (port 8443)
# TLS_CERT_PATH=/etc/dnsrust/fullchain.pem
# TLS_KEY_PATH=/etc/dnsrust/privkey.pem

# Cache & async query log batching
CACHE_MAX_CAPACITY=100000
LOG_CHANNEL_CAPACITY=10000
LOG_BATCH_SIZE=200
LOG_FLUSH_INTERVAL_MS=1000

# Remote self-update (service supervisor handles restart cleanly when mode=exit)
UPDATE_ENABLED=true
UPDATE_REPO=${REPO}
UPDATE_CHANNEL=stable
UPDATE_RESTART_MODE=exit
# UPDATE_TOKEN=set-a-strong-secret-if-exposed

RUST_LOG=dnsrust=info,tower_http=info
EOF
  chown "root:${SERVICE_USER}" "${ENV_FILE}"
  chmod 0640 "${ENV_FILE}"
else
  log "Keeping existing configuration at ${ENV_FILE}."
fi

if [ "${DNS_PORT}" = "53" ] && command -v ss >/dev/null 2>&1; then
  if ss -tulnp 2>/dev/null | grep -qE '(:53[[:space:]])'; then
    warn "Port 53 appears to be in use (commonly systemd-resolved or another DNS daemon)."
    warn "If dnsrust fails to bind port 53, either free port 53 or edit DNS_UDP_ADDR / DNS_TCP_ADDR in ${ENV_FILE} (e.g. 5300)."
  fi
fi

if has_systemd; then
  log "Installing hardened systemd unit at ${SYSTEMD_FILE}..."
  cat > "${SYSTEMD_FILE}" <<EOF
[Unit]
Description=dnsrust DNS Server, Ad-Blocker & Management Console
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=${SERVICE_USER}
Group=${SERVICE_USER}
WorkingDirectory=${DATA_DIR}
EnvironmentFile=${ENV_FILE}
ExecStart=${APP_DIR}/dnsrust
Restart=always
RestartSec=2
LimitNOFILE=65536

# Allow binding privileged ports (53, 853) and managing the inet dnsrust nftables table
AmbientCapabilities=CAP_NET_BIND_SERVICE CAP_NET_ADMIN
CapabilityBoundingSet=CAP_NET_BIND_SERVICE CAP_NET_ADMIN

# Filesystem & privilege hardening (writable only to data dir and /opt/dnsrust for self-update)
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=${DATA_DIR} ${APP_DIR}

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable dnsrust.service
  systemctl restart dnsrust.service

  sleep 1
  if systemctl is-active --quiet dnsrust.service; then
    log "dnsrust ${TAG} installed and running (systemd)!"
  else
    warn "dnsrust service failed to start. Check logs with: journalctl -u dnsrust -n 50 --no-pager"
    exit 1
  fi
elif has_openrc; then
  log "Installing OpenRC service at ${OPENRC_FILE}..."
  touch "${OPENRC_LOG}"
  chown "${SERVICE_USER}:${SERVICE_USER}" "${OPENRC_LOG}"
  chmod 0640 "${OPENRC_LOG}"

  OPENRC_CAPS_LINE=""
  OPENRC_SETCAP_HOOK=""
  if command -v supervise-daemon >/dev/null 2>&1 && supervise-daemon --help 2>&1 | grep -q -- '--capabilities'; then
    OPENRC_CAPS_LINE='capabilities="^cap_net_bind_service,^cap_net_admin"'
  else
    warn "OpenRC supervise-daemon lacks --capabilities (libcap): CAP_NET_ADMIN cannot be granted automatically. Firewall management will stay read-only unless dnsrust runs as root."
    # Alpine's OpenRC is commonly built without libcap; configure port-binding automatically.
    if [ "${DNS_PORT}" -lt 1024 ] 2>/dev/null; then
      # 1) Allow unprivileged binding for port >= 53 at kernel level (survives self-update binary swaps)
      if [ -w /proc/sys/net/ipv4/ip_unprivileged_port_start ]; then
        CURRENT_UNPRIV_PORT="$(cat /proc/sys/net/ipv4/ip_unprivileged_port_start 2>/dev/null || echo 1024)"
        if [ "${CURRENT_UNPRIV_PORT}" -gt "${DNS_PORT}" ] 2>/dev/null; then
          log "Allowing non-root bind on port ${DNS_PORT} via sysctl (${SYSCTL_FILE})..."
          mkdir -p "$(dirname "${SYSCTL_FILE}")"
          printf 'net.ipv4.ip_unprivileged_port_start=%s\n' "${DNS_PORT}" > "${SYSCTL_FILE}"
          if command -v sysctl >/dev/null 2>&1; then
            sysctl -w "net.ipv4.ip_unprivileged_port_start=${DNS_PORT}" >/dev/null 2>&1 || true
          else
            printf '%s\n' "${DNS_PORT}" > /proc/sys/net/ipv4/ip_unprivileged_port_start 2>/dev/null || true
          fi
        fi
      fi

      # 2) Also install libcap (if apk is available) and stamp CAP_NET_BIND_SERVICE as belt-and-suspenders
      if ! command -v setcap >/dev/null 2>&1 && command -v apk >/dev/null 2>&1; then
        log "Installing libcap so '${SERVICE_USER}' can bind privileged DNS ports..."
        apk add --no-cache libcap >/dev/null 2>&1 || warn "Could not auto-install libcap via apk."
      fi
      if command -v setcap >/dev/null 2>&1; then
        setcap 'cap_net_bind_service=+ep' "${APP_DIR}/dnsrust" 2>/dev/null || warn "Failed to apply setcap on ${APP_DIR}/dnsrust"
        OPENRC_SETCAP_HOOK='start_pre() {
  if command -v setcap >/dev/null 2>&1; then
    setcap '\''cap_net_bind_service=+ep'\'' "'"${APP_DIR}"'/dnsrust" 2>/dev/null || true
  fi
}'
      fi
    fi
  fi

  cat > "${OPENRC_FILE}" <<EOF
#!/sbin/openrc-run

name="dnsrust"
description="dnsrust DNS Server, Ad-Blocker & Management Console"
supervisor="supervise-daemon"
command="${APP_DIR}/dnsrust"
command_user="${SERVICE_USER}:${SERVICE_USER}"
directory="${DATA_DIR}"
${OPENRC_CAPS_LINE}
respawn_delay=2
respawn_max=0
output_log="${OPENRC_LOG}"
error_log="${OPENRC_LOG}"

if [ -f "${ENV_FILE}" ]; then
  set -a
  . "${ENV_FILE}"
  set +a
fi

${OPENRC_SETCAP_HOOK}

depend() {
  need net
  after firewall
}
EOF
  chmod 0755 "${OPENRC_FILE}"

  rc-update add dnsrust default >/dev/null 2>&1 || true
  rc-service dnsrust restart

  sleep 1
  if rc-service dnsrust status >/dev/null 2>&1; then
    log "dnsrust ${TAG} installed and running (OpenRC)!"
    log "View logs with: tail -f ${OPENRC_LOG}"
  else
    warn "dnsrust service failed to start. Check logs at: ${OPENRC_LOG}"
    exit 1
  fi
else
  warn "Neither systemd nor OpenRC detected. Binary installed at ${APP_DIR}/dnsrust (symlinked to ${SYMLINK_PATH})."
  warn "Start manually with: set -a && . ${ENV_FILE} && set +a && ${SYMLINK_PATH}"
fi

HOST_IP="$(detect_host_ip)"
log "Management Dashboard: http://${HOST_IP}:${HTTP_PORT}"
