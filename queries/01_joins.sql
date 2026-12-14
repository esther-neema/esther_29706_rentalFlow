-- =============================================================================
-- Script      : 01_joins.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Test queries with joins.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Q1. The 10 latest bookings with customer, car and city (5 tables joined).
COLUMN customer FORMAT A22
COLUMN car FORMAT A25
COLUMN city_name FORMAT A15
SELECT b.booking_id, cu.full_name AS customer, mk.make_name || ' ' || mo.model_name AS car,
       ci.city_name, b.rental_unit, b.pickup_datetime, b.total_amount, b.status
FROM   booking b
JOIN   customer  cu ON cu.customer_id = b.customer_id
JOIN   car       c  ON c.car_id       = b.car_id
JOIN   car_model mo ON mo.model_id    = c.model_id
JOIN   car_make  mk ON mk.make_id     = mo.make_id
JOIN   city      ci ON ci.city_id     = c.city_id
ORDER  BY b.pickup_datetime DESC
FETCH FIRST 10 ROWS ONLY;

-- Q2. Payments of one booking with the payment method (2 tables joined).
SELECT b.booking_id, p.payment_type, p.method, p.amount, p.payment_status, p.transaction_ref
FROM   booking b
JOIN   payment p ON p.booking_id = b.booking_id
WHERE  b.booking_id = (SELECT MIN(booking_id) FROM payment WHERE payment_type = 'EXTRA_CHARGE')
ORDER  BY p.paid_at;

-- Q3. LEFT JOIN: cars that were never booked, by body type.
SELECT mo.vehicle_type, COUNT(*) AS never_booked
FROM   car c
JOIN   car_model mo ON mo.model_id = c.model_id
LEFT JOIN booking b ON b.car_id = c.car_id
WHERE  b.booking_id IS NULL
GROUP  BY mo.vehicle_type
ORDER  BY never_booked DESC;
