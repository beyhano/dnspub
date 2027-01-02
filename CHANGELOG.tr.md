# Sürüm Geçmişi

**Dil:** [English](CHANGELOG.md) | Türkçe

**dnsrust** projesindeki tüm önemli değişiklikler bu dosyada belgelenmektedir.

Biçim [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) standardına dayanır ve proje [Anlamsal Sürümleme (Semantic Versioning)](https://semver.org/spec/v2.0.0.html) kurallarını takip eder.

## [Unreleased]

## [0.14.1] - 2027-01-02

### Düzeltilenler

- **HA Replica Eşleştirme Kodu / Manuel Ayar Ayrımı ve Otomatik Doldurma Koruması:** Replica HA Senkronizasyonu formu birbirinden bağımsız **Eşleştirme Kodu** ve **Manuel Ayarlar** modlarına ayrıldı; böylece manuel ayarlar artık eski/otomatik doldurulmuş eşleştirme kodu tarafından ezilmez. HA Sync alanlarına `autocomplete="off"` / şifre yöneticisi yoksayma öznitelikleri eklendi, eşleştirme kodu yapıştırıldığında hedef Primary URL ve TLS uyarısı (veya açık ön ek/biçim ipucu) için canlı önizleme eklendi ve `decode_join_token` gizli anahtarı sızdırmadan satır kırılımı/boşluk ve eşleşen dış tırnaklara toleranslı hale getirildi.

## [0.14.0] - 2027-01-02

### Eklenenler

- **Canlı Çoklu-Node HA Senkronizasyon Arayüzü, Eşleştirme Kodları ve Bağlantı Testi:** Ayarlar bölümündeki statik `.env` yönlendirmesi yeniden başlatma gerektirmeyen 3 rollü canlı seçiciyle (`Bağımsız` / `Primary` / `Replica`) değiştirildi; role özel canlı yapılandırma formları (`GET/PUT /api/sync/config`), kopyala/gizle kontrollü tek tık Primary eşleştirme kodu üretimi (`POST /api/sync/join-token`), Replica eşleştirme kodu yapıştırma ve daraltılabilir manuel/gelişmiş ayarlar, kayıt öncesi satır içi bağlantı testi sonuçları (`POST /api/sync/test`), kayıt sonrası anında Replica şeridi/durum yenilemesi ve senkronize EN/TR/DE yerelleştirmeleri eklendi.

## [0.13.1] - 2026-12-31

### Eklenenler

- **rwaf Syslog Log Özetleri ve İç İçe JSON Düzleştirme:** `syslog · rwaf` akışları için insan-okur özetler eklendi (erişim istekleri `[access] METHOD host/path -> status action · latency ms · client=IP`, tracing logları `[LEVEL] target: message · status=... · client=...` biçiminde); syslog ayrıştırma sırasında iç içe JSON nesne alanları özyinelemeli olarak düzleştirildi (4 seviyeye kadar, çakışmada üst seviye anahtarlar önceliklidir), rwaf kayıtlarından `client_ip` ve `latency_ms` dolduruldu ve daha önce alınmış ham JSON kayıtları için panelde geriye uyumlu biçimlendirme eklendi; FortiGate/DNS özetleri değiştirilmedi.

## [0.13.0] - 2026-12-29

### Eklenenler

- **Soğuk Parquet Arşivi (Faz 1):** Süresi dolan DNS sorgu logları ve gömülü Tantivy log deposu bölümleri için isteğe bağlı günlük Zstd sıkıştırmalı Parquet arşivleme (`src/archive/`, `ARCHIVE_*` ortam değişkenleri), atomik `.sha256` ve `.meta.json` yan dosyaları, yaş ve maksimum disk kotası bazlı soğuk saklama kuralları, kimlik doğrulamalı `/api/archive/*` REST ve OpenAPI uç noktaları (ayarlar, durum, dosya listeleme/filtreleme, manuel çalıştırma, bütünlük doğrulama, akışlı `.parquet`/`.sha256` indirme, silme), Log Deposu kısayolu ve EN/TR/DE Ayarlar arayüzü kartı eklendi.

## [0.12.0] - 2026-12-29

### Eklenenler

- **İsteğe Bağlı Tantivy Sorgu Logu Katmanı (`QUERY_LOG_BACKEND=tantivy`):** Özel `FAST` sütunlu şemaya sahip `TantivyQueryLogStore` (`src/querylog/tantivy.rs`, `<QUERY_LOG_DIR>/tantivy/YYYY/MM/DD`), istatistik/zaman serisi/aktif istemciler için yerleşik `AggregationCollector` sorguları, 0ms canlı görünürlük ve `commit_gen` tekilleştirmesi sunan commit edilmemiş halka tamponu (`QUERY_LOG_TANTIVY_RING_CAPACITY`), sınırlı bellek/commit ayarları (`QUERY_LOG_TANTIVY_WRITER_HEAP_MB`, `QUERY_LOG_TANTIVY_COMMIT_INTERVAL_MS`), periyodik ve güvenli kapanış `flush` desteği, O(1) partition silme ve sıfır SQLite sorgu logu yazımı eklendi.
- **Düşük RAM Günlük SQLite Sorgu Logu Katmanı (`QueryLogStore`):** DNS sorgu loglarını `dnsrust.db`'den ayırarak günlük `dns-YYYY-MM-DD.db` SQLite dosyalarına yazan birleşik `QueryLogStore` arayüzü (`src/querylog/`) eklendi (`QUERY_LOG_BACKEND=sqlite` varsayılan, `QUERY_LOG_DIR`, `QUERY_LOG_SQLITE_CACHE_KB` ile sınırlı `PRAGMA cache_size`, LRU `QUERY_LOG_MAX_OPEN_DAYS`). Ön toplamalı saatlik/günlük özet tabloları (`stats_hourly`, `stats_domain_daily`, `stats_source_daily`, `stats_rule_daily`, `stats_upstream_daily`, `stats_client_hourly`) ve O(1) dosya silmeli saklama/sıfırlama içerir. PostgreSQL/MySQL ve tek DB kurulumları için `QUERY_LOG_BACKEND=sql` korunur.

### Değişiklikler

- **Yerel Docker Runner ve Otomatik `rustup` Kurulumu:** `ci.yml` ve `release.yml` iş akışları `[self-hosted, linux, x64, local-x64]` etiketine hedeflendi; temiz Docker runner konteynerlerinin ön kurulu Rust olmadan çalışabilmesi için `dtolnay/rust-toolchain@stable` öncesine otomatik `Ensure rustup` adımı eklendi.

### Düzeltilenler

- **Sorgu Geçmişi Tablo Yerleşimi ve Eski Tailwind CSS Paketi:** Eksik `v0.10.0`/`v0.11.0` Tailwind sınıflarını geri kazandırmak için `assets/vendor/app.css` yeniden derlendi ve 9 sütunun işlem butonlarını kesmeden sığması için Sorgu Geçmişi sütun genişlikleri sıkılaştırıldı (uzun alan adı, istemci adı, upstream ve kural kaynak rozetleri tooltip'li `truncate` ile kısaltıldı).

## [0.11.0] - 2026-12-29

### Eklenenler

- **Özel rDNS İstemci Keşfi, Sorgu Logu Gizliliği, CSV/JSON Dışa Aktarım ve İstatistikleri Sıfırlama:** Yerel yönlendirici/iç DNS sunucularından PTR istemci adı keşfi için `private_rdns_enabled` / `private_rdns_servers` (en fazla 8 IPv4/IPv6 veya `ip:port` sunucusu; Sorgu Geçmişi ve Aktif İstemcilerde `hostname_source: "rdns"` rozeti), sorgu logu kaydı öncesi GDPR uyumlu IP maskeleme (`anonymize_client_ip`: IPv4 `/24`, IPv6 `/48`) ve `query_log_ignored_domains` (en fazla 200 alan adı/son ek hariç tutma), kimlik doğrulamalı ve filtreli `GET /api/logs/export` (`format=csv|json`, `limit` `1..=50000`) ve onay istemli yerel `POST /api/stats/reset` (`{ deleted_logs, metrics_reset }`) özellikleri EN/TR/DE panel kontrolleriyle eklendi.
- **Yerleşik Çoklu-Node HA Senkronizasyonu (Primary / Replica):** Tek hata noktası olmayan (NO SPOF), HMAC-SHA256 doğrulamalı Primary-Replica yapılandırma senkronizasyonu (`SYNC_ROLE=primary|replica`, `SYNC_NODE_NAME`, `SYNC_PRIMARY_URL`, `SYNC_SECRET`, `SYNC_REPLICAS`, `SYNC_POLL_INTERVAL_SECS`, `SYNC_ALLOW_INSECURE_TLS`), hibrit push bildirimi + periyodik `?since=<rev>` pull eşitlemesi, canlı `ArcSwap` yenilemeli atomik veritabanı uygulaması, korumalı `/api/sync/status` ve `/api/sync/trigger` uç noktaları, salt-okunur Replica üst şeridi, Primary peer sağlık/gecikme tablosu ve EN/TR/DE yerelleştirmeli Ayarlar arayüzü eklendi.
- **Otomatik SSL / Let's Encrypt ACME (Cloudflare DNS-01) ve Kesintisiz TLS Sıcak Yeniden Yükleme:** Cloudflare DNS-01 `_acme-challenge` TXT oluşturma ve temizleme otomasyonlu saf Rust RFC 8555 ACME istemcisi (`ring` + `rcgen` + `reqwest`), atomik `0600` PEM depolama (`ACME_STORAGE_DIR`, varsayılan `./data/acme`), HTTPS/DoH, DoT ve DoQ dinleyicilerinde paylaşılan `ArcSwap` tabanlı `DynamicCertResolver` ile kesintisiz sertifika yenileme (manuel `TLS_CERT_PATH`/`TLS_KEY_PATH` yeniden yükleme dahil), Staging/Production seçimi, 12 saatte bir arka plan kontrolü (≤ 30 gün kala otomatik yenileme), korumalı `/api/tls/*` uç noktaları (`GET /api/tls/status`, `PUT /api/tls/acme`, `POST /api/tls/acme/renew`, `POST /api/tls/reload`) ve EN/TR/DE yerelleştirmeli Ayarlar **TLS ve Otomatik SSL (ACME)** paneli eklendi.
- **Bootstrap DNS, Fallback DNS ve EDNS İstemci Alt Ağı (ECS):** DoH/DoT (`tls://hostname`)/DoQ upstream alan adlarını döngüsel DNS sorgusu olmadan çözümleyen özel `bootstrap_dns` IP/IP:port sunucuları, yalnızca tüm birincil upstream sunucular başarısız olduğunda devreye giren `fallback_upstreams` listesi ve katı özel-IP gizlilik korumasıyla (IPv4 `/24`, IPv6 `/56`) isteğe bağlı `edns_client_subnet_enabled` / `edns_client_subnet_custom_ip` ECS iletimi, yedekleme desteği ve EN/TR/DE yerelleştirmeli Ayarlar arayüzü kontrolleri eklendi.
- **Genişletilmiş Engellenen Servis Kataloğu ve Engelleme Zamanlamaları:** Hazır engellenen servis kataloğu 16'dan **8 kategoride 64 servise** (`ai`, `dating`, `gaming`, `media`, `messaging`, `shopping`, `social`, `video`) genişletildi; yinelenen gün/saat engelleme zamanlamaları (`GET /api/services` artık `{ services, schedule, schedule_currently_active }` döner, `PUT /api/services/schedule` ile katı `HH:MM` aralıkları, haftanın günü seçimleri ve UTC saat dilimi farkı), yedekleme desteği ve EN/TR/DE yerelleştirmeli arama, kategori filtreleri, Engelleme Zamanlaması kartı ile istemci bazlı servis araması eklendi.
- **Grup Bazlı DNS / Split-DNS Görünümleri (`dns_groups`):** Profil tabanlı `dns_groups`, `client_profiles.group_id` (daha genel CIDR profillerinden miras yok), grup kapsamlı `local_records` ve `conditional_forwards` (grup silindiğinde kurallar global'e terfi etmeden kademeli olarak silinir), grup farkındalıklı DNS önbellek anahtarları, kullanım sayılarıyla `/api/dns-groups` CRUD uç noktaları, `?group_id=global|<id>` filtreleme, tam sistem yedeği desteği ve EN/TR/DE yerelleştirmeli yönetim arayüzü, kapsam kolonları/filtreleri ile grup rozetleri eklendi.
- **Abone Olunan İzin Listeleri (`list_type: block | allow`):** Uzak kaynakların yerel özel `$important` engel kurallarına uymaya devam ederken normal kara liste kaynaklarını kural atfıyla birlikte geçersiz kılan izin listesi olarak eklenebilmesi için `blocklist_sources.list_type` alanı (varsayılan `"block"`, veritabanı bağımsız SeaORM migrasyonu) eklendi. Tip değiştirildiğinde anlık bellek içi snapshot yenileme ve DNS önbelleği temizleme, katı doğrulama (geçersiz değerde `400 Bad Request`), geriye uyumlu kaynak/tam sistem yedekleri ve EN/TR/DE yerelleştirmeli panel seçici/düzenleme/rozet kontrollerini içerir.
- **Prometheus `/metrics` Uç Noktası:** Ek bağımlılık olmadan deterministik Prometheus metin biçimi `0.0.4` (`text/plain; version=0.0.4; charset=utf-8`) çıktısı veren `GET /metrics` uç noktası eklendi. Kilitsiz `DnsRuntimeMetrics` atomik sayaçları ve bellek içi anlık görüntülerle DNS sorgu/red/CNAME-cloaking/gecikme sayaçları, engelleme durumu, önbellek/kara liste/yerel/koşullu/istemci/DHCP sayıları, syslog-ingest sayaçları ve disk I/O yapmayan logstore çalışma zamanı sayaçlarını sunar. `protected_routes` altında bağlanmıştır (kimlik doğrulama kapalıyken açık, açıkken Bearer token veya oturum ister) ve OpenAPI belgelerine eklendi.
- **Tam Yapılandırma Yedeği ve Geri Yükleme (Teleporter):** Kimlik doğrulama korumalı `GET /api/system/backup` ve tek işlemde atomik `POST /api/system/restore` (`merge` / `replace` modları, 4 MiB sınır, ön doğrulama, canlı durum yenileme) uç noktaları eklendi. Çalışma zamanı ayarları, yerel DNS kayıtları, koşullu yönlendirmeler, kara liste kaynakları, özel kurallar, istemci profilleri ve statik DHCP kiraları yedeklenir; kimlik bilgileri, güvenlik duvarı/DHCP/syslog-ingest/logstore yapılandırmaları, dinamik kiralar ve sorgu logları dışarıda tutulur. Ayarlar arayüzü kontrolleri EN/TR/DE dillerinde yerelleştirildi ve OpenAPI belgelerine eklendi.
- **CNAME Cloaking Denetimi (Derin CNAME Engelleme):** Önbellekten veya upstream sunucudan dönen CNAME hedeflerini (yanıt başına en fazla `MAX_CNAME_DEPTH` benzersiz hedef) aktif engel/yeniden yazma kurallarına göre istemci bazlı denetleyen `cname_cloaking_enabled` ayarı (varsayılan `true`) eklendi; istemci başına engelleme istisnaları, istemci etiketleri, engellenen servisler ve sorgulanan alan adındaki açık izin listesi kurallarına uyar. Ayarlar paneli anahtarı EN/TR/DE dillerinde yerelleştirildi.
- **Kimlik Doğrulamasız `/healthz` Canlılık Uç Noktası:** Konteyner healthcheck'leri ve izleme araçları için kimlik doğrulamasından muaf, OpenAPI belgeli `GET /healthz` (`{"status":"ok","version":"..."}`) uç noktası eklendi.
- **Çoklu Mimari Docker / OCI Paketlemesi:** `linux/amd64`, `linux/arm64`, `linux/arm/v7` ve `linux/386` için `CAP_NET_BIND_SERVICE` yetkili ve `/healthz` healthcheck'li root olmayan `alpine:3.21` (`10001:10001`) çalışma ortamı kullanan `Dockerfile` (statik `musl` çok aşamalı derleme), `Dockerfile.prebuilt` (`dist/` arşiv paketleme), `.dockerignore` ve `docker-compose.yml` eklendi.

## [0.10.0] - 2026-12-28

### Eklenenler

- **Kara Liste Kaynağı Sync Durumu ve Görünürlük:** Kalıcı per-source sync durum alanları (`last_attempt_at`, `last_error`, `last_http_status`, `last_duration_ms`, `last_detected_format`, `last_skipped_lines`), `POST /api/sources/sync-all` için per-source sonuçlar (`failed_sources`, `results[]`), parse satır istatistikleri, source edit modalı ve API/panelde uzunluk + duplicate URL doğrulaması eklendi (EN/TR/DE).
- **Dayanıklı Blocklist Sync:** Per-source sync kilidi, sınırlı paralel sync-all (4 worker, deterministik sonuçlar), jitter'lı exponential backoff + `Retry-After` destekli retry, pinned HTTP client yeniden kullanımı, scheduler jitter, önceki kuralları/cache'i koruyan sıfır kural ve 304-without-cache koruması ve kaynak devre dışı bırakıldığında eski bellekteki kuralların temizlenmesi (yeniden enable'da taze fetch) eklendi.
- **AdGuard Uyumlu Filtre Motoru ve İndeksli Matcher:** `$important` gerçek öncelik sırası (important allow → important block → normal allow → normal block), `$denyallow=`, `$badfilter` (custom rule kimliği), `$ctag=`, genişletilmiş `$dnsrewrite=` desteği (PTR, MX, HTTPS, SVCB, SRV, çoklu RR birleştirme, CNAME çözümleme, `@@...$dnsrewrite` istisnaları), temkinli feed modifier kabulü (yalnızca exact kurallarda `$important`) ve wildcard/advanced kurallar için derlenmiş suffix-bucket/regex-prefilter indeksleri (~12× doğrusal taramadan hızlı benchmark) eklendi.
- **Filtering Log Kural Atfı ve İstatistikleri:** `query_logs` ve logstore `fields` içinde kalıcı eşleşen kural atfı (`matched_rule`, `matched_rule_kind`, `matched_rule_action`, `matched_source_id`, `matched_source_name`), Query Logs'ta tıklanabilir action/kind/source filtreli **Rule** kolonu, `/api/logs` attribution filtreleri, `/api/stats` `top_block_sources`/`top_block_rules` toplamları, Overview blok atıf kartları ve parse/skip neden kırılımı (`unsupported_modifier`, `wildcard_guard`, `wildcard_cap`, `invalid_or_unsupported`) eklendi.
- **Opt-In Feed Wildcard ve Dry-Run Önizleme:** Varsayılan kapalı `blocklist_feed_wildcards` ayarı ile guard'lı external feed wildcard/prefix çıkarımı (min 6 alfanümerik literal karakter, kaynak başına 2.000 pattern cap'i, `$important` wildcard kuralları atlanır, `||` base + subdomain genişletmesi) ve son sorgu logu domainlerine karşı etki önizlemesi sunan salt-okunur `GET /api/sources/{id}/wildcard-preview` dry-run endpoint'i + panel preview modalı eklendi.
- **İstemci Başına Politikalar:** Client profillerine MAC identifier'ları (exact IP → MAC → en uzun CIDR önceliği, DHCP/`client_identities` ile IP→MAC çözümü), `$ctag=` hedeflemeli istemci etiketleri (`device_*`, `os_*`, `user_*`), per-client blocked services ve SafeSearch override'ları (`NULL` = global, boş liste dahil özel override) ve parental servis kategorisi override'ları (`social`, `video`, `messaging`, `media`, `gaming`) eklendi; API/UI kontrolleri ve EN/TR/DE çevirileri tamamlandı.

### Düzeltilenler

- **Blocklist Sync Hata Yönetimi:** Non-2xx kaynak yanıtları artık `502 Upstream` dönüyor ve hata metadatası (`last_error`, HTTP durumu, süre) kaydedilirken aktif kurallar korunuyor; HTTP yanıtı olmayan hatalarda eski `last_http_status` temizleniyor.
- **Panel Yerleşim Düzeltmeleri:** Client profil modalı sabit başlık/alt buton, General/Policies sekmeleri ve iç kaydırmalı gövdeyle yeniden düzenlendi; Query Logs filtre ızgarası Filtrele butonu 2 ve 4 kolonlu yerleşimlerde satırı tam dolduracak şekilde dengelendi.

## [0.9.2] - 2026-12-27

### Değişiklikler

- **Deneysel Güvenlik Duvarı Uyarısı:** Ana makine güvenlik duvarı yönetimi, panelin Güvenlik Duvarı sekmesinde belirgin bir uyarı kutusuyla (EN/TR/DE) deneysel olarak işaretlendi; laboratuvar/test ortamında geri dönüş yoluyla doğrulanmadan üretimde kullanılmaması öneriliyor. README dosyasına da aynı deneysel uyarı eklendi.

### Dokümantasyon

- **README ve Ajan Rehberi:** README durumu v0.9.1 ile eşitlendi ve AGENTS.md içinde memo MCP kalıcı hafıza kontrolleri zorunlu hale getirildi.

## [0.9.1] - 2026-12-27

### Düzeltilenler

- **Log Deposu Host / Gönderen Sütunu:** Eski kayıtlarda `hostname` boş olduğunda `source_ip` üstünde görünen gereksiz `-` kaldırıldı; sütun artık sırasıyla `hostname` → `fields.devname` → `source_ip` önceliğiyle gösterim yapıyor, diskteki eski FortiGate kayıtlarını da `fortigate · <tür>` olarak etiketliyor, host/istemci hücrelerine `whitespace-nowrap` ekliyor ve `hostname` yoksa detay çekmecesinde `devname` bilgisini gösteriyor.

## [0.9.0] - 2026-12-27

### Eklenenler

- **Otomatik Log Akış Ayrımı ve Keşfi:** `GET /api/logstore/streams` uç noktası (Tantivy terim keşfi ve OpenAPI şemalarıyla) ve otomatik syslog akış sınıflandırması (`traffic`/`utm`/`event` alt türleriyle `fortigate`, uygulama adından türetilen servisler ve genel `syslog` yedeği) eklendi. **Log Deposu** sekmesine dinamik akış sekmeleri, alt tür filtre rozetleri ve cihaz (`hostname` / `source_ip`) seçicisi geldi.
- **Okunabilir FortiGate ve DNS Özetleri:** İndeksleme hattına ham `fields` alanlarını `_all` araması ve inceleme için koruyarak `format_fortigate_summary` eklendi; ayrıca geriye dönük uyumlu arayüz özetleyicisi sayesinde diskteki eski FortiGate kayıtları da yeniden indeksleme gerektirmeden okunabilir akış ve olay özetleriyle gösteriliyor.
- **Aksiyon Rozetleri, İstemci İsim Zenginleştirme ve Tıklayıp Filtrele:** **Log Deposu** tablosuna renkli `ACCEPT` / `DENY` / `TIMEOUT` ve DNS sonuç rozetleri, istemci profilleri ile DHCP kiralarından otomatik isim eşleştirme ve `hostname`, `source_ip`, `client_ip`, `mac`, aksiyon rozetleri ile detay çekmecesi alanları üzerinden tek tıkla filtreleme eklendi (indeksli alanlarda `field:value`, ekstra alanlarda güvenli `_all:"key value"`).
- **Log Kayıt Detay Çekmecesi:** Özet kartı, kategorize edilmiş alan grupları (**Kaynak ve İstemci**, **Hedef ve Servis**, **Politika ve Trafik**), filtrelenebilir `anahtar=değer` alanları, ham mesaj görünümü ve **DNS Sorgu Loglarında Gör** kısayolu içeren sağ yan inceleme çekmecesi eklendi (EN, TR ve DE yerelleştirmeleriyle).

## [0.8.2] - 2026-12-27

### Düzeltilenler

- **Log Deposu Önem Rozeti:** **Log Deposu** tablosunda syslog önem seviyesi olmayan DNS sorgu kayıtlarının JavaScript `Number(null) === 0` dönüşümü nedeniyle kırmızı acil durum rozeti olarak görünmesi düzeltildi; artık sade `-` gösteriliyor.

### Değişiklikler

- **Tek Seferlik Release Akışı:** GitHub Actions release iş akışı yalnızca `v*` etiketleri ve manuel `workflow_dispatch` ile çalışacak şekilde düzenlendi; böylece normal `main` push'larında yalnızca hızlı CI çalışır ve sürümler tek sefer derlenir.

## [0.8.1] - 2026-12-27

### Değişiklikler

- **Log Deposu Tablo Okunabilirliği:** **Log Deposu** tablosundaki ham önem sayıları ve JSON metinleri yerine renkli ve yerelleştirilmiş RFC 5424 önem rozetleri (`Acil`–`Hata Ayıklama`, EN/TR/DE), kompakt `kaynak · uygulama/servis` etiketleri, ayrı **Host / Gönderen** (`hostname` + `source_ip`) ve **İstemci** (`client_ip` + `mac`) sütunları ile açılır/kapanır `Alanlar (N)` anahtar-değer etiketleri eklendi.

### Düzeltilenler

- **Syslog Dinleyici Worker Kapanışı:** Gelen syslog istemci kimlik worker'ı `watch` kanalıyla nazikçe kapatılacak ve ilk temizleme (prune) tetiği ertelenecek şekilde güncellendi; böylece hızlı canlı yapılandırma değişikliklerinde devam eden SQLite sorgularının yarıda kesilmesi önlendi.

## [0.8.0] - 2026-12-27

### Eklenenler

- **Log Deposu Canlı İzleme (2 sn):** **Log Deposu** panel sekmesine 2 saniyelik otomatik yenileme (canlı izleme) anahtarı, canlı durum rozeti ve son güncelleme zaman damgası eklendi (EN, TR ve DE yerelleştirmeleriyle).
- **Diskteki Toplam Log Sayacı:** Günlük bölümlerdeki tüm kalıcı belgeleri sayan `LogStore::total_records()` ve `LogStoreStatus.total_records` alanı eklendi; çalışma zamanı sayaçlarının servis yeniden başlatıldığında sıfırlandığını açıklayan bilgi notuyla birlikte özet şeridinde gösteriliyor.

### Değişiklikler

- **Tam Ortam Değişkeni Referansı (`.env.example`):** Güvenlik, ters proxy (`TRUSTED_PROXIES`, `CORS_ALLOWED_ORIGINS`, `ALLOWED_HOSTS`, `BLOCKLIST_ALLOW_PRIVATE_URLS`) ve Ed25519 otomatik güncelleyici (`UPDATE_ALLOW_DOWNGRADE`, `UPDATE_SIGNING_PUBLIC_KEY`, `UPDATE_REQUIRE_SIGNATURE`) ortam değişkenlerinin tamamı belgelendi.

## [0.7.0] - 2026-12-27

### Eklenenler

- **Gömülü Tantivy Log Deposu:** Günlük bölümlendirme, yapılandırılabilir saklama süresi ve disk limiti (`LOGSTORE_RETENTION_DAYS`, `LOGSTORE_MAX_DISK_BYTES`), DNS sorgu ve syslog alımı ile özel **Log Deposu** panel sekmesine sahip isteğe bağlı gömülü tam metin log deposu (`LOGSTORE_ENABLED=true`) eklendi.
- **Gelen Syslog Dinleyici ve İstemci Kimlik Keşfi:** Kaynak IP izin listesi, hız sınırlaması ve otomatik IP-alan adı eşleştirmesi (`client_identities`) ile sorgu kayıtlarını ve aktif istemci görünümünü zenginleştiren isteğe bağlı gelen syslog dinleyici (UDP, TCP, isteğe bağlı TLS ve Unix soket — `SYSLOG_INGEST_*`) eklendi.
- **Güvenlik Duvarı Yönetimi ve Denetim Kaydı:** `inet dnsrust` nftables kural yönetimi, kalıcı güvenlik duvarı denetim geçmişi (`firewall_audits`), özel **Güvenlik Duvarı** panel sekmesi ve `scripts/install-linux.sh` içinde otomatik `CAP_NET_ADMIN` servis yetkisi (`systemd` ve `OpenRC`) eklendi.
- **OpenAPI Şema Tanımları (`utoipa`):** API uç noktaları ve şemaları `utoipa` OpenAPI tanımlarıyla belgelendi.

### Değişiklikler

- **Yenilenen Panel Gezinme Tasarımı:** İki satıra kırılan üst sekme çubuğu yerine, 4 mantıksal gruba (**İzleme**, **DNS ve Filtreleme**, **Ağ ve Güvenlik**, **Sistem**) ayrılmış, inline SVG ikonlu, masaüstünde daraltılabilir (`256px` / `72px`) sol kenar çubuğu, mobilde kayarak açılan çekmece menü ve ince tek satır üst araç çubuğuna geçildi (EN, TR ve DE yerelleştirmeleriyle).

## [0.6.6] - 2026-12-20

### Güvenlik

- **Kimlik Doğrulama ve Kurulum Sıkılaştırması:** Korumalı API uç noktalarında Bearer token doğrulaması zorunlu hale getirildi, ilk yönetici kurulumu yarış durumlarına (race condition) karşı sıralı kilit altına alındı ve kimlik bilgisi saklama/doğrulama süreçleri sıkılaştırıldı.
- **CORS, CSRF ve HTTP Güvenlik Başlıkları:** CORS varsayılan olarak kısıtlandı (`CORS_ALLOWED_ORIGINS` üzerinden yapılandırılabilir), durum değiştiren uç noktalar için CSRF koruması ve savunmacı HTTP güvenlik başlıkları eklendi, dahili bilgilerin sızmasını önlemek için `5xx` hata yanıtları sadeleştirildi.
- **Güvenilen Proxy, Hız Sınırlama ve DoH Sıkılaştırması:** İletilen istemci IP başlıklarına güvenmeden önce `TRUSTED_PROXIES` kontrolü zorunlu kılındı, bellek tükenmesini önlemek için bellek içi hız sınırlayıcılar sınırlandırıldı ve DNS-over-HTTPS (`/dns-query`) işleme süreci sıkılaştırıldı.
- **Otomatik Güncelleyici Bütünlüğü ve Ed25519 Doğrulaması:** Sürüm `SHA256SUMS.txt` dosyaları için isteğe bağlı Ed25519 kriptografik imza doğrulaması (`UPDATE_SIGNING_PUBLIC_KEY` / `UPDATE_REQUIRE_SIGNATURE`) eklendi, indirme URL doğrulaması ve akış (streaming) okuma boyut sınırları getirildi.
- **DHCP Sahteciliği ve Yansıma Koruması:** Rezerve veya ele geçirilmeye müsait istemci alan adlarının (WPAD dahil) otomatik yerel DNS kaydı oluşturması engellendi, `DHCPDECLINE` ve `DHCPRELEASE` isteklerinde kiralama sahipliği doğrulandı ve UDP yansıma (reflection) vektörleri kapatıldı.
- **Engelleme Listesi SSRF, Syslog ve TLS Sıkılaştırması:** Engelleme listesi indirmelerinde özel ve yerel (loopback) ağ adresleri varsayılan olarak engellendi (isteğe bağlı olarak `BLOCKLIST_ALLOW_PRIVATE_URLS=true` ile açılabilir), syslog iletimi, HTTPS yönlendirme ana bilgisayar güvenliği, TLS/gövde sınırları ve ayar doğrulamaları sıkılaştırıldı.
- **DNS Çözümleyici ve Kural Motoru Sıkılaştırması:** Geçici upstream hatalarının DNS önbelleğinde sabitlenmesi durduruldu, UDP `ANY` yanıtları RFC 8482 uyumlu şekilde küçültüldü, eşzamanlı upstream sorguları sınırlandırıldı ve özel filtre kuralları düzenli ifade (ReDoS) saldırılarına karşı korundu.

### Düzeltilenler

- **Linux Otomatik Güncelleyici Yeniden Başlatma:** Atomik ikili dosya değişimi sonrasında `/proc/self/exe` yolunun silinmiş hedefe işaret ettiği Linux ortamlarında yeniden başlatma (respawn) sorunu düzeltildi.
- **SQLite Kilit Çakışması:** Eşzamanlı sorgu günlüğü yazımı sırasında oluşan `database is locked` hatalarını gidermek için SQLite WAL modu, `busy_timeout` ve tek bağlantılı havuz yapılandırması etkinleştirildi.

### Performans

- **SQL Zaman Serisi ve İstatistik Önbelleği:** Panel zaman serisi toplulaştırması SQL sorgularına taşındı ve hesaplanan panel istatistikleri Moka önbelleğine alındı.
- **Daha Hızlı Panel Açılışı:** Çalışma zamanı CDN Tailwind derlemesi önceden derlenmiş statik CSS ile değiştirildi ve panel başlangıç verilerinin yüklenmesi paralelleştirildi.

### Değişiklikler

- **Operasyonel Ortam Değişkenleri:**
  - `TRUSTED_PROXIES`: İletilen istemci IP başlıklarına güvenilecek ters proxy IP veya CIDR adreslerinin virgülle ayrılmış listesi.
  - `CORS_ALLOWED_ORIGINS`: Çapraz kaynaklı (cross-origin) API isteklerine izin verilen kaynakların virgülle ayrılmış listesi.
  - `BLOCKLIST_ALLOW_PRIVATE_URLS`: Engelleme listesi kaynakları bilinçli olarak özel/yerel ağ adreslerinde barındırılıyorsa `true` olarak ayarlayın (varsayılan: `false`).
  - `UPDATE_SIGNING_PUBLIC_KEY` (ve `UPDATE_REQUIRE_SIGNATURE`): SHA-256 doğrulamasına ek olarak imzalı sürüm doğrulama listelerini doğrulamak için kullanılan Base64/hex Ed25519 açık anahtarı.

## [0.6.5] - 2026-12-12

### Eklenenler

- **Yetkisiz (Rogue) DHCP Ön Kontrol Koruması:** Dahili DHCP sunucusu etkinleştirilmeden önce ağda mevcut bir DHCP sunucusu olup olmadığını denetleyen RFC 2131 UDP 68 taraması ve ön kontrol koruması eklendi.
- **DHCP Çakışma Arayüzü ve Çoklu Dil Geri Bildirimi:** Web panelinde DHCP tarama hataları, çakışma uyarıları ve bilinçli geçersiz kılma (override) kontrolleri tüm desteklenen dillerde görünür hale getirildi.

### Düzeltilenler

- **Yerel Geliştirme Yetkileri (`dev.sh`):** Yerel geliştirme sırasında ayrıcalıklı DNS ve DHCP portlarını bağlayabilmek için `scripts/dev.sh` betiği `setpriv` üzerinden ortam (ambient) `CAP_NET_BIND_SERVICE` yetkisi verecek şekilde güncellendi.

## [0.6.4] - 2026-12-03

### Eklenenler

- **Aktif İstemciler Görünümü:** Web paneline aktif istemci keşif görünümü ve istemci bazlı sorgu hacmi, engellenen istekler ile son etkinlikleri toplulaştıran API uç noktası eklendi.

## [0.6.3] - 2026-12-03

### Değişiklikler

- **Sürüm Paketlemesi:** Sürüm üst verileri güncellendi ve çoklu platform sürüm arşivleri yeniden oluşturuldu.

## [0.6.2] - 2026-12-03

### Düzeltilenler

- **Panel API İstekleri:** `apiFetch` yardımcı işlevinde özel başlıklar birleştirilirken `Content-Type` başlığının korunması sağlandı.

## [0.6.1] - 2026-12-03

### Eklenenler

- **32-Bit Statik Linux Hedefleri:** `armv7` (`armv7-unknown-linux-musleabihf`) ve `i686` (`i686-unknown-linux-musl`) mimarileri için tam statik `musl` sürüm derlemeleri eklendi.
- **Genişletilmiş Genel Sürüm Dokümantasyonu:** Genel `dnspub` README dosyası otomatik güncelleme, `systemd` ve Alpine `OpenRC` servis yönetimi ile Windows kurulum adımlarını içerecek şekilde genişletildi.

### Düzeltilenler

- **Alpine Linux ve POSIX `sh` Kurulum Betiği:** `scripts/install-linux.sh` betiği Alpine Linux `OpenRC` ortamları için POSIX `/bin/sh` uyumlu hale getirildi ve OpenRC üzerinde ayrıcalıklı port bağlama yapılandırması otomatikleştirildi.

## [0.6.0] - 2026-11-28

### Eklenenler

- **Dahili IPv4 DHCP Sunucusu:** Statik MAC-IP rezervasyonları, otomatik yerel DNS kaydı oluşturma, tam kiralama/olay günlüğü ve web arayüzünde özel DHCP sekmesi içeren isteğe bağlı saf Rust IPv4 DHCP sunucusu eklendi.
- **RFC 5424 Syslog İletimi:** Uygulama ve DNS sorgu günlükleri için Unix soketi, UDP ve TCP üzerinden yapılandırılmış syslog iletimi, çalışma zamanında canlı yeniden yapılandırma ve Ayarlar arayüz kartı eklendi.

## [0.5.0] - 2026-11-27

### Eklenenler

- **DNS-over-QUIC (DoQ):** UDP, TCP, DoT ve DoH protokollerinin yanında yerel DoQ dinleyici desteği eklendi.
- **HTTP API Entegrasyon Test Paketi:** Yönetim API uç noktalarını kapsayan uçtan uca entegrasyon testleri eklendi.

## [0.4.0] - 2026-11-27

### Eklenenler

- **Gelişmiş Filtreleme ve Engelleme Modları:** Yapılandırılabilir engelleme modları, tek tıkla engellenen servis profilleri, SafeSearch zorlaması, gelişmiş AdGuard kural desteği ve panel zaman serisi grafikleri eklendi.
- **İstemci Profilleri, Erişim Listeleri (ACL) ve Hız Sınırlama:** İstemci bazlı filtreleme profilleri, DNS erişim kontrol listeleri (ACL) ve IP başına DNS hız sınırlama eklendi.
- **TLS, Upstream Havuzu ve İyimser Önbellekleme:** Doğrudan HTTPS/DoH TLS sonlandırma, çoklu upstream çözümleyici havuz stratejileri, kalıcı disk engelleme listesi önbelleği ve iyimser DNS önbellek yenileme desteği eklendi.

### Düzeltilenler

- **Ayarlar Düzeni Hizalaması:** Web panelindeki iki sütunlu Ayarlar ızgarası dengelendi ve form giriş alanları hizalandı.
