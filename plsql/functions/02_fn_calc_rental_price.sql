-- =============================================================================
-- Script      : 02_fn_calc_rental_price.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Price of a rental (HOUR, DAY or WEEK) from the car daily rate. Called by prc_make_booking.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_calc_rental_price (
  p_car_id IN car.car_id%TYPE,
  p_unit   IN booking.rental_unit%TYPE,
  p_qty    IN NUMBER
) RETURN booking.total_amount%TYPE
IS
  v_rate   car.daily_rate%TYPE;
  v_amount booking.total_amount%TYPE;
BEGIN
  IF p_qty IS NULL OR p_qty <= 0 OR p_qty <> TRUNC(p_qty) THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_unit_qty, 'Quantity must be a whole number above zero.');
  END IF;

  SELECT daily_rate INTO v_rate FROM car WHERE car_id = p_car_id;

  CASE UPPER(p_unit)
    WHEN 'HOUR' THEN
      IF p_qty > rf_constants.c_max_hours THEN
        RAISE_APPLICATION_ERROR(rf_constants.c_err_unit_qty,
          'At most ' || rf_constants.c_max_hours || ' hours. Book by DAY instead.');
      END IF;
      v_amount := v_rate / rf_constants.c_hour_divisor * p_qty;
    WHEN 'DAY' THEN
      IF p_qty > rf_constants.c_max_days THEN
        RAISE_APPLICATION_ERROR(rf_constants.c_err_unit_qty,
          'At most ' || rf_constants.c_max_days || ' days. Book by WEEK instead.');
      END IF;
      v_amount := v_rate * p_qty;
    WHEN 'WEEK' THEN
      IF p_qty > rf_constants.c_max_weeks THEN
        RAISE_APPLICATION_ERROR(rf_constants.c_err_unit_qty,
          'At most ' || rf_constants.c_max_weeks || ' weeks.');
      END IF;
      v_amount := v_rate * rf_constants.c_week_paid_days * p_qty;
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unit_qty,
        'Rental unit "' || p_unit || '" is not valid. Use HOUR, DAY or WEEK.');
  END CASE;

  RETURN ROUND(v_amount, rf_constants.c_round_to);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_car, 'Car ' || p_car_id || ' does not exist.');
END fn_calc_rental_price;
/
SHOW ERRORS FUNCTION fn_calc_rental_price
