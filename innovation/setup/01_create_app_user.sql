-- =============================================================================
-- Script      : 01_create_app_user.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VII - Innovation (Streamlit user interface)
-- Purpose     : Create the RF_APP user the Streamlit app connects with. It may
--               only CALL the PL/SQL procedures and READ a few views. It has no
--               INSERT, UPDATE or DELETE on any table, and no right on
--               audit_pkg, so it cannot get around the Phase VI rules.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- Usage       : @innovation/setup/01_create_app_user.sql <app_password>
-- =============================================================================

SET ECHO ON
SET VERIFY OFF
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;

-- Small read-only views made for the app (only the columns it needs).
CREATE OR REPLACE VIEW vw_app_customers AS
SELECT customer_id, full_name FROM customer
WITH READ ONLY CONSTRAINT ro_vw_app_customers;

CREATE OR REPLACE VIEW vw_app_cars AS
SELECT c.car_id, mk.make_name || ' ' || mo.model_name AS car, mo.vehicle_type,
       ci.city_name AS city, c.daily_rate, c.status
FROM   car c
JOIN   car_model mo ON mo.model_id = c.model_id
JOIN   car_make  mk ON mk.make_id  = mo.make_id
JOIN   city      ci ON ci.city_id  = c.city_id
WITH READ ONLY CONSTRAINT ro_vw_app_cars;

CREATE OR REPLACE VIEW vw_app_status_counts AS
SELECT status, COUNT(*) AS bookings, SUM(total_amount + extra_charges) AS amount_rwf
FROM   booking GROUP BY status
WITH READ ONLY CONSTRAINT ro_vw_app_status_counts;

-- The password comes from the command line (&1), never from a file.
CREATE USER rf_app IDENTIFIED BY "&1"
  DEFAULT TABLESPACE rentalflow_data QUOTA 0 ON rentalflow_data;
GRANT CREATE SESSION TO rf_app;

-- Call the business logic (the rules run inside, as the owner).
GRANT EXECUTE ON rentalflow_pkg       TO rf_app;
GRANT EXECUTE ON prc_record_payment   TO rf_app;
GRANT EXECUTE ON prc_hand_over_car    TO rf_app;
GRANT EXECUTE ON prc_return_car       TO rf_app;
GRANT EXECUTE ON prc_cancel_booking   TO rf_app;
GRANT EXECUTE ON fn_calc_rental_price TO rf_app;
GRANT EXECUTE ON fn_is_car_available  TO rf_app;
GRANT EXECUTE ON fn_customer_balance  TO rf_app;

-- Read only.
GRANT SELECT ON vw_app_customers     TO rf_app;
GRANT SELECT ON vw_app_cars          TO rf_app;
GRANT SELECT ON vw_app_status_counts TO rf_app;
GRANT SELECT ON vw_booking_details   TO rf_app;
GRANT SELECT ON vw_monthly_revenue   TO rf_app;
GRANT SELECT ON vw_top_models        TO rf_app;
GRANT SELECT ON audit_log            TO rf_app;

-- Proof: the app user has no table write rights and no right on audit_pkg.
COLUMN privilege FORMAT A10
COLUMN table_name FORMAT A22
SELECT table_name, privilege FROM user_tab_privs
WHERE  grantee = 'RF_APP' ORDER BY privilege, table_name;
