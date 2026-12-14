-- =============================================================================
-- Script      : 04_views.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Test queries on the views.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Q11. Reporting view: active rentals right now.
COLUMN customer FORMAT A22
COLUMN car FORMAT A25
SELECT booking_id, customer, car, city, due_datetime
FROM   vw_booking_details WHERE status = 'ACTIVE' ORDER BY due_datetime;

-- Q12. Summary view: revenue per month.
SELECT * FROM vw_monthly_revenue ORDER BY month;

-- Q13. Summary view: top 5 models.
SELECT * FROM vw_top_models ORDER BY bookings DESC FETCH FIRST 5 ROWS ONLY;

-- Q14. Protected view: available SUVs under 100,000 RWF per day.
SELECT v.car_id, v.model_year, v.daily_rate
FROM   vw_available_cars v JOIN car_model mo ON mo.model_id = v.model_id
WHERE  mo.vehicle_type = 'SUV' AND v.daily_rate < 100000
ORDER  BY v.daily_rate FETCH FIRST 10 ROWS ONLY;
