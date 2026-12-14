-- =============================================================================
-- Script      : 01_check_compile.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (tests)
-- Purpose     : Prove every Phase V object compiled: all VALID and no rows in USER_ERRORS.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 100
SET SERVEROUTPUT ON
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

COLUMN object_name FORMAT A25
SELECT object_name, object_type, status, TO_CHAR(last_ddl_time, 'YYYY-MM-DD HH24:MI') AS compiled_at
FROM   user_objects
WHERE  object_name IN ('RF_CONSTANTS', 'FN_CALC_RENTAL_PRICE', 'FN_IS_CAR_AVAILABLE',
                       'FN_CUSTOMER_BALANCE', 'PRC_MAKE_BOOKING', 'PRC_RECORD_PAYMENT',
                       'PRC_HAND_OVER_CAR', 'PRC_RETURN_CAR', 'PRC_CANCEL_BOOKING', 'RENTALFLOW_PKG')
ORDER  BY object_type, object_name;

-- Expected: no rows (no compile errors).
SELECT name, type, line, position, text FROM user_errors ORDER BY name, sequence;
