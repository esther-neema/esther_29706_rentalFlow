-- =============================================================================
-- Script      : 03_indexes.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Index every foreign key and the columns used most in WHERE,
--               JOIN and ORDER BY. All indexes go to the index tablespace.
--               Shows one execution plan before and after an index.
-- Run as      : esther_admin, AFTER the data is loaded (07_load_tables.sql),
--               so that the execution plans use real numbers of rows.
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

-- Fresh statistics, so the optimizer knows how many rows each table has.
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- ------------------------------------------- execution plan BEFORE the index
-- Query: the open bookings that start in a date range (used by the booking
-- desk every day). Without an index Oracle must read the whole BOOKING table.
EXPLAIN PLAN SET STATEMENT_ID = 'before' FOR
SELECT booking_id, car_id, pickup_datetime
FROM   booking
WHERE  status = 'RESERVED'
AND    pickup_datetime BETWEEN DATE '2026-12-10' AND DATE '2026-12-20';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before', 'BASIC ROWS COST'));

-- --------------------------------------------------- foreign key indexes
-- (one per foreign key: faster joins, and no full-table lock on the child
--  when a parent row is deleted)
CREATE INDEX idx_city_region_code       ON city (region_code)        TABLESPACE rentalflow_idx;
CREATE INDEX idx_car_model_make_id      ON car_model (make_id)       TABLESPACE rentalflow_idx;
CREATE INDEX idx_car_model_id           ON car (model_id)            TABLESPACE rentalflow_idx;
CREATE INDEX idx_car_owner_id           ON car (owner_id)            TABLESPACE rentalflow_idx;
CREATE INDEX idx_car_city_id            ON car (city_id)             TABLESPACE rentalflow_idx;
CREATE INDEX idx_booking_customer_id    ON booking (customer_id)     TABLESPACE rentalflow_idx;
CREATE INDEX idx_booking_car_id         ON booking (car_id)          TABLESPACE rentalflow_idx;
CREATE INDEX idx_payment_booking_id     ON payment (booking_id)      TABLESPACE rentalflow_idx;
CREATE INDEX idx_maintenance_car_id     ON maintenance (car_id)      TABLESPACE rentalflow_idx;
CREATE INDEX idx_maintenance_booking_id ON maintenance (booking_id)  TABLESPACE rentalflow_idx;

-- ---------------------------------------------------- other useful indexes
-- Composite: booking desk searches by status and pickup date together.
CREATE INDEX idx_booking_status_pickup  ON booking (status, pickup_datetime) TABLESPACE rentalflow_idx;
-- Composite: the double-booking check looks up a car's bookings by date.
CREATE INDEX idx_booking_car_dates      ON booking (car_id, pickup_datetime, due_datetime) TABLESPACE rentalflow_idx;
-- Function-based: staff search customers by name in any letter case.
CREATE INDEX idx_customer_upper_name    ON customer (UPPER(full_name)) TABLESPACE rentalflow_idx;
-- Car status is used in every "which cars are free" search.
CREATE INDEX idx_car_status             ON car (status)              TABLESPACE rentalflow_idx;
-- Payment reports filter by date.
CREATE INDEX idx_payment_paid_at        ON payment (paid_at)         TABLESPACE rentalflow_idx;

EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- -------------------------------------------- execution plan AFTER the index
EXPLAIN PLAN SET STATEMENT_ID = 'after' FOR
SELECT booking_id, car_id, pickup_datetime
FROM   booking
WHERE  status = 'RESERVED'
AND    pickup_datetime BETWEEN DATE '2026-12-10' AND DATE '2026-12-20';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after', 'BASIC ROWS COST'));

-- Check: every index, its table and tablespace.
COLUMN index_name FORMAT A30
COLUMN table_name FORMAT A12
COLUMN tablespace_name FORMAT A16
SELECT index_name, table_name, index_type, uniqueness, tablespace_name
FROM   user_indexes
WHERE  table_name IN ('REGION', 'CITY', 'CAR_MAKE', 'CAR_MODEL', 'CAR_OWNER',
                      'CUSTOMER', 'CAR', 'BOOKING', 'PAYMENT', 'MAINTENANCE')
ORDER  BY table_name, index_name;
