#!/usr/bin/env bash
set -euo pipefail

# dnsrust Linux Installer & Upgrader
# Installs prebuilt static musl (x86_64 / aarch64) binary from GitHub Releases with mandatory SHA-256 verification
# and configures a hardened, non-root systemd service with remote self-update support.
#
# Quick install:
#   curl -fsSL https://raw.githubusercontent.com/beyhano/dnspub/main/scripts/install-linux.sh | sudo bash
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
SERVICE_FILE="/etc/systemd/system/dnsrust.service"
SYMLINK_PATH="/usr/local/bin/dnsrust"

UNINSTALL=0
PURGE=0
TMP_DIR=""

cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT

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
Usage: sudo ./install-linux.sh [options]

Options:
  --version <stable|latest|vX.Y.Z>  Release tag or channel to install (default: stable)
  --dns-port <port>                 DNS UDP/TCP listen port (default: 53)
  --http-port <port>                HTTP management UI & DoH port (default: 8080)
  --uninstall                       Remove dnsrust service and binary (keeps data/config)
  --purge                           With --uninstall, also delete /etc/dnsrust and /var/lib/dnsrust
  -h, --help                        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version)
      [[ $# -ge 2 ]] || err "--version requires an argument"
      VERSION="$2"
      shift 2
      ;;
    --dns-port)
      [[ $# -ge 2 ]] || err "--dns-port requires an argument"
      DNS_PORT="$2"
      shift 2
      ;;
    --http-port)
      [[ $# -ge 2 ]] || err "--http-port requires an argument"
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
  if [[ "${EUID}" -ne 0 ]]; then
    err "Please run as root (e.g. with sudo)."
  fi
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || err "Required command not found: $1"
}

do_uninstall() {
  require_root
  log "Stopping and removing dnsrust service..."
  if command -v systemctl >/dev/null 2>&1; then
    systemctl stop dnsrust.service 2>/dev/null || true
    systemctl disable dnsrust.service 2>/dev/null || true
  fi
  rm -f "${SERVICE_FILE}" "${SYMLINK_PATH}"
  rm -rf "${APP_DIR}"
  if command -v systemctl >/dev/null 2>&1; then
    systemctl daemon-reload || true
  fi

  if [[ "${PURGE}" -eq 1 ]]; then
    log "Purging config (${CONFIG_DIR}) and data (${DATA_DIR})..."
    rm -rf "${CONFIG_DIR}" "${DATA_DIR}"
    if id -u "${SERVICE_USER}" >/dev/null 2>&1; then
      userdel "${SERVICE_USER}" 2>/dev/null || true
    fi
  else
    log "Preserved config (${CONFIG_DIR}) and data (${DATA_DIR}). Re-run with --uninstall --purge to remove them."
  fi

  log "dnsrust uninstalled."
  exit 0
}

if [[ "${UNINSTALL}" -eq 1 ]]; then
  do_uninstall
fi

require_root
require_cmd curl
require_cmd tar
require_cmd sha256sum

ARCH="$(uname -m)"
case "${ARCH}" in
  x86_64|amd64)
    ASSET_SUFFIX="linux-x86_64.tar.gz"
    ;;
  aarch64|arm64)
    ASSET_SUFFIX="linux-aarch64.tar.gz"
    ;;
  *)
    err "Unsupported Linux architecture '${ARCH}'. Prebuilt binaries currently target x86_64 and aarch64."
    ;;
esac

