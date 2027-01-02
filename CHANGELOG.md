# Changelog

**Language:** English | [Türkçe](CHANGELOG.tr.md)

All notable changes to **dnsrust** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.14.1] - 2027-01-02

### Fixed

- **HA Replica Pairing Code vs Manual Settings & Autofill Protection:** Split the Replica HA Sync form into mutually exclusive **Pairing Code** and **Manual Settings** modes so manual settings are never overridden by stale/autofilled pairing input, added `autocomplete="off"` / password-manager ignore attributes across HA Sync fields, added live client-side pairing code preview (`dnsrust-ha-v1:` target Primary URL and TLS warning or clear prefix/format hint), and made `decode_join_token` tolerate wrapped ASCII whitespace and matching surrounding quotes without leaking secrets.

## [0.14.0] - 2027-01-02

### Added

- **Live Multi-Node HA Sync Setup UI, Pairing Codes & Connection Testing:** Replaced the static `.env`-only HA sync hint in Settings with a zero-restart 3-role selector (`Standalone` / `Primary` / `Replica`), role-specific live configuration forms (`GET/PUT /api/sync/config`), Primary one-click pairing code generation with copy/hide controls (`POST /api/sync/join-token`), Replica pairing code paste and collapsible manual/advanced settings, inline pre-save connection test results (`POST /api/sync/test`), immediate Replica banner/status refresh on save, and synchronized EN/TR/DE localizations.

## [0.13.1] - 2026-12-31

### Added

- **rwaf Syslog Log Summaries & Nested JSON Flattening:** Added human-readable summaries for `syslog · rwaf` streams (access requests as `[access] METHOD host/path -> status action · latency ms · client=IP` and tracing logs as `[LEVEL] target: message · status=... · client=...`), recursively flattened nested JSON object fields (up to depth 4, top-level keys win on collision) during syslog parsing, populated `client_ip` and `latency_ms` from rwaf records, and added frontend fallback formatting for previously ingested raw JSON records while leaving FortiGate/DNS summaries unchanged.

## [0.13.0] - 2026-12-29

### Added

- **Cold Parquet Archive (Phase 1):** Added opt-in daily Zstd-compressed Parquet archiving (`src/archive/`, `ARCHIVE_*` env vars) for expired DNS query logs and embedded Tantivy log store partitions with atomic `.sha256` and `.meta.json` sidecars, age and max-disk cold retention enforcement, authenticated `/api/archive/*` REST & OpenAPI endpoints (settings, status, files listing/filtering, manual cycle trigger, integrity verify, streaming `.parquet`/`.sha256` downloads, delete), a Log Store shortcut, and an EN/TR/DE Settings UI card.

## [0.12.0] - 2026-12-29

### Added

- **Optional Tantivy Query Log Backend (`QUERY_LOG_BACKEND=tantivy`):** Added `TantivyQueryLogStore` (`src/querylog/tantivy.rs`) with a dedicated `FAST` columnar schema (`<QUERY_LOG_DIR>/tantivy/YYYY/MM/DD`), built-in `AggregationCollector` queries for stats/timeseries/active-clients, a live uncommitted ring buffer (`QUERY_LOG_TANTIVY_RING_CAPACITY`) for 0ms dashboard visibility with `commit_gen` deduplication, bounded writer heap/commit tunables (`QUERY_LOG_TANTIVY_WRITER_HEAP_MB`, `QUERY_LOG_TANTIVY_COMMIT_INTERVAL_MS`), periodic background flush + graceful shutdown flush, O(1) partition deletion on retention purge, and zero SQLite query-log writes.
- **Low-RAM Daily SQLite Query Log Backend (`QueryLogStore`):** Added a unified `QueryLogStore` abstraction (`src/querylog/`) isolating DNS query logs from `dnsrust.db` into daily `dns-YYYY-MM-DD.db` SQLite files (`QUERY_LOG_BACKEND=sqlite` default, `QUERY_LOG_DIR`, bounded `PRAGMA cache_size` via `QUERY_LOG_SQLITE_CACHE_KB`, LRU `QUERY_LOG_MAX_OPEN_DAYS`) with pre-aggregated hourly/daily rollup tables (`stats_hourly`, `stats_domain_daily`, `stats_source_daily`, `stats_rule_daily`, `stats_upstream_daily`, `stats_client_hourly`) and O(1) file-deletion retention/reset. Keeps `QUERY_LOG_BACKEND=sql` for PostgreSQL/MySQL and single-DB deployments.

