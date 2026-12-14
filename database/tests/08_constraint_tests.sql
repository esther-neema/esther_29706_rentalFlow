-- =============================================================================
-- Script      : 08_constraint_tests.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Prove every constraint type works: each statement below is
--               meant to FAIL with the Oracle error shown in its comment.
--               Then show the status of all constraints.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR CONTINUE

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- 1. PRIMARY KEY (pk_region): region GA already exists.
--    Expected: ORA-00001 unique constraint (ESTHER_ADMIN.PK_REGION) violated
INSERT INTO region (region_code, country_code) VALUES ('GA', 'US');

-- 2. FOREIGN KEY (fk_booking_customer): customer 999999 does not exist.
--    Expected: ORA-02291 integrity constraint (ESTHER_ADMIN.FK_BOOKING_CUSTOMER) violated - parent key not found
INSERT INTO booking (customer_id, car_id, pickup_datetime, due_datetime, rental_unit, total_amount)
VALUES (999999, 43, DATE '2027-01-10', DATE '2027-01-11', 'DAY', 295600);

-- 3. NOT NULL (nn_customer_full_name): a customer must have a name.
--    Expected: ORA-01400 cannot insert NULL into ("ESTHER_ADMIN"."CUSTOMER"."FULL_NAME")
INSERT INTO customer (full_name, id_number, phone, licence_no)
VALUES (NULL, '1199980000999001', '+250780000999', 'RW-DL-999999');

-- 4. UNIQUE (uq_customer_phone): the phone of customer 1 is used again.
--    Expected: ORA-00001 unique constraint (ESTHER_ADMIN.UQ_CUSTOMER_PHONE) violated
INSERT INTO customer (full_name, id_number, phone, licence_no)
SELECT 'Test Person', '1199980000999002', phone, 'RW-DL-999998'
FROM   customer WHERE customer_id = 1;

-- 5. CHECK (ck_car_daily_rate): a price must be more than zero.
--    Expected: ORA-02290 check constraint (ESTHER_ADMIN.CK_CAR_DAILY_RATE) violated
UPDATE car SET daily_rate = 0 WHERE car_id = 43;

-- 6. CHECK on dates (ck_booking_due_datetime): return before pickup.
--    Expected: ORA-02290 check constraint (ESTHER_ADMIN.CK_BOOKING_DUE_DATETIME) violated
INSERT INTO booking (customer_id, car_id, pickup_datetime, due_datetime, rental_unit, total_amount)
VALUES (1, 43, DATE '2027-01-10', DATE '2027-01-09', 'DAY', 295600);

-- 7. CHECK on a status list (ck_booking_status): "LOST" is not allowed.
--    Expected: ORA-02290 check constraint (ESTHER_ADMIN.CK_BOOKING_STATUS) violated
UPDATE booking SET status = 'LOST' WHERE booking_id = 1;

-- 8. CHECK with a pattern (ck_customer_phone): not a Rwandan mobile number.
--    Expected: ORA-02290 check constraint (ESTHER_ADMIN.CK_CUSTOMER_PHONE) violated
UPDATE customer SET phone = '0788123456' WHERE customer_id = 1;

-- 9. DEFAULT: a car inserted without a status gets 'AVAILABLE', and without
--    review_count and trips_taken gets 0. (This insert SUCCEEDS.)
INSERT INTO car (car_id, model_id, owner_id, city_id, model_year, daily_rate, latitude, longitude)
VALUES (99999, 1, 1, 1, 2024, 50000, -1.95, 30.06);
SELECT car_id, status, review_count, trips_taken FROM car WHERE car_id = 99999;
ROLLBACK;

-- ---------------------------------------------- status of all constraints
COLUMN constraint_name FORMAT A32
COLUMN table_name FORMAT A12
COLUMN type FORMAT A11
SELECT constraint_name,
       DECODE(constraint_type, 'P', 'PRIMARY KEY', 'R', 'FOREIGN KEY', 'U', 'UNIQUE',
              'C', CASE WHEN constraint_name LIKE 'NN\_%' ESCAPE '\' THEN 'NOT NULL' ELSE 'CHECK' END) AS type,
       table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('REGION', 'CITY', 'CAR_MAKE', 'CAR_MODEL', 'CAR_OWNER',
                      'CUSTOMER', 'CAR', 'BOOKING', 'PAYMENT', 'MAINTENANCE')
ORDER  BY table_name, type, constraint_name;

-- Summary: every constraint must be ENABLED and VALIDATED (one line expected).
SELECT status, validated, COUNT(*) AS constraints
FROM   user_constraints
WHERE  table_name IN ('REGION', 'CITY', 'CAR_MAKE', 'CAR_MODEL', 'CAR_OWNER',
                      'CUSTOMER', 'CAR', 'BOOKING', 'PAYMENT', 'MAINTENANCE')
GROUP  BY status, validated;
