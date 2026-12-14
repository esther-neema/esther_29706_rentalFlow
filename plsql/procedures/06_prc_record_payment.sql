-- =============================================================================
-- Script      : 06_prc_record_payment.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Record one payment (MoMo, Airtel Money or bank) for a booking. A successful payment cannot be more than what is still owed. Does not COMMIT.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE prc_record_payment (
  p_booking_id IN  payment.booking_id%TYPE,
  p_amount     IN  payment.amount%TYPE,
  p_type       IN  payment.payment_type%TYPE,
  p_method     IN  payment.method%TYPE,
  p_ref        IN  payment.transaction_ref%TYPE,
  p_status     IN  payment.payment_status%TYPE DEFAULT 'SUCCESS',
  p_payment_id OUT payment.payment_id%TYPE
)
IS
  v_status booking.status%TYPE;
BEGIN
  SAVEPOINT sp_record_payment;

  BEGIN
    SELECT status INTO v_status FROM booking WHERE booking_id = p_booking_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_booking, 'Booking ' || p_booking_id || ' does not exist.');
  END;

  IF v_status IN ('CANCELLED', 'ARCHIVED') THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_status,
      'Booking is ' || v_status || ', so a payment is not allowed.');
  END IF;

  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_amount, 'Payment amount must be above zero.');
  END IF;

  IF UPPER(p_status) = 'SUCCESS' AND p_amount > fn_customer_balance(p_booking_id) THEN
    RAISE_APPLICATION_ERROR(rf_constants.c_err_amount,
      'Payment amount is more than the balance of ' || fn_customer_balance(p_booking_id) || ' RWF.');
  END IF;

  INSERT INTO payment (booking_id, amount, payment_type, method, transaction_ref, payment_status)
  VALUES (p_booking_id, p_amount, UPPER(p_type), UPPER(p_method), p_ref, UPPER(p_status))
  RETURNING payment_id INTO p_payment_id;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_record_payment;
    RAISE_APPLICATION_ERROR(rf_constants.c_err_duplicate_ref,
      'Transaction reference ' || p_ref || ' was already recorded.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_record_payment;
    IF SQLCODE = -2290 THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_payment_value,
        'Payment type, method or status is not valid.');
    ELSIF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSE
      RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
    END IF;
END prc_record_payment;
/
SHOW ERRORS PROCEDURE prc_record_payment
