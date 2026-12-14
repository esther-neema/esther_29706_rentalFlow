-- =============================================================================
-- Script      : 09_prc_cancel_booking.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Cancel a booking that has not started (RESERVED only). The row is kept with status CANCELLED, never deleted. Does not COMMIT.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE prc_cancel_booking (
  p_booking_id IN booking.booking_id%TYPE
)
IS
  v_status booking.status%TYPE;
BEGIN
  SAVEPOINT sp_cancel;

  BEGIN
    SELECT status INTO v_status FROM booking WHERE booking_id = p_booking_id FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_booking, 'Booking ' || p_booking_id || ' does not exist.');
  END;

  IF v_status <> 'RESERVED' THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_status,
      'Booking is ' || v_status || ', so it cannot be cancelled.');
  END IF;

  UPDATE booking SET status = 'CANCELLED' WHERE booking_id = p_booking_id;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_cancel;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                                   -- our own clear message
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
    END IF;
END prc_cancel_booking;
/
SHOW ERRORS PROCEDURE prc_cancel_booking
