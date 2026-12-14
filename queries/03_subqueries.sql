-- =============================================================================
-- Script      : 03_subqueries.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Test queries with subqueries.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

-- Q7. Cars more expensive than the average car of the same body type
--     (correlated subquery). Shows the count per type.
SELECT mo.vehicle_type, COUNT(*) AS above_type_average
FROM   car c JOIN car_model mo ON mo.model_id = c.model_id
WHERE  c.daily_rate > (SELECT AVG(c2.daily_rate) FROM car c2
                       JOIN car_model m2 ON m2.model_id = c2.model_id
                       WHERE m2.vehicle_type = mo.vehicle_type)
GROUP  BY mo.vehicle_type;

-- Q8. Customers with at least one late return (IN subquery).
COLUMN full_name FORMAT A25
SELECT customer_id, full_name
FROM   customer
WHERE  customer_id IN (SELECT customer_id FROM booking
                       WHERE actual_return_datetime > due_datetime)
ORDER  BY customer_id
FETCH FIRST 10 ROWS ONLY;

-- Q9. Bookings with no successful payment yet (NOT EXISTS).
SELECT b.status, COUNT(*) AS bookings_without_success_payment
FROM   booking b
WHERE  NOT EXISTS (SELECT 1 FROM payment p
                   WHERE p.booking_id = b.booking_id AND p.payment_status = 'SUCCESS')
GROUP  BY b.status;

-- Q10. Rank the top 5 most booked cars (analytic function in a subquery).
SELECT * FROM (
  SELECT c.car_id, mk.make_name || ' ' || mo.model_name AS car, COUNT(*) AS bookings,
         RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk
  FROM   booking b JOIN car c ON c.car_id = b.car_id
  JOIN   car_model mo ON mo.model_id = c.model_id
  JOIN   car_make mk ON mk.make_id = mo.make_id
  GROUP  BY c.car_id, mk.make_name, mo.model_name)
WHERE rnk <= 5;
