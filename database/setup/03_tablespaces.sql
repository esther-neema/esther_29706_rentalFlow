-- =============================================================================
-- Script      : 03_tablespaces.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Create the data, index and temporary tablespaces, and make
--               them the admin user's default tablespaces with quotas.
-- Run as      : esther_admin (DBA) connected to the PDB
--               CONNECT esther_admin/esther@//localhost:1521/mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SHOW CON_NAME

-- Put the new files in the same folder as the PDB's SYSTEM data file.
-- (Works with both Windows "\" and Linux "/" paths.)
COLUMN pdb_dir NEW_VALUE pdb_dir NOPRINT
SELECT SUBSTR(file_name, 1,
              GREATEST(INSTR(file_name, '\', -1), INSTR(file_name, '/', -1))) AS pdb_dir
FROM   dba_data_files
WHERE  tablespace_name = 'SYSTEM';

-- Task 3: data tablespace (tables).
CREATE TABLESPACE rentalflow_data
  DATAFILE '&pdb_dir.rentalflow_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Index tablespace (indexes are kept apart from table data).
CREATE TABLESPACE rentalflow_idx
  DATAFILE '&pdb_dir.rentalflow_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace (sorting and large queries).
CREATE TEMPORARY TABLESPACE rentalflow_temp
  TEMPFILE '&pdb_dir.rentalflow_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Make them the admin user's defaults, with unlimited quota on data and index.
ALTER USER esther_admin
  DEFAULT TABLESPACE rentalflow_data
  TEMPORARY TABLESPACE rentalflow_temp
  QUOTA UNLIMITED ON rentalflow_data
  QUOTA UNLIMITED ON rentalflow_idx;

-- Quick check.
COLUMN tablespace_name FORMAT A20
SELECT tablespace_name, contents, status
FROM   dba_tablespaces
WHERE  tablespace_name LIKE 'RENTALFLOW%';
