/* ==================================================================
   Database space  --  compress the four big tables
   Written 2026-12-30.  Safe to re-run: a table that is already
   compressed is skipped.
   Rollback: db/rollback_compress_large_tables.sql

   RUN IT OUTSIDE STORE HOURS, after db/pos_new_sale.sql (so the two
   indexes that script adds are compressed too). Production is SQL
   Server Web Edition, which rebuilds a table offline: while a table
   is being rebuilt nothing can read or save it, POS included.
   Measured on a copy of the dev database (the four tables at 350 MB):
   the whole script took 20 seconds, the longest table 7 seconds.
   Allow a few minutes on the shared production server.
   ------------------------------------------------------------------
   PROBLEM
     The hosting plan caps the data file at 1,000 MB. When it is full,
     every save fails, POS included. On 2026-12-30 production used
     455 MB, and 434 MB of that is four tables:
       DR_Items    162 MB   sale lines      305,882 rows
       Issuances   142 MB   sales           188,915 rows
       Audit        83 MB   stock ledger    316,153 rows
       Payments     47 MB   payments        184,018 rows
     They grew about 10 - 16 MB a month from July to November 2026 and
     35 MB in December 2026. At December's pace the cap is about 15
     months away.
     Most of their columns are nvarchar(500) holding short, repeated
     values (company, warehouse, created_by, status), stored
     uncompressed.

   FIX
     PAGE compression. It is available in every edition since SQL
     Server 2016 SP1; on 2026-12-30 production (SQL Server 2022 Web
     Edition) accepted a compression estimate, which an edition
     without it refuses.
     On a copy of the dev database the four tables went from 350 MB
     to 55 MB (84% smaller), and the whole database from 389 MB used
     to 76 MB. ROW compression alone would give 50%. Production should
     end near 100 MB used of its 1,000 MB.

     The app does not change: compression is invisible to queries. It
     costs a little CPU when a page is read or written; in exchange a
     scan reads about six times fewer pages, so the POS stock re-sync
     and the reports read less.

     The data file keeps its size (489 MB); the space freed inside it
     is reused before the file grows again. Do not shrink the file
     afterwards: shrinking fragments every index.
   ================================================================== */

SET NOCOUNT ON;
GO

/* Audit is a heap (no clustered index), so the table is rebuilt. */
IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Audit')
             AND data_compression_desc <> 'PAGE')
    ALTER TABLE dbo.Audit REBUILD WITH (DATA_COMPRESSION = PAGE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Audit done');
GO

/* ALTER INDEX ALL: the clustered index (the table itself) and every
   nonclustered index on it. */
IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Payments')
             AND data_compression_desc <> 'PAGE')
    ALTER INDEX ALL ON dbo.Payments REBUILD WITH (DATA_COMPRESSION = PAGE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Payments done');
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Issuances')
             AND data_compression_desc <> 'PAGE')
    ALTER INDEX ALL ON dbo.Issuances REBUILD WITH (DATA_COMPRESSION = PAGE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Issuances done');
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.DR_Items')
             AND data_compression_desc <> 'PAGE')
    ALTER INDEX ALL ON dbo.DR_Items REBUILD WITH (DATA_COMPRESSION = PAGE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  DR_Items done');
GO

/* Result: size of each table now, and the whole database. */
SELECT
    OBJECT_NAME(ps.object_id) AS table_name,
    CAST(SUM(ps.reserved_page_count) * 8 / 1024.0 AS decimal(9,1)) AS reserved_mb
FROM sys.dm_db_partition_stats ps
WHERE ps.object_id IN (OBJECT_ID('dbo.Audit'), OBJECT_ID('dbo.Payments'),
                       OBJECT_ID('dbo.Issuances'), OBJECT_ID('dbo.DR_Items'))
GROUP BY ps.object_id
ORDER BY reserved_mb DESC;

SELECT
    CAST(SUM(reserved_page_count) * 8 / 1024.0 AS decimal(9,1)) AS database_used_mb
FROM sys.dm_db_partition_stats;
GO
