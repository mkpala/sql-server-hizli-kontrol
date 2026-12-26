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
