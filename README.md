# SQL Server Hızlı Kontrol

SQL Server'ınızda yedek, ayar ve bekleme durumunu hızlıca görün. Tek dosya, kurulum yok, salt okunur.

## Kullanım
1. `sql_hizli_kontrol.sql` dosyasını SSMS'te açın.
2. F5 ile çalıştırın (SQL Server 2016+, `VIEW SERVER STATE` ve `msdb` okuma izni).

## Sonuçlar ne anlatır
- **Yedekler:** `TamYedek` boş veya eskiyse veri kaybı riski var. Model FULL iken `LogYedek` boşsa log dosyası büyümeye devam eder.
- **Ayarlar:** `max server memory` 2147483647 ise sınır konmamış demektir. `OtoKucultme` 1 ise kapatmayı düşünün. `xp_cmdshell` 1 ise gerçekten gerekli mi bakın.
- **Beklemeler:** En üstteki satırlar sunucunun zamanını en çok neyin yediğini gösterir.

Sonuçlarda sunucu ve veritabanı adları görünür; paylaşmadan önce gözden geçirin.

## Tam sağlık raporu
Pahalı sorgular, kilitlenme, eksik ve kullanılmayan indeksler, parçalanma ve yazılı çözüm önerileri için:
[Bionluk ilanı](https://bionluk.com/mkpala/SQL-Server-yavaslik-ve-yedekleme-sorununuzu-cozerim-918511)

---

## English Quick Start

Single read-only T-SQL health check script (no install, zero writes) that surfaces stale/missing FULL & LOG backups, risky server settings (`max server memory`, `AUTO_SHRINK`, `xp_cmdshell`), and top wait stats.

1. Open `sql_hizli_kontrol.sql` in SSMS.
2. Press **F5** (SQL Server 2016+, requires `VIEW SERVER STATE` and `msdb` read permission).
3. Review output before sharing externally (it includes server and database names).

- **English Backup-Only Check (MIT):** [mkpala/sql-server-backup-check](https://github.com/mkpala/sql-server-backup-check)
- **Client-Ready PowerShell HTML Risk Report ($19 one-time):** [SQL Server Backup & Recovery Risk Report (Gumroad)](https://kerempala.gumroad.com/l/nboed) — generates a standalone branded HTML report with risk scores, FULL/DIFF/LOG gaps, `copy_only`/restore history checks, and remediation actions.

### Scope & Limitations (Important)
This script is a **fast day-1 handover triage**, not proof of recoverability:
- It queries `msdb` metadata only — it **cannot** prove that backup files exist on disk, are uncorrupted, or can be restored within your RTO/RPO.
- Real verification requires **testing actual restores** (or continuous log shipping / automated restore jobs). See [SQL Server Science — Proving the Restore](https://www.sqlserverscience.com/series/proving-the-restore/) for a thorough guide.
