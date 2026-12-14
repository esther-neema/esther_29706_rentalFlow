-- =============================================================================
-- Script      : 05_compound_trigger_booking.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Compound trigger on BOOKING: checks the rule once per statement, counts the rows changed, and logs ONE audit row per statement with the row count (allowed or denied).
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


CREATE OR REPLACE TRIGGER trg_booking_restrict_cmp
FOR INSERT OR UPDATE OR DELETE ON booking
COMPOUND TRIGGER
  v_op     audit_log.operation%TYPE;
  v_rows   PLS_INTEGER := 0;

  BEFORE STATEMENT IS
    v_reason VARCHAR2(150);
  BEGIN
    v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    v_rows := 0;
    v_reason := fn_check_restricted_day;
    IF v_reason IS NOT NULL THEN
      audit_pkg.log_attempt('BOOKING', v_op, 'DENIED', 0, 'Blocked: ' || v_reason);
      RAISE_APPLICATION_ERROR(-20100, v_op || ' on BOOKING is not allowed: ' || v_reason ||
        '. Changes are only allowed on weekends that are not public holidays.');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;               -- count rows without querying BOOKING (no mutating table)
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    audit_pkg.log_attempt('BOOKING', v_op, 'ALLOWED', v_rows,
                          'Change allowed: ' || v_rows || ' row(s)');
  END AFTER STATEMENT;
END trg_booking_restrict_cmp;
/
SHOW ERRORS TRIGGER trg_booking_restrict_cmp
