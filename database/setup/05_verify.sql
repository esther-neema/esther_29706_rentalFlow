-- =============================================================================
-- Script      : 05_verify.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Confirm the PDB, admin user, tablespaces and archive log mode.
--               The output is saved to screenshots/05_verify_output.txt
-- Run as      : esther_admin connected to the PDB, from the project folder:
--               CONNECT esther_admin/esther@//localhost:1521/mon_29706_esther_rentalflow_db
--               @database/setup/05_verify.sql
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SET TRIMSPOOL ON

SPOOL screenshots/05_verify_output.txt

-- When and where this was run.
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')  AS run_date_time,
       SYS_CONTEXT('USERENV', 'CON_NAME')          AS pdb_name,
       USER                                        AS connected_user
FROM   dual;

-- 1. The PDB exists and is open.
COLUMN name FORMAT A35
SELECT name, open_mode, TO_CHAR(open_time, 'YYYY-MM-DD HH24:MI') AS opened_at
FROM   v$pdbs;

-- 2. The admin user's default and temporary tablespaces.
COLUMN username FORMAT A15
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
SELECT username, default_tablespace, temporary_tablespace, account_status
FROM   dba_users
WHERE  username = 'ESTHER_ADMIN';

-- Quotas on the data and index tablespaces (-1 means UNLIMITED).
COLUMN tablespace_name FORMAT A20
SELECT tablespace_name, max_bytes,
       CASE WHEN max_bytes = -1 THEN 'UNLIMITED' END AS quota
FROM   dba_ts_quotas
WHERE  username = 'ESTHER_ADMIN';

-- 3. Each tablespace with its size, autoextend setting, next step and maximum size.
COLUMN file_name FORMAT A30
SELECT tablespace_name,
       'DATA'                                         AS file_type,
       ROUND(bytes / 1024 / 1024)                     AS size_mb,
       autoextensible,
       ROUND(increment_by * 8192 / 1024 / 1024)       AS next_mb,
       ROUND(maxbytes / 1024 / 1024)                  AS max_mb
FROM   dba_data_files
WHERE  tablespace_name LIKE 'RENTALFLOW%'
UNION ALL
SELECT tablespace_name, 'TEMP',
       ROUND(bytes / 1024 / 1024),
       autoextensible,
       ROUND(increment_by * 8192 / 1024 / 1024),
       ROUND(maxbytes / 1024 / 1024)
FROM   dba_temp_files
WHERE  tablespace_name LIKE 'RENTALFLOW%'
ORDER  BY 1;

-- 4. The archive log mode of the database.
SELECT name AS cdb_name, log_mode FROM v$database;

SPOOL OFF
