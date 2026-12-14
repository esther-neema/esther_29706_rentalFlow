-- =============================================================================
-- Script      : 03_idle_days_between_bookings.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (window functions)
-- Question    : How many days does each car wait between two rentals (LEAD)?
-- Decision    : Cars that wait longest can get a lower price or move to a busier city.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

COLUMN car FORMAT A25
SELECT * FROM (
  SELECT car_id, car, COUNT(*) AS gaps,
         ROUND(AVG(idle_days), 1) AS avg_idle_days,
         DENSE_RANK() OVER (ORDER BY AVG(idle_days) DESC) AS idle_rank
  FROM (
    SELECT b.car_id, mk.make_name || ' ' || mo.model_name AS car,
           LEAD(b.pickup_datetime) OVER (PARTITION BY b.car_id ORDER BY b.pickup_datetime)
             - b.due_datetime AS idle_days
    FROM   booking b
    JOIN   car c        ON c.car_id    = b.car_id
    JOIN   car_model mo ON mo.model_id = c.model_id
    JOIN   car_make mk  ON mk.make_id  = mo.make_id
    WHERE  b.status <> 'CANCELLED')
  WHERE idle_days IS NOT NULL
  GROUP BY car_id, car)
WHERE idle_rank <= 10
ORDER BY idle_rank;
