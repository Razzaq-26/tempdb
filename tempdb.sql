
/*TempDB: scratch area And it's used for all kinds of stuff*/

--Joins, aggregations

--Cursors

--Sorting, hash matches, spools

--Temp tables, table variables

--Version store


--Check file size and free space for the current database

SELECT
    DB_NAME() AS DatabaseName,
    name AS LogicalFileName,
    type_desc AS FileType,
    size * 8 / 1024.0 AS SizeMB,
    FILEPROPERTY(name, 'SpaceUsed') * 8 / 1024.0 AS UsedMB,
    (size - FILEPROPERTY(name, 'SpaceUsed')) * 8 / 1024.0 AS FreeMB,
    CAST(
        ((size - FILEPROPERTY(name, 'SpaceUsed')) * 100.0 / size)
        AS DECIMAL(5,2)
    ) AS FreePercent
FROM sys.database_files;

--to check the external, internal object of tempdb

SELECT 
    SUM(unallocated_extent_page_count) * 8 / 1024 AS free_space_mb,
    SUM(user_object_reserved_page_count) * 8 / 1024 AS user_objects_mb,
    SUM(internal_object_reserved_page_count) * 8 / 1024 AS internal_objects_mb,
    SUM(version_store_reserved_page_count) * 8 / 1024 AS version_store_mb,
    SUM(mixed_extent_page_count) * 8 / 1024 AS mixed_extent_mb
FROM sys.dm_db_file_space_usage;

SELECT getdate() AS runtime, 
SUM(user_object_reserved_page_count)*8 as usr_obj_kb,
SUM(internal_object_reserved_page_count)*8 as internal_obj_kb,
SUM(version_store_reserved_page_count)*8 as version_store_kb,
SUM(unallocated_extent_page_count)*8 as freespace_kb,
SUM(mixed_extent_page_count)*8 as mixedextent_kb
FROM sys.dm_db_file_space_usage

-- autogrowth, size , growth_increment_value

 SELECT name AS file_name,
       type_desc AS file_type,
       size * 8.0 / 1024 AS size_mb,
       max_size * 8.0 / 1024 AS max_size_mb,
       CAST (IIF (max_size = 0, 0, 1) AS BIT) AS is_autogrowth_enabled,
       CASE WHEN growth = 0 THEN growth
            WHEN growth > 0 AND is_percent_growth = 0 THEN growth * 8.0 / 1024
            WHEN growth > 0 AND is_percent_growth = 1 THEN growth
       END AS growth_increment_value,
       CASE WHEN growth = 0 THEN 'Autogrowth is disabled.'
            WHEN growth > 0 AND is_percent_growth = 0 THEN 'Megabytes'
            WHEN growth > 0 AND is_percent_growth = 1 THEN 'Percent'
       END AS growth_increment_value_unit
FROM tempdb.sys.database_files;


--check hte size of the database

EXEC sp_spaceused;


 /* extended event */

--       Query	                             Purpose

--tempdb_file_overview	        File sizes, used/free per tempdb file

--tempdb_space_breakdown	    Totals for user/internal/version store/unallocated

--top_sessions_by_tempdb	    Top sessions (SPIDs) by tempdb allocation

--top_requests_by_tempdb	    Active requests using most tempdb (includes SQL snippet)

--top_tempdb_objects	        Objects in tempdb consuming the most space

--version_store_overview	    Quick view of version store pages and related info



/*what type of contention like metadata, object (pfs,gam,sgam), locking contention */

--PAGELATCH = physical page contention (tempdb allocation, hot pages) — fix with design/config changes.

--LCK_M = logical row/table contention — fix with indexing, isolation level, shorter transactions.

--CXPACKET/THREADPOOL = parallelism/CPU contention — fix with MAXDOP, cost threshold, query tuning.

--WRITELOG = I/O contention on log — fix with faster log disk, fewer/larger transactions.

--HADR_SYNC_COMMIT = network/replica contention — fix with network, replica hardware, or switch to async.