### Changed

- **Local Docker Runner & Automatic `rustup` Setup:** Targeted `ci.yml` and `release.yml` to `[self-hosted, linux, x64, local-x64]` and added an automatic `Ensure rustup` step before `dtolnay/rust-toolchain@stable` so fresh Docker runner containers work without pre-installed Rust toolchains.

### Fixed

- **Query Logs Table Layout & Stale Tailwind CSS Bundle:** Rebuilt `assets/vendor/app.css` to restore missing `v0.10.0`/`v0.11.0` Tailwind utilities and tightened Query Logs column widths (truncated long domains, client names, upstreams, and rule source pills with hover tooltips) so all 9 columns fit cleanly without clipping the action buttons.

## [0.11.0] - 2026-12-29

### Added

- **Private rDNS Client Discovery, Query Log Privacy, CSV/JSON Export & Reset Statistics:** Added `private_rdns_enabled` / `private_rdns_servers` (max 8 IPv4/IPv6 or `ip:port` resolvers) PTR client hostname discovery (`hostname_source: "rdns"` badge in Query Logs and Active Clients), `anonymize_client_ip` (IPv4 `/24`, IPv6 `/48` masking before query log persistence) and `query_log_ignored_domains` (max 200 domain/suffix exclusions), authenticated filtered `GET /api/logs/export` (`format=csv|json`, `limit` clamped `1..=50000`), and local `POST /api/stats/reset` (`{ deleted_logs, metrics_reset }`) with confirmation prompt and EN/TR/DE dashboard controls.
- **Built-in Multi-Node HA Sync (Primary / Replica):** Added zero-SPOF, HMAC-SHA256-authenticated Primary-to-Replica configuration synchronization (`SYNC_ROLE=primary|replica`, `SYNC_NODE_NAME`, `SYNC_PRIMARY_URL`, `SYNC_SECRET`, `SYNC_REPLICAS`, `SYNC_POLL_INTERVAL_SECS`, `SYNC_ALLOW_INSECURE_TLS`) with hybrid push notifications + periodic `?since=<rev>` pull reconciliation, atomic transactional snapshot apply with live `ArcSwap` reload, authenticated `/api/sync/status` and `/api/sync/trigger` endpoints, a read-only Replica dashboard banner, Primary peer health/lag table, and EN/TR/DE Settings UI controls.
- **Automatic SSL / Let's Encrypt ACME (Cloudflare DNS-01) & Zero-Downtime TLS Hot-Reload:** Added a pure-Rust RFC 8555 ACME client (`ring` + `rcgen` + `reqwest`) with Cloudflare DNS-01 `_acme-challenge` TXT provisioning and guaranteed cleanup, atomic `0600` PEM storage (`ACME_STORAGE_DIR`, default `./data/acme`), shared `ArcSwap`-backed `DynamicCertResolver` hot-reloading certificates across HTTPS/DoH, DoT, and DoQ listeners (including manual `TLS_CERT_PATH`/`TLS_KEY_PATH` reload), Staging/Production mode, automatic background checks every 12h (renewing at ≤ 30 days remaining), authenticated `/api/tls/*` endpoints (`GET /api/tls/status`, `PUT /api/tls/acme`, `POST /api/tls/acme/renew`, `POST /api/tls/reload`), and a Settings **TLS & Automatic SSL (ACME)** panel localized in EN/TR/DE.
- **Bootstrap DNS, Fallback DNS & EDNS Client Subnet (ECS):** Added dedicated `bootstrap_dns` IP/IP:port resolvers for DoH/DoT (`tls://hostname`)/DoQ upstream hostnames without circular DNS lookups, `fallback_upstreams` used only when all primary upstreams fail, and opt-in `edns_client_subnet_enabled` / `edns_client_subnet_custom_ip` ECS forwarding (IPv4 `/24`, IPv6 `/56`) with strict private-IP privacy enforcement, full-backup support, and Settings UI controls localized in EN/TR/DE.
- **Expanded Blocked Services Catalog & Blocking Schedules:** Expanded the curated blocked services catalog from 16 to **64 services across 8 categories** (`ai`, `dating`, `gaming`, `media`, `messaging`, `shopping`, `social`, `video`), added recurring day/time blocking schedules (`GET /api/services` returning `{ services, schedule, schedule_currently_active }`, `PUT /api/services/schedule` with strict `HH:MM` windows, weekday toggles, and UTC timezone offset), backup roundtrip support, and dashboard search, category filter pills, Blocking Schedule card, and per-client service search localized in EN/TR/DE.
- **Group-Based DNS / Split-DNS Views (`dns_groups`):** Added profile-based `dns_groups`, `client_profiles.group_id` (no inheritance from broader CIDR profiles), group-scoped `local_records` and `conditional_forwards` (cascade-deleted when a group is removed so rules are never promoted to global), group-aware DNS cache keys, `/api/dns-groups` CRUD with usage counts, `?group_id=global|<id>` filtering, full-backup roundtrip support, and dashboard management UI, scope columns/filters, and group badges localized in EN/TR/DE.
- **Subscribed Allowlists (`list_type: block | allow`):** Added `blocklist_sources.list_type` (default `"block"`, DB-agnostic SeaORM migration) so remote feeds can be subscribed as allowlists that override normal blocklist feeds with rule attribution while still respecting local custom `$important` block rules. Supports instant in-memory snapshot rebuild and DNS cache invalidation on toggle, strict validation (`400 Bad Request` on invalid values), backward-compatible sources and full-system backups, and dashboard selector/edit-modal/badge controls localized in EN/TR/DE.
- **Prometheus `/metrics` Endpoint:** Added `GET /metrics` exporting deterministic Prometheus text format `0.0.4` metrics (`text/plain; version=0.0.4; charset=utf-8`) with zero new dependencies, backed by lock-free `DnsRuntimeMetrics` atomics and in-memory snapshots (DNS query/refusal/CNAME-cloaking/latency counters, blocking state, cache/blocklist/local/conditional/client/DHCP counts, syslog-ingest counters, and non-blocking logstore runtime counters). Mounted inside `protected_routes` (open when auth is disabled, Bearer token or session required when enabled) and documented in OpenAPI.
- **Full Configuration Backup & Restore (Teleporter):** Added authenticated `GET /api/system/backup` and atomic transactional `POST /api/system/restore` (`merge` / `replace` modes, 4 MiB limit, upfront validation, live state reloads) covering runtime settings, local DNS records, conditional forwards, blocklist sources, custom rules, client profiles, and static DHCP leases while excluding auth credentials, host firewall/DHCP/syslog-ingest/logstore configs, dynamic leases, and runtime logs, with Settings UI controls localized in EN/TR/DE and OpenAPI documentation.
- **CNAME Cloaking Inspection (Deep CNAME Blocking):** Added `cname_cloaking_enabled` (default `true`) to inspect CNAME targets returned from cache or upstream (up to `MAX_CNAME_DEPTH` unique targets per response) against the active blocklist/rewrite rules per client, respecting per-client blocking overrides, client tags, blocked services, and explicit allowlists on the queried domain, with a Settings toggle localized in EN/TR/DE.
- **Unauthenticated `/healthz` Liveness Endpoint:** Added `GET /healthz` returning `{"status":"ok","version":"..."}` (OpenAPI documented, exempt from authentication) for container healthchecks and uptime monitors.
- **Multi-Arch Docker / OCI Packaging:** Added `Dockerfile` (static `musl` multi-stage build), `Dockerfile.prebuilt` (packaging prebuilt `dist/` release archives), `.dockerignore`, and `docker-compose.yml` featuring a hardened non-root `alpine:3.21` runtime (`10001:10001`) with `CAP_NET_BIND_SERVICE` and `/healthz` healthchecks for `linux/amd64`, `linux/arm64`, `linux/arm/v7`, and `linux/386`.

