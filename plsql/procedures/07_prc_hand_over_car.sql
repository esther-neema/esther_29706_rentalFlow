-- =============================================================================
-- Script      : 07_prc_hand_over_car.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Pickup: a RESERVED booking becomes ACTIVE (contract signed now) and the car becomes RENTED. Both changes succeed or fail together. Does not COMMIT.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE prc_hand_over_car (
  p_booking_id IN booking.booking_id%TYPE
)
IS
  v_status booking.status%TYPE;
  v_car_id booking.car_id%TYPE;
BEGIN
  SAVEPOINT sp_hand_over;

  BEGIN
    SELECT status, car_id INTO v_status, v_car_id
    FROM   booking WHERE booking_id = p_booking_id
    FOR UPDATE;                                      -- lock the booking row
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_booking, 'Booking ' || p_booking_id || ' does not exist.');
  END;

  IF v_status <> 'RESERVED' THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_status,
      'Booking is ' || v_status || ', so the car cannot be handed over.');
  END IF;

  UPDATE booking SET status = 'ACTIVE', contract_signed_at = SYSDATE
  WHERE  booking_id = p_booking_id;

  UPDATE car SET status = 'RENTED' WHERE car_id = v_car_id;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_hand_over;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                                   -- our own clear message
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
    END IF;
END prc_hand_over_car;
/
SHOW ERRORS PROCEDURE prc_hand_over_car
