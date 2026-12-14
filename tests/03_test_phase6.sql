-- =============================================================================
-- Script      : 03_test_phase6.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Tests of the weekday/holiday rule, the audit log, clear messages, SQL injection and privileges. A test date (audit_pkg.set_test_date) simulates weekends and holidays on a weekday.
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


-- ------------------------------------------------ 1. the check function
SELECT fn_check_restricted_day(DATE '2026-12-10') AS thursday,
       fn_check_restricted_day(DATE '2026-12-12') AS saturday,
       fn_check_restricted_day(DATE '2027-07-04') AS sunday_holiday,
       fn_check_restricted_day(DATE '2026-12-25') AS friday_holiday
FROM dual;

-- ------------------------------------------------ 2. weekday: all DENIED
EXEC audit_pkg.set_test_date(DATE '2026-12-10')
-- Expected: ORA-20100 ... INSERT on CUSTOMER is not allowed: it is a weekday (Thursday 10 Dec 2026) ...
INSERT INTO customer (full_name, id_number, phone, licence_no)
VALUES ('Weekday Test', '1200080000777001', '+250780777001', 'RW-DL-W00001');
-- Expected: ORA-20100 ... UPDATE on BOOKING is not allowed ...
UPDATE booking SET extra_charges = extra_charges WHERE booking_id = 1;
-- Expected: ORA-20100 ... DELETE on PAYMENT is not allowed ...
DELETE FROM payment WHERE payment_id = -1;

-- ------------------------------------------------ 3. weekend: ALLOWED
EXEC audit_pkg.set_test_date(DATE '2026-12-12')
INSERT INTO customer (full_name, id_number, phone, licence_no)
VALUES ('Weekend Test', '1200080000777002', '+250780777002', 'RW-DL-W00002');
UPDATE booking SET extra_charges = extra_charges WHERE booking_id IN (1, 2, 3);
ROLLBACK;

-- ------------------------------------------------ 4. holiday on a weekend: DENIED
EXEC audit_pkg.set_test_date(DATE '2027-07-04')
-- Expected: ORA-20100 ... it is a public holiday (Liberation Day, 04 Jul 2027) ...
INSERT INTO customer (full_name, id_number, phone, licence_no)
VALUES ('Holiday Test', '1200080000777003', '+250780777003', 'RW-DL-W00003');

EXEC audit_pkg.clear_test_date

-- ------------------------------------------------ 5. SQL injection attempts
-- Normal search, then an injection string: it is treated as text, so it
-- finds 0 customers instead of all 300.
SELECT fn_count_customers_by_name('Uwase') AS normal_search,
       fn_count_customers_by_name('x'' OR ''1''=''1') AS injection_search,
       (SELECT COUNT(*) FROM customer) AS all_customers
FROM dual;
-- Expected: ORA-20101 Not a valid table name (DBMS_ASSERT stops the extra SQL).
SELECT fn_count_rows('customer') AS normal_count FROM dual;
SELECT fn_count_rows('customer; DROP TABLE payment') FROM dual;
SELECT fn_count_rows('customer WHERE 1=1 UNION SELECT 1 FROM dual') FROM dual;

-- ------------------------------------------------ 6. privileges
-- rf_viewer may only read the report views: changing data is refused.
CONNECT rf_viewer/viewer@//localhost:1521/mon_29706_esther_rentalflow_db
SHOW USER
SELECT COUNT(*) AS bookings_visible FROM esther_admin.vw_booking_details;
-- Expected: ORA-00942 table or view does not exist (no privilege on the table)
INSERT INTO esther_admin.customer (full_name, id_number, phone, licence_no)
VALUES ('Viewer Test', '1200080000777004', '+250780777004', 'RW-DL-W00004');
-- Expected: ORA-01031 insufficient privileges (a read-only view grant)
DELETE FROM esther_admin.vw_booking_details WHERE booking_id = 1;

-- rf_employee has the privilege, but the weekday rule still blocks it.
CONNECT rf_employee/employee@//localhost:1521/mon_29706_esther_rentalflow_db
SHOW USER
-- Expected on a weekday: ORA-20100 ... not allowed: it is a weekday ...
INSERT INTO esther_admin.customer (full_name, id_number, phone, licence_no)
VALUES ('Employee Test', '1200080000777005', '+250780777005', 'RW-DL-W00005');
-- Expected: ORA-01031 (staff may not delete bookings)
DELETE FROM esther_admin.booking WHERE booking_id = 1;

-- ------------------------------------------------ 7. audit log: every attempt
CONNECT esther_admin/esther@//localhost:1521/mon_29706_esther_rentalflow_db
@queries/05_audit_log.sql
