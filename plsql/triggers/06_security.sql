-- =============================================================================
-- Script      : 06_security.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Access control (roles and least privilege) and SQL injection protection (bind variables and DBMS_ASSERT).
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


-- Roles: staff may read and change the business tables only through the
-- normal tables (still blocked by the triggers); report users may only read.
CREATE ROLE rentalflow_staff;
CREATE ROLE rentalflow_report;

GRANT SELECT ON car TO rentalflow_staff;
GRANT SELECT ON car_model TO rentalflow_staff;
GRANT SELECT ON car_make TO rentalflow_staff;
GRANT SELECT ON city TO rentalflow_staff;
GRANT SELECT, INSERT, UPDATE ON customer TO rentalflow_staff;
GRANT SELECT, INSERT, UPDATE ON booking  TO rentalflow_staff;
GRANT SELECT, INSERT ON payment TO rentalflow_staff;
-- The keys of these tables come from a sequence DEFAULT, so an INSERT by
-- another user also needs SELECT on the sequence (otherwise ORA-00942).
GRANT SELECT ON seq_customer TO rentalflow_staff;
GRANT SELECT ON seq_booking  TO rentalflow_staff;
GRANT SELECT ON seq_payment  TO rentalflow_staff;
GRANT EXECUTE ON fn_calc_rental_price TO rentalflow_staff;
GRANT EXECUTE ON fn_is_car_available TO rentalflow_staff;

GRANT SELECT ON vw_booking_details TO rentalflow_report;
GRANT SELECT ON vw_monthly_revenue TO rentalflow_report;
GRANT SELECT ON vw_top_models TO rentalflow_report;

-- Lab users (lab-only passwords).
CREATE USER rf_employee IDENTIFIED BY employee DEFAULT TABLESPACE rentalflow_data QUOTA 0 ON rentalflow_data;
CREATE USER rf_viewer   IDENTIFIED BY viewer   DEFAULT TABLESPACE rentalflow_data QUOTA 0 ON rentalflow_data;
GRANT CREATE SESSION TO rf_employee, rf_viewer;
GRANT rentalflow_staff  TO rf_employee;
GRANT rentalflow_report TO rf_viewer;

-- SQL injection protection.
-- 1. Customer search: the name is passed as a BIND VARIABLE, so a value such as
--    "x' OR '1'='1" is only text to compare, never SQL to run.
CREATE OR REPLACE FUNCTION fn_count_customers_by_name (
  p_name IN customer.full_name%TYPE
) RETURN PLS_INTEGER
IS
  v_count PLS_INTEGER;
BEGIN
  EXECUTE IMMEDIATE
    'SELECT COUNT(*) FROM customer WHERE UPPER(full_name) LIKE UPPER(:name)'
    INTO v_count USING '%' || p_name || '%';
  RETURN v_count;
END fn_count_customers_by_name;
/
SHOW ERRORS FUNCTION fn_count_customers_by_name

-- 2. Row count of a table chosen at run time: a table name cannot be a bind
--    variable, so DBMS_ASSERT checks it is one simple existing name first.
CREATE OR REPLACE FUNCTION fn_count_rows (
  p_table IN VARCHAR2
) RETURN PLS_INTEGER
IS
  v_count PLS_INTEGER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || DBMS_ASSERT.SQL_OBJECT_NAME(DBMS_ASSERT.SIMPLE_SQL_NAME(p_table))
    INTO v_count;
  RETURN v_count;
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20101, 'Not a valid table name: ' || SUBSTR(p_table, 1, 40));
END fn_count_rows;
/
SHOW ERRORS FUNCTION fn_count_rows

GRANT EXECUTE ON fn_count_customers_by_name TO rentalflow_staff;
