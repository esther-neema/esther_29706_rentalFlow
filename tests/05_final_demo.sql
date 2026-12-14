-- =============================================================================
-- Script      : 05_final_demo.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VII - Final presentation, live demonstration
-- Purpose     : Demo steps 2 to 4 of the defence: show the PDB name, run one
--               function and one procedure and show the result in the tables,
--               then trigger a denied action and show it in the audit log.
--               The demo booking is removed again at the end.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
COLUMN pdb_name FORMAT A32
COLUMN customer FORMAT A22
COLUMN car FORMAT A22
COLUMN message FORMAT A80
COLUMN db_user FORMAT A14

-- Step 2. Connected to my PDB.
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;

-- Step 3a. A function: the price of car 2 for 3 days.
SELECT car_id, daily_rate, fn_calc_rental_price(car_id, 'DAY', 3) AS price_3_days
FROM   car WHERE car_id = 2;

-- Step 3b. A procedure: book car 2 with a deposit. The rule only allows
-- changes on weekends, so this session simulates Saturday 12 Dec 2026.
EXEC audit_pkg.set_test_date(DATE '2026-12-12')
VARIABLE v_booking NUMBER
EXEC rentalflow_pkg.book_with_deposit(1, 2, TRUNC(SYSDATE) + 30 + 9/24, 'DAY', 3, 'MOMO', 'DEMO-REF-0001', :v_booking)
PRINT v_booking
SELECT booking_id, customer, car, rental_unit, total_amount, status
FROM   vw_booking_details WHERE booking_id = :v_booking;
SELECT payment_id, booking_id, amount, payment_type, method, transaction_ref
FROM   payment WHERE transaction_ref = 'DEMO-REF-0001';

-- Step 4. Back to the real date (a weekday): the same kind of change is denied.
EXEC audit_pkg.clear_test_date
UPDATE booking SET extra_charges = 5000 WHERE booking_id = :v_booking;

-- The denied attempt is still in the audit log.
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, result, message
FROM   audit_log ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;

-- Clean up the demo booking (again on the simulated Saturday).
EXEC audit_pkg.set_test_date(DATE '2026-12-12')
DELETE FROM payment WHERE transaction_ref = 'DEMO-REF-0001';
DELETE FROM booking WHERE booking_id = :v_booking;
COMMIT;
EXEC audit_pkg.clear_test_date
SELECT COUNT(*) AS bookings FROM booking;
