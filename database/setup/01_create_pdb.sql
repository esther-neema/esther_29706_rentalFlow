-- =============================================================================
-- Script      : 01_create_pdb.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Create the pluggable database, open it, save its state,
--               and set the EM Express HTTPS port (Task 5).
-- Run as      : SYS AS SYSDBA, connected to the container root (CDB$ROOT)
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

-- Make sure we are in the root container before creating a PDB.
SHOW CON_NAME

-- Task 1: create the PDB.
-- Name pattern: GroupName_StudentID_FirstName_ProjectName_DB
--               mon_29706_esther_rentalflow_db  (30 characters)
-- The new PDB is a copy of PDB$SEED. FILE_NAME_CONVERT tells Oracle where
-- to put the new data files: the seed's folder name is replaced by the PDB
-- name (both lower and upper case, because Windows paths are often upper case).
-- pdb_owner is the technical admin that Oracle requires when a PDB is created.
-- Our own admin user (esther_admin) is created in 02_create_user.sql.
CREATE PLUGGABLE DATABASE mon_29706_esther_rentalflow_db
  ADMIN USER pdb_owner IDENTIFIED BY esther
  FILE_NAME_CONVERT = ('pdbseed', 'mon_29706_esther_rentalflow_db',
                       'PDBSEED', 'MON_29706_ESTHER_RENTALFLOW_DB');

-- Open the PDB in read/write mode.
ALTER PLUGGABLE DATABASE mon_29706_esther_rentalflow_db OPEN;

-- Save its state, so it opens by itself after the CDB restarts.
ALTER PLUGGABLE DATABASE mon_29706_esther_rentalflow_db SAVE STATE;

-- Check: the PDB exists and is open.
COLUMN name FORMAT A35
SELECT con_id, name, open_mode
FROM   v$pdbs
WHERE  name = UPPER('mon_29706_esther_rentalflow_db');

-- Task 5: EM Express HTTPS port for this PDB.
-- Port 55xx, where xx = last two digits of the student ID (29706 -> 06).
-- Two containers cannot use the same port (ORA-44718). If the root already
-- uses 5506, move the root to the usual default port 5500 first.
BEGIN
  IF DBMS_XDB_CONFIG.GETHTTPSPORT = 5506 THEN
    DBMS_XDB_CONFIG.SETHTTPSPORT(5500);
  END IF;
END;
/
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS root_https_port FROM dual;

ALTER SESSION SET CONTAINER = mon_29706_esther_rentalflow_db;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5506);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS https_port FROM dual;

-- Go back to the root container.
ALTER SESSION SET CONTAINER = CDB$ROOT;
