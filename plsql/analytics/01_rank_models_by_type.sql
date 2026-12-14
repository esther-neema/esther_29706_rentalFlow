-- =============================================================================
-- Script      : 01_rank_models_by_type.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (window functions)
-- Question    : Which 3 models are rented most in each body type?
-- Decision    : Buy more of the top models of each type; stop buying models that never rank.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

COLUMN make_name FORMAT A15
COLUMN model_name FORMAT A20
SELECT * FROM (
  SELECT mo.vehicle_type, mk.make_name, mo.model_name,
         COUNT(*) AS bookings,
         RANK() OVER (PARTITION BY mo.vehicle_type ORDER BY COUNT(*) DESC) AS rank_in_type
  FROM   booking b
  JOIN   car c        ON c.car_id    = b.car_id
  JOIN   car_model mo ON mo.model_id = c.model_id
  JOIN   car_make mk  ON mk.make_id  = mo.make_id
  WHERE  b.status <> 'CANCELLED'
  GROUP  BY mo.vehicle_type, mk.make_name, mo.model_name)
WHERE rank_in_type <= 3
ORDER BY vehicle_type, rank_in_type;
