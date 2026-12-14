-- =============================================================================
-- Script      : 05_audit_log.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Audit log queries: every attempt with user and result, denied attempts per user per day, and totals.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 100
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


COLUMN db_user FORMAT A14
COLUMN os_user FORMAT A16
COLUMN table_name FORMAT A10
COLUMN message FORMAT A90
-- 1. Every attempt, newest first.
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       TO_CHAR(rule_date, 'YYYY-MM-DD Dy') AS rule_date, table_name, operation, result,
       rows_changed, message
FROM   audit_log ORDER BY audit_id DESC FETCH FIRST 30 ROWS ONLY;

-- 2. Denied attempts per user per day.
SELECT db_user, TRUNC(action_time) AS day, COUNT(*) AS denied
FROM   audit_log WHERE result = 'DENIED'
GROUP  BY db_user, TRUNC(action_time) ORDER BY day, db_user;

-- 3. Totals by table, operation and result.
SELECT table_name, operation, result, COUNT(*) AS attempts
FROM   audit_log GROUP BY table_name, operation, result ORDER BY 1, 2, 3;