## [0.10.0] - 2026-12-28

### Added

- **Blocklist Feed Sync Status & Visibility:** Added persisted per-source sync status fields (`last_attempt_at`, `last_error`, `last_http_status`, `last_duration_ms`, `last_detected_format`, `last_skipped_lines`), per-source results from `POST /api/sources/sync-all` (`failed_sources`, `results[]`), parse line statistics, a source edit modal, and length/duplicate-URL validation in the API and dashboard (EN/TR/DE).
- **Resilient Blocklist Sync:** Added per-source sync locking, bounded parallel sync-all (4 workers, deterministic results), retries with exponential backoff/jitter and `Retry-After` support, pinned HTTP client reuse, scheduler jitter, zero-rule and 304-without-cache protection that preserves previous rules/cache, and eviction of stale in-memory rules when a source is disabled so re-enabling fetches fresh rules.
- **AdGuard-Compatible Filter Engine & Indexed Matcher:** Added `$important` real priority ordering (important allow → important block → normal allow → normal block), `$denyallow=`, `$badfilter` (custom rule identity), `$ctag=`, expanded `$dnsrewrite=` support (PTR, MX, HTTPS, SVCB, SRV, multi-RR aggregation, CNAME resolution, `@@...$dnsrewrite` exceptions), conservative feed modifier handling (only `$important` accepted on exact rules), and compiled suffix-bucket/regex-prefilter indexes for wildcard and advanced rules (~12× faster than linear scan in the shipped benchmark).
- **Filtering Log Rule Attribution & Stats:** Added persisted matched-rule attribution (`matched_rule`, `matched_rule_kind`, `matched_rule_action`, `matched_source_id`, `matched_source_name`) across `query_logs` and logstore `fields`, Query Logs **Rule** column with clickable action/kind/source filters, `/api/logs` attribution filters, `/api/stats` `top_block_sources`/`top_block_rules` aggregates, Overview block-attribution cards, and parse/skip reason breakdown (`unsupported_modifier`, `wildcard_guard`, `wildcard_cap`, `invalid_or_unsupported`).
- **Opt-In Feed Wildcards & Dry-Run Preview:** Added `blocklist_feed_wildcards` setting (default off) enabling guarded external-feed wildcard/prefix extraction (min 6 literal alphanumeric chars, 2,000 patterns per source cap, `$important` wildcard rules skipped, `||` base + subdomain expansion) plus read-only `GET /api/sources/{id}/wildcard-preview` dry-run impact preview against recent query-log domains and a dashboard preview modal.
- **Per-Client Policies:** Extended client profiles with MAC identifiers (exact IP → MAC → longest CIDR precedence, DHCP/`client_identities` IP→MAC resolution), client tags (`device_*`, `os_*`, `user_*`) with `$ctag=` targeting, per-client blocked services and SafeSearch overrides (`NULL` = global, custom override including empty list), and parental service-category overrides (`social`, `video`, `messaging`, `media`, `gaming`); added API/UI controls and EN/TR/DE translations.

