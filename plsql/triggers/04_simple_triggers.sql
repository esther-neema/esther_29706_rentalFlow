-- =============================================================================
-- Script      : 04_simple_triggers.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Simple statement-level triggers on CUSTOMER and PAYMENT: block forbidden changes with a clear message and log every attempt.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


-- CUSTOMER: one BEFORE statement trigger blocks, one AFTER statement trigger logs success.
CREATE OR REPLACE TRIGGER trg_customer_restrict_bs
BEFORE INSERT OR UPDATE OR DELETE ON customer
DECLARE
  v_op     audit_log.operation%TYPE := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  v_reason VARCHAR2(150) := fn_check_restricted_day;
BEGIN
  IF v_reason IS NOT NULL THEN
    audit_pkg.log_attempt('CUSTOMER', v_op, 'DENIED', 0, 'Blocked: ' || v_reason);
    RAISE_APPLICATION_ERROR(-20100, v_op || ' on CUSTOMER is not allowed: ' || v_reason ||
      '. Changes are only allowed on weekends that are not public holidays.');
  END IF;
END;
/
SHOW ERRORS TRIGGER trg_customer_restrict_bs

CREATE OR REPLACE TRIGGER trg_customer_audit_as
AFTER INSERT OR UPDATE OR DELETE ON customer
BEGIN
  audit_pkg.log_attempt('CUSTOMER', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                        'ALLOWED', NULL, 'Change allowed');
END;
/
SHOW ERRORS TRIGGER trg_customer_audit_as

-- PAYMENT: one BEFORE statement trigger blocks, one AFTER statement trigger logs success.
CREATE OR REPLACE TRIGGER trg_payment_restrict_bs
BEFORE INSERT OR UPDATE OR DELETE ON payment
DECLARE
  v_op     audit_log.operation%TYPE := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  v_reason VARCHAR2(150) := fn_check_restricted_day;
BEGIN
  IF v_reason IS NOT NULL THEN
    audit_pkg.log_attempt('PAYMENT', v_op, 'DENIED', 0, 'Blocked: ' || v_reason);
    RAISE_APPLICATION_ERROR(-20100, v_op || ' on PAYMENT is not allowed: ' || v_reason ||
      '. Changes are only allowed on weekends that are not public holidays.');
  END IF;
END;
/
SHOW ERRORS TRIGGER trg_payment_restrict_bs

CREATE OR REPLACE TRIGGER trg_payment_audit_as
AFTER INSERT OR UPDATE OR DELETE ON payment
BEGIN
  audit_pkg.log_attempt('PAYMENT', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                        'ALLOWED', NULL, 'Change allowed');
END;
/
SHOW ERRORS TRIGGER trg_payment_audit_as
