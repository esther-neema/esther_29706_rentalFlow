-- =============================================================================
-- Script      : 04_views.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Create 4 views: a reporting view (joins), two summary views
--               (GROUP BY) and a protected view (WITH CHECK OPTION). Query each.
-- Run as      : esther_admin, after the data is loaded
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60

-- 1. REPORTING VIEW (6 tables joined): one readable line per booking.
--    WITH READ ONLY: it is for reading reports, so nobody can change data
--    through it by mistake.
CREATE OR REPLACE VIEW vw_booking_details AS
SELECT b.booking_id,
       cu.full_name                    AS customer,
       mk.make_name || ' ' || mo.model_name AS car,
       ci.city_name                    AS city,
       b.rental_unit,
       b.pickup_datetime,
       b.due_datetime,
       b.total_amount,
       b.extra_charges,
       b.status
FROM   booking b
JOIN   customer  cu ON cu.customer_id = b.customer_id
JOIN   car       c  ON c.car_id       = b.car_id
JOIN   car_model mo ON mo.model_id    = c.model_id
JOIN   car_make  mk ON mk.make_id     = mo.make_id
JOIN   city      ci ON ci.city_id     = c.city_id
WITH READ ONLY CONSTRAINT ro_vw_booking_details;

-- 2. SUMMARY VIEW: money received per month (successful payments only).
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT TO_CHAR(p.paid_at, 'YYYY-MM')   AS month,
       COUNT(DISTINCT p.booking_id)    AS bookings_paid,
       COUNT(*)                        AS payments,
       SUM(p.amount)                   AS revenue_rwf
FROM   payment p
WHERE  p.payment_status = 'SUCCESS'
GROUP  BY TO_CHAR(p.paid_at, 'YYYY-MM');

-- 3. SUMMARY VIEW: the most rented car models (for the owner's decisions).
CREATE OR REPLACE VIEW vw_top_models AS
SELECT mk.make_name, mo.model_name, mo.vehicle_type,
       COUNT(b.booking_id)  AS bookings,
       SUM(b.total_amount)  AS booked_amount_rwf
FROM   car_model mo
JOIN   car_make mk ON mk.make_id  = mo.make_id
JOIN   car c       ON c.model_id  = mo.model_id
JOIN   booking b   ON b.car_id    = c.car_id
WHERE  b.status <> 'CANCELLED'
GROUP  BY mk.make_name, mo.model_name, mo.vehicle_type;

-- 4. PROTECTED VIEW: the cars the booking desk may offer today.
--    WITH CHECK OPTION: rows changed through this view must still be
--    AVAILABLE afterwards, so the desk cannot use it to mark a car as
--    rented or in repair (that is done by the booking process).
CREATE OR REPLACE VIEW vw_available_cars AS
SELECT car_id, model_id, city_id, model_year, fuel_type, daily_rate, status
FROM   car
WHERE  status = 'AVAILABLE'
WITH CHECK OPTION CONSTRAINT co_vw_available_cars;

-- ------------------------------------------------------- query each view
COLUMN customer FORMAT A25
COLUMN car FORMAT A25
COLUMN city FORMAT A15
SELECT * FROM vw_booking_details ORDER BY booking_id FETCH FIRST 10 ROWS ONLY;

SELECT * FROM vw_monthly_revenue ORDER BY month;

COLUMN make_name FORMAT A15
COLUMN model_name FORMAT A20
SELECT * FROM vw_top_models ORDER BY bookings DESC FETCH FIRST 10 ROWS ONLY;

SELECT COUNT(*) AS available_cars FROM vw_available_cars;
SELECT * FROM vw_available_cars ORDER BY car_id FETCH FIRST 5 ROWS ONLY;

-- ------------------------------------------- the protections at work
-- READ ONLY: an update through the reporting view is refused (ORA-42399).
UPDATE vw_booking_details SET status = 'CLOSED' WHERE booking_id = 1;

-- CHECK OPTION: changing a car to RENTED through the view is refused
-- (ORA-01402), because the row would leave the view.
UPDATE vw_available_cars SET status = 'RENTED'
WHERE  car_id = (SELECT MIN(car_id) FROM vw_available_cars);

-- CHECK OPTION still allows changes that keep the car available.
UPDATE vw_available_cars SET daily_rate = daily_rate
WHERE  car_id = (SELECT MIN(car_id) FROM vw_available_cars);
ROLLBACK;