### Fixed

- **Blocklist Sync Failure Handling:** Non-2xx source responses now return `502 Upstream` with recorded failure metadata (`last_error`, HTTP status, duration) while preserving active rules, and non-HTTP errors clear the stale `last_http_status`.
- **Dashboard Layout Fixes:** Reorganized the client profile modal into a fixed header/footer layout with General/Policies tabs and an internal scrollable body, and rebalanced the Query Logs filter grid so the Apply button spans full grid rows on 2-column and 4-column layouts.

## [0.9.2] - 2026-12-27

### Changed

- **Experimental Firewall Warning:** Marked host firewall management as experimental in the dashboard Firewall tab with a prominent warning banner (EN/TR/DE) advising against production use until validated in a lab/staging environment with a rollback path; README now carries the same experimental notice.

### Documentation

- **README & Agent Guidance:** Synchronized README status to v0.9.1 and made memo MCP persistent-memory checks mandatory in AGENTS.md.

## [0.9.1] - 2026-12-27

### Fixed

- **Log Store Host / Sender Column:** Removed the orphan `-` rendered above `source_ip` when `hostname` is missing on legacy records; the column now falls back from `hostname` to `fields.devname` and then `source_ip`, displays `fortigate · <type>` consistently for legacy on-disk FortiGate rows, adds `whitespace-nowrap` to host and client cells, and includes `devname` in the detail drawer when `hostname` is absent.

