/* ==================================================================
   Rollback for db/compress_large_tables.sql
   Rebuilds the four tables uncompressed again. Run outside store
   hours, like the forward script. Safe to re-run.

   The tables grow back to their uncompressed size (434 MB on
   2026-12-30, more by the time this runs), so check there is room
   under the 1,000 MB cap first.
   ================================================================== */

SET NOCOUNT ON;
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Audit')
             AND data_compression_desc <> 'NONE')
    ALTER TABLE dbo.Audit REBUILD WITH (DATA_COMPRESSION = NONE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Audit done');
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Payments')
             AND data_compression_desc <> 'NONE')
    ALTER INDEX ALL ON dbo.Payments REBUILD WITH (DATA_COMPRESSION = NONE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Payments done');
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.Issuances')
             AND data_compression_desc <> 'NONE')
    ALTER INDEX ALL ON dbo.Issuances REBUILD WITH (DATA_COMPRESSION = NONE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  Issuances done');
GO

IF EXISTS (SELECT 1 FROM sys.partitions
           WHERE object_id = OBJECT_ID('dbo.DR_Items')
             AND data_compression_desc <> 'NONE')
    ALTER INDEX ALL ON dbo.DR_Items REBUILD WITH (DATA_COMPRESSION = NONE);
PRINT CONCAT(CONVERT(varchar(8), SYSDATETIME(), 108), '  DR_Items done');
GO
