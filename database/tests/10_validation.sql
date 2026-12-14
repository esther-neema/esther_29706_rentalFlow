-- =============================================================================
-- Script      : 10_validation.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Validate the load: row counts (raw, staging, tables), no
--               orphan child rows, all constraints ENABLED and VALIDATED,
--               and test queries with joins, GROUP BY and subqueries.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- 1. Row counts: raw file -> staging -> CAR. Any difference is explained by
--    the cleaning log (step 9 removes exact duplicates).
SELECT (SELECT COUNT(*) FROM ext_car_rental) AS raw_file_rows,
       (SELECT COUNT(*) FROM stg_car_rental) AS staging_rows,
       (SELECT COUNT(*) FROM car)            AS car_rows,
       (SELECT NVL(SUM(rows_changed), 0) FROM cleaning_log WHERE step_no = 9) AS duplicates_removed
FROM dual;

-- Distinct values in staging = rows in each lookup table.
SELECT 'REGION'    AS table_name, (SELECT COUNT(DISTINCT location_state) FROM stg_car_rental) AS in_staging,
       (SELECT COUNT(*) FROM region)    AS in_table FROM dual
UNION ALL
SELECT 'CITY',      (SELECT COUNT(DISTINCT location_city || '|' || location_state) FROM stg_car_rental),
       (SELECT COUNT(*) FROM city)      FROM dual
UNION ALL
SELECT 'CAR_MAKE',  (SELECT COUNT(DISTINCT vehicle_make) FROM stg_car_rental),
       (SELECT COUNT(*) FROM car_make)  FROM dual
UNION ALL
SELECT 'CAR_MODEL', (SELECT COUNT(DISTINCT vehicle_make || '|' || vehicle_model) FROM stg_car_rental),
       (SELECT COUNT(*) FROM car_model) FROM dual
UNION ALL
SELECT 'CAR_OWNER', (SELECT COUNT(DISTINCT owner_id) FROM stg_car_rental),
       (SELECT COUNT(*) FROM car_owner) FROM dual;

-- Rows in every table (main tables should hold 100 to 500+ rows).
SELECT 'REGION' AS table_name, COUNT(*) AS row_count FROM region
UNION ALL SELECT 'CITY',        COUNT(*) FROM city
UNION ALL SELECT 'CAR_MAKE',    COUNT(*) FROM car_make
UNION ALL SELECT 'CAR_MODEL',   COUNT(*) FROM car_model
UNION ALL SELECT 'CAR_OWNER',   COUNT(*) FROM car_owner
UNION ALL SELECT 'CAR',         COUNT(*) FROM car
UNION ALL SELECT 'CUSTOMER',    COUNT(*) FROM customer
UNION ALL SELECT 'BOOKING',     COUNT(*) FROM booking
UNION ALL SELECT 'PAYMENT',     COUNT(*) FROM payment
UNION ALL SELECT 'MAINTENANCE', COUNT(*) FROM maintenance;

-- 2. Orphan check: child rows whose parent is missing (every count must be 0).
SELECT 'city -> region' AS foreign_key, COUNT(*) AS orphans
FROM city c LEFT JOIN region r ON r.region_code = c.region_code WHERE r.region_code IS NULL
UNION ALL
SELECT 'car_model -> car_make', COUNT(*)
FROM car_model m LEFT JOIN car_make k ON k.make_id = m.make_id WHERE k.make_id IS NULL
UNION ALL
SELECT 'car -> car_model', COUNT(*)
FROM car c LEFT JOIN car_model m ON m.model_id = c.model_id WHERE m.model_id IS NULL
UNION ALL
SELECT 'car -> car_owner', COUNT(*)
FROM car c LEFT JOIN car_owner o ON o.owner_id = c.owner_id WHERE c.owner_id IS NOT NULL AND o.owner_id IS NULL
UNION ALL
SELECT 'car -> city', COUNT(*)
FROM car c LEFT JOIN city ci ON ci.city_id = c.city_id WHERE ci.city_id IS NULL
UNION ALL
SELECT 'booking -> customer', COUNT(*)
FROM booking b LEFT JOIN customer cu ON cu.customer_id = b.customer_id WHERE cu.customer_id IS NULL
UNION ALL
SELECT 'booking -> car', COUNT(*)
FROM booking b LEFT JOIN car c ON c.car_id = b.car_id WHERE c.car_id IS NULL
UNION ALL
SELECT 'payment -> booking', COUNT(*)
FROM payment p LEFT JOIN booking b ON b.booking_id = p.booking_id WHERE b.booking_id IS NULL
UNION ALL
SELECT 'maintenance -> car', COUNT(*)
FROM maintenance m LEFT JOIN car c ON c.car_id = m.car_id WHERE c.car_id IS NULL
UNION ALL
SELECT 'maintenance -> booking', COUNT(*)
FROM maintenance m LEFT JOIN booking b ON b.booking_id = m.booking_id
WHERE m.booking_id IS NOT NULL AND b.booking_id IS NULL;

-- 3. All constraints still ENABLED and VALIDATED (one line expected).
SELECT status, validated, COUNT(*) AS constraints
FROM   user_constraints
WHERE  table_name IN ('REGION', 'CITY', 'CAR_MAKE', 'CAR_MODEL', 'CAR_OWNER',
                      'CUSTOMER', 'CAR', 'BOOKING', 'PAYMENT', 'MAINTENANCE')
GROUP  BY status, validated;

-- 4. Spot check: raw record 43 (BMW 7 Series, Atlanta) rebuilt by joins.
COLUMN make_name FORMAT A12
COLUMN model_name FORMAT A12
COLUMN city_name FORMAT A12
SELECT c.car_id, mk.make_name, mo.model_name, mo.vehicle_type, c.model_year,
       ci.city_name, r.region_code, o.owner_code, c.daily_rate
FROM   car c
JOIN   car_model mo ON mo.model_id    = c.model_id
JOIN   car_make  mk ON mk.make_id     = mo.make_id
JOIN   city      ci ON ci.city_id     = c.city_id
JOIN   region    r  ON r.region_code  = ci.region_code
LEFT JOIN car_owner o ON o.owner_id   = c.owner_id
WHERE  c.car_id = 43;

-- 5. GROUP BY: bookings and income per booking status.
SELECT status, COUNT(*) AS bookings, SUM(total_amount + extra_charges) AS amount_rwf
FROM   booking GROUP BY status ORDER BY bookings DESC;

-- 6. Subquery: customers who spent more than the average customer.
SELECT COUNT(*) AS customers_above_average
FROM  (SELECT customer_id, SUM(total_amount) AS spent FROM booking
       WHERE status <> 'CANCELLED' GROUP BY customer_id)
WHERE  spent > (SELECT AVG(SUM(total_amount)) FROM booking
                WHERE status <> 'CANCELLED' GROUP BY customer_id);

-- 7. Business rule check: no car has two bookings at the same time (0 expected).
SELECT COUNT(*) AS overlapping_bookings
FROM   booking a
JOIN   booking b ON b.car_id = a.car_id AND b.booking_id > a.booking_id
WHERE  a.status <> 'CANCELLED' AND b.status <> 'CANCELLED'
AND    a.pickup_datetime < b.due_datetime
AND    b.pickup_datetime < a.due_datetime;