## [0.9.0] - 2026-12-27

### Added

- **Automatic Log Stream Separation & Discovery:** Added `GET /api/logstore/streams` (backed by Tantivy term discovery and OpenAPI docs) along with automatic syslog stream classification (`fortigate` with `traffic`/`utm`/`event` sub-types, normalized app-derived services, and generic `syslog` fallback). The **Log Store** tab now provides dynamic stream tabs, sub-type filter pills, and a device (`hostname` / `source_ip`) selector.
- **FortiGate & DNS Human-Readable Summaries:** Added `format_fortigate_summary` in the log store ingest pipeline (while preserving full raw `fields` for `_all` search and inspection) plus backward-compatible frontend summary rendering so existing FortiGate partitions already on disk immediately show readable flow and event summaries.
- **Action Badges, Client Name Enrichment & Click-to-Filter:** Added color-coded `ACCEPT` / `DENY` / `TIMEOUT` and DNS outcome badges in the **Log Store** table, automatic client name enrichment from client profiles and DHCP leases, and one-click filtering on `hostname`, `source_ip`, `client_ip`, `mac`, action badges, and detail drawer fields (indexed fields use `field:value`; extra fields use safe `_all:"key value"` phrases).
- **Log Record Detail Drawer:** Added a right-hand slide-over inspect drawer with summary card, categorized field groups (**Source & Client**, **Destination & Service**, **Policy & Traffic**), searchable `key=value` fields, raw message view, and a **View in DNS Query Logs** shortcut (localized across EN, TR, and DE).

## [0.8.2] - 2026-12-27

### Fixed

- **Log Store Severity Badge:** Fixed a JavaScript `Number(null) === 0` coercion bug in the **Log Store** table where DNS query logs with no syslog severity rendered with a red emergency pill instead of a neutral `-`.

### Changed

- **Single-Run Release Workflow:** Restricted the GitHub Actions release workflow to `v*` tags and manual `workflow_dispatch` triggers so normal `main` pushes only run fast CI checks and tagged releases build once.

## [0.8.1] - 2026-12-27

### Changed

- **Log Store Table Readability:** Replaced raw severity numbers and JSON blobs in the **Log Store** table with color-coded localized RFC 5424 severity badges (`Emergency` through `Debug` across EN, TR, and DE), compact `source · app/service` pills, dedicated **Host / Sender** (`hostname` + `source_ip`) and **Client** (`client_ip` + `mac`) columns, and collapsible `Fields (N)` key-value tags.

### Fixed

- **Syslog Ingest Worker Shutdown:** Shut down the inbound syslog client-identity worker gracefully via a `watch` channel and deferred the initial prune tick so rapid live reconfigurations never abort an in-flight SQLite query.

## [0.8.0] - 2026-12-27

### Added

- **Log Store Live Tail (2s):** Added a live auto-refresh toggle (`2s` interval), pulsing live status badge, and last-updated timestamp to the **Log Store** dashboard tab (localized across EN, TR, and DE).
- **Persisted Log Store Record Count:** Added `LogStore::total_records()` and `total_records` on `LogStoreStatus` to count all persisted documents across daily partitions on disk, displayed in the Log Store summary strip alongside a hint explaining that runtime counters reset on daemon restart.

### Changed

- **Complete Environment Reference (`.env.example`):** Documented all security, reverse-proxy (`TRUSTED_PROXIES`, `CORS_ALLOWED_ORIGINS`, `ALLOWED_HOSTS`, `BLOCKLIST_ALLOW_PRIVATE_URLS`), and Ed25519 self-updater (`UPDATE_ALLOW_DOWNGRADE`, `UPDATE_SIGNING_PUBLIC_KEY`, `UPDATE_REQUIRE_SIGNATURE`) environment variables.

## [0.7.0] - 2026-12-27

### Added

