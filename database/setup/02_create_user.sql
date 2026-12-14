-- =============================================================================
-- Script      : 02_create_user.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : III - Database (PDB) Creation
-- Purpose     : Create the PDB admin user, grant it the DBA role,
--               and test the connection.
-- Run as      : SYS AS SYSDBA (the script switches into the PDB)
-- =============================================================================

SET ECHO ON
SET LINESIZE 200

-- Work inside our PDB, not in the root container.
ALTER SESSION SET CONTAINER = mon_29706_esther_rentalflow_db;
SHOW CON_NAME

-- Task 2: the admin user.
-- Username firstname_admin, password = first name.
-- Lab-only convention: never use a weak password on a real system.
CREATE USER esther_admin IDENTIFIED BY esther;

-- DBA role inside this PDB only (a local user cannot see other PDBs).
GRANT DBA TO esther_admin;

-- Check the user exists in this PDB.
COLUMN username FORMAT A20
COLUMN account_status FORMAT A15
SELECT username, account_status, created
FROM   dba_users
WHERE  username = 'ESTHER_ADMIN';

-- Connect as the new user to the PDB and show who and where we are.
-- (Take a screenshot of this output.)
CONNECT esther_admin/esther@//localhost:1521/mon_29706_esther_rentalflow_db

SHOW USER
SHOW CON_NAME
SELECT SYS_CONTEXT('USERENV', 'CON_NAME')    AS pdb_name,
       USER                                  AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS date_time
FROM   dual;
