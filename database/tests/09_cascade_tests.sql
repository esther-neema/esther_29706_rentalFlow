-- =============================================================================
-- Script      : 09_cascade_tests.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Show the 3 delete rules at work: ON DELETE CASCADE,
--               ON DELETE SET NULL and NO ACTION. Test rows are used and
--               everything is rolled back at the end, so real data is kept.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================
-- How key updates are handled (Oracle has no ON UPDATE CASCADE):
--   Our primary keys are surrogate numbers from sequences (or the raw record
--   number for CAR). They have no business meaning, so they never need to
--   change. If a key ever had to change, we would do it in one transaction:
--   insert the parent with the new key, update the child rows to point to it,
--   then delete the old parent (or use DEFERRABLE constraints for the swap).
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
WHENEVER SQLERROR CONTINUE

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Test rows: one owner, one car with that owner, and 2 repairs on the car.
INSERT INTO car_owner (owner_id, owner_code) VALUES (99999, 'OWNER_9999');
INSERT INTO car (car_id, model_id, owner_id, city_id, model_year, daily_rate, latitude, longitude)
VALUES (99999, 1, 99999, 1, 2024, 50000, -1.95, 30.06);
INSERT INTO maintenance (car_id, start_date, end_date, description, cost)
VALUES (99999, DATE '2026-11-01', DATE '2026-11-02', 'Test repair 1', 60000);
INSERT INTO maintenance (car_id, start_date, end_date, description, cost)
VALUES (99999, DATE '2026-11-20', DATE '2026-11-21', 'Test repair 2', 80000);

-- ============================================== 1. ON DELETE SET NULL
-- fk_car_car_owner: when an owner is deleted, the car stays, without owner.
-- (A comment after ";" on the same line stops SQL*Plus from ending the
--  statement, so each expected result is written on the line above.)
-- Before: owner 99999
SELECT car_id, owner_id FROM car WHERE car_id = 99999;
DELETE FROM car_owner WHERE owner_id = 99999;
-- After: owner is now NULL
SELECT car_id, owner_id FROM car WHERE car_id = 99999;

-- ============================================== 2. ON DELETE CASCADE
-- fk_maintenance_car: when a car is deleted, its repair records go with it.
-- Before: 2 repairs
SELECT COUNT(*) AS repairs_before FROM maintenance WHERE car_id = 99999;
DELETE FROM car WHERE car_id = 99999;
-- After: 0 repairs
SELECT COUNT(*) AS repairs_after  FROM maintenance WHERE car_id = 99999;

-- ============================================== 3. NO ACTION
-- fk_booking_customer: a customer who has bookings cannot be deleted.
-- Expected: ORA-02292 integrity constraint (ESTHER_ADMIN.FK_BOOKING_CUSTOMER)
--           violated - child record found
SELECT COUNT(*) AS bookings_of_customer_1 FROM booking WHERE customer_id = 1;
DELETE FROM customer WHERE customer_id = 1;
SELECT COUNT(*) AS customer_1_still_there FROM customer WHERE customer_id = 1;

-- fk_payment_booking: a booking that has payments cannot be deleted either.
DELETE FROM booking WHERE booking_id = (SELECT MIN(booking_id) FROM payment);

-- Undo every test change.
ROLLBACK;
-- Expected: 0
SELECT COUNT(*) AS test_rows_left FROM car WHERE car_id = 99999;