- **Embedded Tantivy Log Store:** Added an optional embedded full-text log store (`LOGSTORE_ENABLED=true`) with daily partitions, configurable retention and disk caps (`LOGSTORE_RETENTION_DAYS`, `LOGSTORE_MAX_DISK_BYTES`), DNS query & syslog ingestion, and a dedicated **Log Store** dashboard tab.
- **Inbound Syslog Ingest & Client Identity Discovery:** Added an optional inbound syslog listener (UDP, TCP, optional TLS and Unix socket via `SYSLOG_INGEST_*`) with source allowlisting, per-source rate limiting, and automatic IP-to-hostname discovery (`client_identities`) enriching query logs and active client views.
- **Host Firewall Management & Audit Log:** Added `inet dnsrust` nftables rule management, persistent firewall audit history (`firewall_audits`), a dedicated **Firewall** dashboard tab, and automatic `CAP_NET_ADMIN` service capability configuration in `scripts/install-linux.sh` (`systemd` and `OpenRC`).
- **OpenAPI Specification (`utoipa`):** Annotated API routes and schemas with `utoipa` OpenAPI metadata.

### Changed

- **Redesigned Dashboard Navigation:** Replaced the wrapping two-row top tab bar with a collapsible desktop sidebar (`256px` / `72px` icon rail) and slide-over mobile drawer organized into 4 logical groups (**Monitoring**, **DNS & Filtering**, **Network & Security**, **System**) with inline SVG icons and a slim single-row utility top bar (localized across EN, TR, and DE).

## [0.6.6] - 2026-12-20

### Security

- **Authentication & Setup Hardening:** Enforced API bearer token gating across protected endpoints, serialized initial admin setup to prevent race conditions, and hardened credential storage and verification.
- **CORS, CSRF & HTTP Headers:** Locked down CORS by default (configured via `CORS_ALLOWED_ORIGINS`), added CSRF origin/header guards for state-changing endpoints, added defensive HTTP security headers, and sanitized `5xx` error responses to avoid leaking internal details.
- **Proxy Trust, Rate Limiting & DoH Hardening:** Enforced `TRUSTED_PROXIES` before trusting forwarded client IP headers, bounded in-memory rate-limiter state to prevent memory exhaustion, and hardened DNS-over-HTTPS (`/dns-query`) request handling.
- **Self-Updater Integrity & Ed25519 Verification:** Added optional Ed25519 cryptographic signature verification for release `SHA256SUMS.txt` manifests (`UPDATE_SIGNING_PUBLIC_KEY` / `UPDATE_REQUIRE_SIGNATURE`), validated release download URLs, and enforced streaming read limits during downloads.
- **DHCP Spoofing & Reflection Protection:** Blocked reserved and hijacked client hostnames (including WPAD) from automatic local DNS registration, verified lease ownership on `DHCPDECLINE` and `DHCPRELEASE`, and mitigated UDP reflection vectors.
- **Blocklist SSRF, Syslog & TLS Hardening:** Blocked private and loopback blocklist download URLs by default (opt-in override via `BLOCKLIST_ALLOW_PRIVATE_URLS=true`), hardened syslog transport handling, enforced HTTPS redirect host safety and TLS/body limits, and tightened settings validation.
- **DNS Resolver & Rule Engine Hardening:** Stopped pinning transient upstream errors in the DNS cache, minimized UDP `ANY` responses per RFC 8482, bounded concurrent upstream queries, and guarded custom filter patterns against regex denial-of-service (ReDoS).

### Fixed

- **Linux Self-Updater Respawn:** Fixed Linux binary replacement and respawn handling when `/proc/self/exe` resolves to a deleted path after an atomic binary swap.
- **SQLite Lock Contention:** Enabled SQLite WAL mode, configured a busy timeout, and enforced a single-connection pool for SQLite backends to prevent `database is locked` errors under concurrent logging.

### Performance

- **SQL Timeseries & Stats Cache:** Moved dashboard timeseries aggregation into SQL queries and cached computed dashboard statistics in Moka.
- **Faster Dashboard Startup:** Replaced runtime CDN Tailwind compilation with precompiled static CSS and parallelized initial dashboard data loading.

### Changed

