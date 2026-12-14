-- =============================================================================
-- Script      : 03_fn_is_car_available.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Y if a car is free between two times (no active booking, no open repair), else N. Called by prc_make_booking and the booking desk.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_is_car_available (
  p_car_id IN car.car_id%TYPE,
  p_from   IN booking.pickup_datetime%TYPE,
  p_to     IN booking.due_datetime%TYPE
) RETURN VARCHAR2
IS
  v_status car.status%TYPE;
  v_count  PLS_INTEGER;
BEGIN
  IF p_from IS NULL OR p_to IS NULL OR p_to <= p_from THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_dates, 'The end time must be after the start time.');
  END IF;

  SELECT status INTO v_status FROM car WHERE car_id = p_car_id;

  -- A booking that is still reserved or running and overlaps the period.
  SELECT COUNT(*) INTO v_count
  FROM   booking
  WHERE  car_id = p_car_id
  AND    status IN ('RESERVED', 'ACTIVE')
  AND    pickup_datetime < p_to
  AND    due_datetime    > p_from;
  IF v_count > 0 THEN
    RETURN 'N';
  END IF;

  -- A repair that is still open or overlaps the period.
  SELECT COUNT(*) INTO v_count
  FROM   maintenance
  WHERE  car_id = p_car_id
  AND    start_date < p_to
  AND    (end_date IS NULL OR end_date > p_from);
  IF v_count > 0 THEN
    RETURN 'N';
  END IF;

  RETURN 'Y';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_car, 'Car ' || p_car_id || ' does not exist.');
END fn_is_car_available;
/
SHOW ERRORS FUNCTION fn_is_car_available
