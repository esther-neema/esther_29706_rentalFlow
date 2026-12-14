-- =============================================================================
-- Script      : 04_archive_log.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Check the archive log mode, and enable ARCHIVELOG mode on my
--               own local installation.
-- Run as      : SYS AS SYSDBA, connected to the container root (CDB$ROOT)
-- =============================================================================
--
-- Why archive logging cannot be enabled for a single PDB:
--   All PDBs in a container share ONE set of redo log files, which belong to
--   the CDB. Archive logging copies those shared redo logs before they are
--   reused, so it is switched on or off for the whole CDB, never for one PDB.
--   Changing it also needs the CDB in MOUNT mode, which closes every PDB.
--
-- WARNING: Part 2 restarts the whole database. Run it ONLY on your own
--          local installation, NEVER on the shared lab server.
-- =============================================================================

SET ECHO ON
SET LINESIZE 200

-- Part 1: check the current archive log mode.
SHOW CON_NAME
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST

-- Part 2: enable ARCHIVELOG mode (local installation only).
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

-- PDBs with a saved state open by themselves. This makes sure ours is open,
-- and does nothing if it is already open (avoids ORA-65019).
BEGIN
  FOR p IN (SELECT name FROM v$pdbs
            WHERE  name = 'MON_29706_ESTHER_RENTALFLOW_DB'
            AND    open_mode = 'MOUNTED') LOOP
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE ' || p.name || ' OPEN';
  END LOOP;
END;
/
SELECT name, open_mode FROM v$pdbs WHERE name = 'MON_29706_ESTHER_RENTALFLOW_DB';

-- Part 3: check again. LOG_MODE should now be ARCHIVELOG.
SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST
