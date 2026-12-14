-- =============================================================================
-- Script      : 04_trace_transactions.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Trace two different transactions with SQL Trace. Transaction 1: a booking with deposit (few rows, several small statements). Transaction 2: the monthly report and bulk archive (many rows). The trace files are then formatted with TKPROF into trace/.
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


-- Both run on a simulated Saturday so the weekday rule allows the changes.
EXEC audit_pkg.set_test_date(DATE '2026-12-12')

-- Show where the trace files are written.
COLUMN value FORMAT A100
SELECT value FROM v$diag_info WHERE name = 'Diag Trace';

-- ---------------------------------------- Transaction 1: book with deposit
ALTER SESSION SET tracefile_identifier = 'rf_tx1_booking';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;
DECLARE
  v_booking booking.booking_id%TYPE;
BEGIN
  rentalflow_pkg.book_with_deposit(1, 2, SYSDATE + 500, 'DAY', 2, 'MOMO', 'TRACE-REF-0001', v_booking);
  DBMS_OUTPUT.PUT_LINE('Traced booking ' || v_booking);
END;
/
ALTER SESSION SET sql_trace = FALSE;
SELECT value AS tx1_trace_file FROM v$diag_info WHERE name = 'Default Trace File';

-- ---------------------------------------- Transaction 2: report + bulk archive
ALTER SESSION SET tracefile_identifier = 'rf_tx2_report';
ALTER SESSION SET sql_trace = TRUE;
SELECT month, revenue_rwf FROM vw_monthly_revenue ORDER BY month;
DECLARE
  v_count PLS_INTEGER;
BEGIN
  rentalflow_pkg.archive_old_bookings(DATE '2026-03-01', v_count);
  DBMS_OUTPUT.PUT_LINE('Archived ' || v_count);
END;
/
UPDATE booking SET status = 'CLOSED' WHERE status = 'ARCHIVED';
COMMIT;
ALTER SESSION SET sql_trace = FALSE;
SELECT value AS tx2_trace_file FROM v$diag_info WHERE name = 'Default Trace File';

-- Remove the traced test booking again.
DELETE FROM payment WHERE transaction_ref = 'TRACE-REF-0001';
DELETE FROM booking WHERE booking_id = (SELECT MAX(booking_id) FROM booking WHERE customer_id = 1 AND pickup_datetime > SYSDATE + 400);
COMMIT;
EXEC audit_pkg.clear_test_date

-- Then, in a command prompt (not SQL*Plus), format both files:
--   tkprof <tx1 trace file> trace\tx1_booking_tkprof.txt sys=no sort=exeela,fchela
--   tkprof <tx2 trace file> trace\tx2_report_tkprof.txt  sys=no sort=exeela,fchela
