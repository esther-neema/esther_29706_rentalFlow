-- =============================================================================
-- Script      : 05_prc_make_booking.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Save a new booking (status RESERVED) after checking the customer, the price rules and that the car is free. Does not COMMIT: the caller decides.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE prc_make_booking (
  p_customer_id IN  customer.customer_id%TYPE,
  p_car_id      IN  car.car_id%TYPE,
  p_pickup      IN  booking.pickup_datetime%TYPE,
  p_unit        IN  booking.rental_unit%TYPE,
  p_qty         IN  NUMBER,
  p_booking_id  OUT booking.booking_id%TYPE,
  p_total       OUT booking.total_amount%TYPE
)
IS
  v_unit  booking.rental_unit%TYPE := UPPER(p_unit);
  v_due   booking.due_datetime%TYPE;
  v_count PLS_INTEGER;
BEGIN
  SAVEPOINT sp_make_booking;

  SELECT COUNT(*) INTO v_count FROM customer WHERE customer_id = p_customer_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_customer, 'Customer ' || p_customer_id || ' does not exist.');
  END IF;

  IF p_pickup IS NULL OR p_pickup < SYSDATE THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_dates, 'The pickup time cannot be in the past.');
  END IF;

  -- The price function also checks the unit, the quantity and the car.
  p_total := fn_calc_rental_price(p_car_id, v_unit, p_qty);

  v_due := CASE v_unit WHEN 'HOUR' THEN p_pickup + p_qty / 24
                       WHEN 'DAY'  THEN p_pickup + p_qty
                       ELSE              p_pickup + 7 * p_qty END;

  IF fn_is_car_available(p_car_id, p_pickup, v_due) = 'N' THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_not_available,
      'Car ' || p_car_id || ' is not available at that time.');
  END IF;

  INSERT INTO booking (customer_id, car_id, pickup_datetime, due_datetime,
                       rental_unit, total_amount, status)
  VALUES (p_customer_id, p_car_id, p_pickup, v_due, v_unit, p_total, 'RESERVED')
  RETURNING booking_id INTO p_booking_id;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_make_booking;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                                   -- our own clear message
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
    END IF;
END prc_make_booking;
/
SHOW ERRORS PROCEDURE prc_make_booking
