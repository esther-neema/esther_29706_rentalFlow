-- =============================================================================
-- Script      : 04_fn_customer_balance.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Amount still unpaid on a booking (price + extra charges - successful payments). Called by prc_record_payment and prc_return_car.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_customer_balance (
  p_booking_id IN booking.booking_id%TYPE
) RETURN booking.total_amount%TYPE
IS
  v_due  booking.total_amount%TYPE;
  v_paid payment.amount%TYPE;
BEGIN
  SELECT total_amount + extra_charges INTO v_due
  FROM   booking WHERE booking_id = p_booking_id;

  SELECT NVL(SUM(amount), 0) INTO v_paid
  FROM   payment
  WHERE  booking_id = p_booking_id AND payment_status = 'SUCCESS';

  RETURN v_due - v_paid;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_booking, 'Booking ' || p_booking_id || ' does not exist.');
END fn_customer_balance;
/
SHOW ERRORS FUNCTION fn_customer_balance
