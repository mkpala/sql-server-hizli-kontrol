/* SQL Server hızlı kontrol (2016+): sunucu, ayarlar, yedekler, beklemeler.
   SALT OKUNUR: hiçbir ayarı veya veriyi değiştirmez. İzin: VIEW SERVER STATE ve msdb okuma.
   Bekleme sayıları sunucu son açıldığından beri birikir; yeni açılmışsa yanıltır. */
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT '1. Sunucu' AS Bolum, SERVERPROPERTY('ProductVersion') AS Surum, SERVERPROPERTY('Edition') AS Baski,
       sqlserver_start_time AS Acilis, cpu_count AS CPU, physical_memory_kb/1024 AS RAM_MB
FROM sys.dm_os_sys_info;

SELECT '2. Ayarlar' AS Bolum, name AS Ayar, value_in_use AS Deger
FROM sys.configurations
WHERE name IN ('max server memory (MB)','max degree of parallelism','cost threshold for parallelism',
               'optimize for ad hoc workloads','backup compression default','xp_cmdshell');

/* TamYedek boşsa veya eskiyse risk. FULL modelde LogYedek boşsa log dosyası sürekli büyür. */
SELECT '3. Yedekler' AS Bolum, d.name AS Veritabani, d.recovery_model_desc AS Model,
       MAX(CASE WHEN b.type='D' THEN b.backup_finish_date END) AS TamYedek,
       MAX(CASE WHEN b.type='I' THEN b.backup_finish_date END) AS FarkYedek,
       MAX(CASE WHEN b.type='L' THEN b.backup_finish_date END) AS LogYedek,
       d.page_verify_option_desc AS SayfaDogrulama, d.is_auto_shrink_on AS OtoKucultme
FROM sys.databases d
LEFT JOIN msdb.dbo.backupset b ON b.database_name = d.name AND b.is_copy_only = 0
WHERE d.name <> 'tempdb'
GROUP BY d.name, d.recovery_model_desc, d.page_verify_option_desc, d.is_auto_shrink_on
ORDER BY TamYedek;

/* Zararsız arka plan beklemeleri elendi. */
SELECT TOP 10 '4. Beklemeler' AS Bolum, wait_type AS Tur, wait_time_ms/1000 AS Toplam_sn, waiting_tasks_count AS Adet,
       CAST(100.0*wait_time_ms/NULLIF(SUM(wait_time_ms) OVER(),0) AS decimal(5,1)) AS Yuzde
FROM sys.dm_os_wait_stats
WHERE wait_type NOT LIKE '%SLEEP%' AND wait_type NOT LIKE '%IDLE%' AND wait_type NOT LIKE '%QUEUE%'
  AND wait_type NOT LIKE 'XE[_]%' AND wait_type NOT LIKE 'BROKER[_]%' AND wait_type NOT LIKE 'HADR[_]%'
  AND wait_type NOT LIKE 'PREEMPTIVE[_]%'
  AND wait_type NOT IN ('WAITFOR','CLR_AUTO_EVENT','CLR_MANUAL_EVENT','REQUEST_FOR_DEADLOCK_SEARCH',
      'SQLTRACE_BUFFER_FLUSH','SOS_WORK_DISPATCHER','STARTUP_DEPENDENCY_MANAGER','PWAIT_ALL_COMPONENTS_INITIALIZED',
      'CHKPT','AZURE_IMDS_VERSIONS','WAIT_XTP_HOST_WAIT','CHECKPOINT_QUEUE','DIRTY_PAGE_POLL','SP_SERVER_DIAGNOSTICS_SLEEP')
ORDER BY wait_time_ms DESC;

