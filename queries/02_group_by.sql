-- =============================================================================
-- Script      : 02_group_by.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Test queries with GROUP BY.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Q4. Bookings and booked amount per rental unit (hour, day, week).
SELECT rental_unit, COUNT(*) AS bookings, ROUND(AVG(total_amount)) AS avg_amount_rwf,
       SUM(total_amount) AS total_rwf
FROM   booking WHERE status <> 'CANCELLED'
GROUP  BY rental_unit ORDER BY bookings DESC;

-- Q5. Money received per payment method (successful payments only).
SELECT method, COUNT(*) AS payments, SUM(amount) AS received_rwf
FROM   payment WHERE payment_status = 'SUCCESS'
GROUP  BY method ORDER BY received_rwf DESC;

-- Q6. The 10 regions with the most cars (HAVING keeps regions with 50+ cars).
SELECT ci.region_code, COUNT(*) AS cars, ROUND(AVG(c.daily_rate)) AS avg_daily_rate_rwf
FROM   car c JOIN city ci ON ci.city_id = c.city_id
GROUP  BY ci.region_code
HAVING COUNT(*) >= 50
ORDER  BY cars DESC
FETCH FIRST 10 ROWS ONLY;