resolve_tag() {
  local api_url
  if [[ "${VERSION}" == "stable" ]]; then
    api_url="https://api.github.com/repos/${REPO}/releases/latest"
  elif [[ "${VERSION}" == "latest" ]]; then
    api_url="https://api.github.com/repos/${REPO}/releases/tags/latest"
  else
    echo "${VERSION}"
    return
  fi

  local auth_header=()
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    auth_header=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  fi

  local json
  json="$(curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "${auth_header[@]}" \
    "${api_url}")"

  local tag
  tag="$(printf '%s\n' "${json}" | sed -n 's/^[[:space:]]*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [[ -n "${tag}" ]] || err "Failed to resolve release tag from ${api_url}"
  echo "${tag}"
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
[[ -n "${EXPECTED_LINE}" ]] || err "SHA256SUMS.txt does not contain an entry for ${ARCHIVE_NAME}"

(
  cd "${TMP_DIR}"
  printf '%s\n' "${EXPECTED_LINE}" | sha256sum -c -
)

log "Extracting binary..."
tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "${TMP_DIR}"
EXTRACTED_BIN="$(find "${TMP_DIR}" -maxdepth 3 -type f -name 'dnsrust' | head -n 1 || true)"
[[ -n "${EXTRACTED_BIN}" ]] || err "Binary 'dnsrust' not found inside ${ARCHIVE_NAME}"

if ! id -u "${SERVICE_USER}" >/dev/null 2>&1; then
  log "Creating system user '${SERVICE_USER}'..."
  NOLOGIN_BIN="$(command -v nologin || echo /usr/sbin/nologin)"
  useradd --system --no-create-home --shell "${NOLOGIN_BIN}" "${SERVICE_USER}"
fi

mkdir -p "${APP_DIR}" "${DATA_DIR}" "${CONFIG_DIR}"

if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet dnsrust.service; then
  log "Stopping running dnsrust service for upgrade..."
  systemctl stop dnsrust.service
fi

install -m 0755 -o "${SERVICE_USER}" -g "${SERVICE_USER}" "${EXTRACTED_BIN}" "${APP_DIR}/dnsrust"
chown -R "${SERVICE_USER}:${SERVICE_USER}" "${APP_DIR}" "${DATA_DIR}"
chmod 0755 "${APP_DIR}"
chmod 0750 "${DATA_DIR}"
ln -sf "${APP_DIR}/dnsrust" "${SYMLINK_PATH}"

ENV_FILE="${CONFIG_DIR}/dnsrust.env"
if [[ ! -f "${ENV_FILE}" ]]; then
  log "Writing default environment file to ${ENV_FILE}..."
  cat > "${ENV_FILE}" <<EOF
# Database connection (sqlite://, postgres://, or mysql://)
DATABASE_URL=sqlite://${DATA_DIR}/dnsrust.db?mode=rwc

# DNS & HTTP listeners
DNS_UDP_ADDR=0.0.0.0:${DNS_PORT}
DNS_TCP_ADDR=0.0.0.0:${DNS_PORT}
DNS_DOT_ADDR=0.0.0.0:853
HTTP_ADDR=0.0.0.0:${HTTP_PORT}

# Optional TLS certificate & key for DNS-over-TLS (port 853)
# TLS_CERT_PATH=/etc/dnsrust/fullchain.pem
# TLS_KEY_PATH=/etc/dnsrust/privkey.pem

# Cache & async query log batching
CACHE_MAX_CAPACITY=100000
LOG_CHANNEL_CAPACITY=10000
LOG_BATCH_SIZE=200
LOG_FLUSH_INTERVAL_MS=1000

# Remote self-update (systemd handles restart cleanly when mode=exit)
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

if [[ "${DNS_PORT}" == "53" ]] && command -v ss >/dev/null 2>&1; then
  if ss -tulnp 2>/dev/null | grep -qE '(:53[[:space:]])'; then
    warn "Port 53 appears to be in use (commonly systemd-resolved on Ubuntu/Debian)."
    warn "If dnsrust fails to bind port 53, either:"
    warn "  1) Set DNSStubListener=no in /etc/systemd/resolved.conf and restart systemd-resolved, OR"
    warn "  2) Edit DNS_UDP_ADDR / DNS_TCP_ADDR in ${ENV_FILE} to another port (e.g. 5300)."
  fi
fi

if command -v systemctl >/dev/null 2>&1; then
  log "Installing hardened systemd unit at ${SERVICE_FILE}..."
  cat > "${SERVICE_FILE}" <<EOF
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

# Allow binding privileged ports (53, 853) without running as root
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE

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
    log "dnsrust ${TAG} installed and running!"
  else
    warn "dnsrust service failed to start. Check logs with: journalctl -u dnsrust -n 50 --no-pager"
    exit 1
  fi
else
  warn "systemd not detected. Binary installed at ${APP_DIR}/dnsrust (symlinked to ${SYMLINK_PATH})."
fi

HOST_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || echo '127.0.0.1')"
log "Management Dashboard: http://${HOST_IP}:${HTTP_PORT}"
log "DNS-over-HTTPS (DoH): http://${HOST_IP}:${HTTP_PORT}/dns-query"
log "Config file:          ${ENV_FILE}"
log "Service logs:         journalctl -u dnsrust -f"
