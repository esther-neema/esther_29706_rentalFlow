-- =============================================================================
-- Script      : 08_prc_return_car.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Return: add a late fee and any damage cost, close the booking, open a repair if damaged, and set the car status. Returns the amount still due (OUT). Does not COMMIT.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE prc_return_car (
  p_booking_id  IN  booking.booking_id%TYPE,
  p_return_time IN  booking.actual_return_datetime%TYPE,
  p_damage_cost IN  maintenance.cost%TYPE DEFAULT 0,
  p_damage_note IN  maintenance.description%TYPE DEFAULT NULL,
  p_amount_due  OUT booking.total_amount%TYPE
)
IS
  v_booking  booking%ROWTYPE;
  v_rate     car.daily_rate%TYPE;
  v_late_hrs NUMBER := 0;
  v_late_fee booking.extra_charges%TYPE := 0;
BEGIN
  SAVEPOINT sp_return_car;

  BEGIN
    SELECT * INTO v_booking FROM booking WHERE booking_id = p_booking_id FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_booking, 'Booking ' || p_booking_id || ' does not exist.');
  END;

  IF v_booking.status <> 'ACTIVE' THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_status,
      'Booking is ' || v_booking.status || ', so the car cannot be returned.');
  END IF;
  IF p_return_time IS NULL OR p_return_time <= v_booking.pickup_datetime THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_dates, 'The return time must be after the pickup time.');
  END IF;
  IF NVL(p_damage_cost, 0) < 0 THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_amount, 'Damage cost cannot be negative.');
  END IF;

  -- Late fee: each started hour after the grace time costs 1/8 of a day.
  IF p_return_time > v_booking.due_datetime + rf_constants.c_late_grace_minutes / 1440 THEN
    SELECT daily_rate INTO v_rate FROM car WHERE car_id = v_booking.car_id;
    v_late_hrs := CEIL((p_return_time - v_booking.due_datetime) * 24);
    v_late_fee := ROUND(v_rate / rf_constants.c_hour_divisor * v_late_hrs, rf_constants.c_round_to);
  END IF;

  UPDATE booking
  SET    actual_return_datetime = p_return_time,
         extra_charges = extra_charges + v_late_fee + NVL(p_damage_cost, 0),
         status = 'CLOSED'
  WHERE  booking_id = p_booking_id;

  IF NVL(p_damage_cost, 0) > 0 THEN
    INSERT INTO maintenance (car_id, booking_id, start_date, description, cost)
    VALUES (v_booking.car_id, p_booking_id, TRUNC(p_return_time),
            NVL(p_damage_note, 'Damage found at return'), p_damage_cost);
    UPDATE car SET status = 'MAINTENANCE' WHERE car_id = v_booking.car_id;
  ELSE
    UPDATE car SET status = 'AVAILABLE' WHERE car_id = v_booking.car_id;
  END IF;

  p_amount_due := fn_customer_balance(p_booking_id);
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_return_car;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                                   -- our own clear message
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
    END IF;
END prc_return_car;
/
SHOW ERRORS PROCEDURE prc_return_car
