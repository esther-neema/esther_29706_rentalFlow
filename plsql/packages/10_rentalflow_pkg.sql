-- =============================================================================
-- Script      : 10_rentalflow_pkg.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development
-- Purpose     : Main package. Public: book_with_deposit (one transaction),
--               apply_loyalty_discount (IN OUT parameter) and
--               archive_old_bookings (explicit cursor, BULK COLLECT, FORALL).
--               Hidden in the body: closed_rentals and check_customer.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE rentalflow_pkg AS
  -- Book a car and take the 30% deposit as ONE unit: both are saved, or
  -- neither is. Commits when everything worked.
  PROCEDURE book_with_deposit (
    p_customer_id IN  customer.customer_id%TYPE,
    p_car_id      IN  car.car_id%TYPE,
    p_pickup      IN  booking.pickup_datetime%TYPE,
    p_unit        IN  booking.rental_unit%TYPE,
    p_qty         IN  NUMBER,
    p_method      IN  payment.method%TYPE,
    p_ref         IN  payment.transaction_ref%TYPE,
    p_booking_id  OUT booking.booking_id%TYPE);

  -- Lower the amount by the loyalty discount if the customer has enough
  -- closed rentals. p_amount goes IN and comes back OUT changed.
  PROCEDURE apply_loyalty_discount (
    p_customer_id IN     customer.customer_id%TYPE,
    p_amount      IN OUT booking.total_amount%TYPE);

  -- Batch job: mark CLOSED bookings that ended before p_before as ARCHIVED.
  PROCEDURE archive_old_bookings (
    p_before   IN  DATE DEFAULT ADD_MONTHS(TRUNC(SYSDATE), -rf_constants.c_archive_months),
    p_archived OUT PLS_INTEGER);
END rentalflow_pkg;
/
SHOW ERRORS PACKAGE rentalflow_pkg

CREATE OR REPLACE PACKAGE BODY rentalflow_pkg AS

  -- ------------------------------------------------ hidden helpers
  FUNCTION closed_rentals (p_customer_id IN customer.customer_id%TYPE) RETURN PLS_INTEGER IS
    v_count PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM booking
    WHERE  customer_id = p_customer_id AND status IN ('CLOSED', 'ARCHIVED');
    RETURN v_count;
  END closed_rentals;

  PROCEDURE check_customer (p_customer_id IN customer.customer_id%TYPE) IS
    v_count PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_count FROM customer WHERE customer_id = p_customer_id;
    IF v_count = 0 THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_customer,
        'Customer ' || p_customer_id || ' does not exist.');
    END IF;
  END check_customer;

  -- ------------------------------------------------ public procedures
  PROCEDURE book_with_deposit (
    p_customer_id IN  customer.customer_id%TYPE,
    p_car_id      IN  car.car_id%TYPE,
    p_pickup      IN  booking.pickup_datetime%TYPE,
    p_unit        IN  booking.rental_unit%TYPE,
    p_qty         IN  NUMBER,
    p_method      IN  payment.method%TYPE,
    p_ref         IN  payment.transaction_ref%TYPE,
    p_booking_id  OUT booking.booking_id%TYPE)
  IS
    v_total      booking.total_amount%TYPE;
    v_payment_id payment.payment_id%TYPE;
  BEGIN
    check_customer(p_customer_id);
    prc_make_booking(p_customer_id, p_car_id, p_pickup, p_unit, p_qty, p_booking_id, v_total);
    prc_record_payment(p_booking_id,
                       ROUND(v_total * rf_constants.c_deposit_share, rf_constants.c_round_to),
                       'DEPOSIT', p_method, p_ref, 'SUCCESS', v_payment_id);
    COMMIT;                                         -- the whole unit worked
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;                                     -- nothing of the unit is kept
      p_booking_id := NULL;
      RAISE;
  END book_with_deposit;

  PROCEDURE apply_loyalty_discount (
    p_customer_id IN     customer.customer_id%TYPE,
    p_amount      IN OUT booking.total_amount%TYPE)
  IS
  BEGIN
    check_customer(p_customer_id);
    IF p_amount IS NULL OR p_amount <= 0 THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_amount, 'Amount must be above zero.');
    END IF;
    IF closed_rentals(p_customer_id) >= rf_constants.c_loyal_rentals THEN
      p_amount := ROUND(p_amount * (1 - rf_constants.c_loyal_discount), rf_constants.c_round_to);
    END IF;
  END apply_loyalty_discount;

  PROCEDURE archive_old_bookings (
    p_before   IN  DATE DEFAULT ADD_MONTHS(TRUNC(SYSDATE), -rf_constants.c_archive_months),
    p_archived OUT PLS_INTEGER)
  IS
    -- Explicit cursor: every closed booking that ended before the date.
    CURSOR c_old_bookings IS
      SELECT booking_id FROM booking
      WHERE  status = 'CLOSED' AND due_datetime < p_before;
    TYPE t_ids IS TABLE OF booking.booking_id%TYPE;
    v_ids t_ids;
  BEGIN
    IF p_before IS NULL OR p_before > SYSDATE THEN
      RAISE_APPLICATION_ERROR(rf_constants.c_err_dates, 'The archive date must be in the past.');
    END IF;
    p_archived := 0;
    OPEN c_old_bookings;
    LOOP
      -- 500 rows per trip instead of one: far fewer switches between PL/SQL and SQL.
      FETCH c_old_bookings BULK COLLECT INTO v_ids LIMIT rf_constants.c_bulk_limit;
      EXIT WHEN v_ids.COUNT = 0;
      FORALL i IN 1 .. v_ids.COUNT
        UPDATE booking SET status = 'ARCHIVED' WHERE booking_id = v_ids(i);
      p_archived := p_archived + SQL%ROWCOUNT;
    END LOOP;
    CLOSE c_old_bookings;
    COMMIT;                                         -- a batch job that runs alone
  EXCEPTION
    WHEN OTHERS THEN
      IF c_old_bookings%ISOPEN THEN CLOSE c_old_bookings; END IF;
      ROLLBACK;
      IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE;
      ELSE RAISE_APPLICATION_ERROR(rf_constants.c_err_unexpected, 'Unexpected error: ' || SQLERRM);
      END IF;
  END archive_old_bookings;

END rentalflow_pkg;
/
SHOW ERRORS PACKAGE BODY rentalflow_pkg
