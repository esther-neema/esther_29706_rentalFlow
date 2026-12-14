-- =============================================================================
-- Script      : 01_rf_constants.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : All values that may change later, in one place (no hard-coded values).
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE rf_constants AS
  -- Price rules
  c_hour_divisor        CONSTANT NUMBER := 8;     -- 1 hour = daily rate / 8
  c_week_paid_days      CONSTANT NUMBER := 6;     -- 1 week = 6 paid days
  c_round_to            CONSTANT NUMBER := -2;    -- prices rounded to 100 RWF
  c_deposit_share       CONSTANT NUMBER := 0.3;   -- deposit = 30% of the price
  c_late_grace_minutes  CONSTANT NUMBER := 30;    -- free minutes before a late fee
  -- Limits per rental unit
  c_max_hours           CONSTANT NUMBER := 12;
  c_max_days            CONSTANT NUMBER := 30;
  c_max_weeks           CONSTANT NUMBER := 8;
  -- Loyalty and archiving
  c_loyal_rentals       CONSTANT NUMBER := 3;     -- closed rentals to be loyal
  c_loyal_discount      CONSTANT NUMBER := 0.05;  -- 5% off
  c_archive_months      CONSTANT NUMBER := 6;     -- archive closed bookings older than this
  c_bulk_limit          CONSTANT PLS_INTEGER := 500;
  -- Error codes (messages are written where the error is raised)
  c_err_customer        CONSTANT PLS_INTEGER := -20001;
  c_err_car             CONSTANT PLS_INTEGER := -20002;
  c_err_not_available   CONSTANT PLS_INTEGER := -20003;
  c_err_unit_qty        CONSTANT PLS_INTEGER := -20004;
  c_err_booking         CONSTANT PLS_INTEGER := -20005;
  c_err_status          CONSTANT PLS_INTEGER := -20006;
  c_err_amount          CONSTANT PLS_INTEGER := -20007;
  c_err_duplicate_ref   CONSTANT PLS_INTEGER := -20008;
  c_err_payment_value   CONSTANT PLS_INTEGER := -20009;
  c_err_dates           CONSTANT PLS_INTEGER := -20010;
  c_err_unexpected      CONSTANT PLS_INTEGER := -20099;
END rf_constants;
/
SHOW ERRORS PACKAGE rf_constants