- **Operational Environment Variables:**
  - `TRUSTED_PROXIES`: Comma-separated list of trusted reverse-proxy IPs or CIDRs allowed to supply forwarded client IP headers.
  - `CORS_ALLOWED_ORIGINS`: Comma-separated allowlist of origins permitted to make cross-origin API requests.
  - `BLOCKLIST_ALLOW_PRIVATE_URLS`: Set to `true` only if you intentionally host blocklist feeds on private/LAN IP addresses (defaults to `false`).
  - `UPDATE_SIGNING_PUBLIC_KEY` (and `UPDATE_REQUIRE_SIGNATURE`): Base64/hex Ed25519 public key used to verify signed release checksum manifests alongside SHA-256 verification.

## [0.6.5] - 2026-12-12

### Added

- **Rogue DHCP Pre-Flight Conflict Guard:** Added an RFC 2131 UDP port 68 probe and pre-flight conflict guard that checks for existing DHCP servers on the network before enabling the built-in DHCP server.
- **DHCP Conflict UI & i18n Feedback:** Surfaced DHCP probe diagnostics, conflict warnings, and explicit override controls in the web dashboard across all supported locales.

### Fixed

- **Local Development Capabilities (`dev.sh`):** Updated `scripts/dev.sh` to grant ambient `CAP_NET_BIND_SERVICE` via `setpriv` so local development runs can bind privileged DNS and DHCP ports cleanly.

## [0.6.4] - 2026-12-03

### Added

- **Active Clients Discovery:** Added an Active Clients view in the web dashboard and corresponding API endpoint aggregating per-client query volume, blocked requests, and recent activity.

## [0.6.3] - 2026-12-03

### Changed

- **Release Packaging:** Updated version metadata and rebuilt cross-platform release archives.

## [0.6.2] - 2026-12-03

### Fixed

- **Dashboard API Requests:** Preserved the `Content-Type` header in `apiFetch` when merging custom headers on JSON API requests.

## [0.6.1] - 2026-12-03

### Added

- **32-Bit Static Linux Targets:** Added fully static `musl` release builds for `armv7` (`armv7-unknown-linux-musleabihf`) and `i686` (`i686-unknown-linux-musl`).
- **Expanded Public Release Documentation:** Updated the public `dnspub` README with self-update instructions, `systemd` and Alpine `OpenRC` service management, and Windows installation steps.

### Fixed

- **Alpine Linux & POSIX `sh` Installer:** Made `scripts/install-linux.sh` POSIX `/bin/sh` compatible for Alpine Linux `OpenRC` environments and automated privileged port-binding setup on OpenRC.

## [0.6.0] - 2026-11-28

### Added

- **Built-in IPv4 DHCP Server:** Added an opt-in, pure-Rust IPv4 DHCP server featuring static MAC-to-IP reservations, automatic local DNS record registration, lease and event logging, and a dedicated DHCP management tab in the web UI.
- **RFC 5424 Syslog Forwarding:** Added structured syslog forwarding over Unix sockets, UDP, and TCP for application and DNS query logs, with live runtime reconfiguration and a Settings UI card.

## [0.5.0] - 2026-11-27

### Added

- **DNS-over-QUIC (DoQ):** Added native DoQ listener support alongside UDP, TCP, DoT, and DoH.
- **HTTP API Integration Test Suite:** Added end-to-end integration tests covering management API endpoints.

## [0.4.0] - 2026-11-27

### Added

- **Advanced Filtering & Blocking Modes:** Added configurable blocking modes, one-click blocked services presets, SafeSearch enforcement, advanced AdGuard-style rule matching, and dashboard timeseries charts.
- **Client Profiles, ACLs & Rate Limiting:** Added per-client filtering profiles, DNS access control lists (ACLs), and per-IP DNS rate limiting.
- **TLS, Upstream Pool & Optimistic Caching:** Added direct HTTPS/DoH TLS termination, multi-upstream resolution pool strategies, persistent blocklist disk caching, and optimistic DNS cache refresh.

### Fixed

- **Settings Layout Alignment:** Balanced the two-column Settings grid and aligned form input controls in the web dashboard.
