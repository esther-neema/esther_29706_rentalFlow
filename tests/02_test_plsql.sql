-- =============================================================================
-- Script      : 02_test_plsql.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (tests)
-- Purpose     : Test every function, procedure and the package with normal, edge and invalid inputs. Every test is recorded in TEST_LOG (expected vs actual, PASS or FAIL). Test rows are removed at the end.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 100
SET SERVEROUTPUT ON
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;


-- Table that records every test (kept after the run).
BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE test_log (
      test_id   VARCHAR2(5),
      object    VARCHAR2(30),
      test_case VARCHAR2(90),
      kind      VARCHAR2(7),
      expected  VARCHAR2(60),
      actual    VARCHAR2(60),
      result    VARCHAR2(4),
      run_at    DATE DEFAULT SYSDATE)';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -955 THEN EXECUTE IMMEDIATE 'DELETE FROM test_log'; ELSE RAISE; END IF;
END;
/

DECLARE
  v_car       car.car_id%TYPE;       -- a free car for the tests
  v_car2      car.car_id%TYPE;
  v_rate      car.daily_rate%TYPE;
  v_cust      customer.customer_id%TYPE := 1;
  v_loyal     customer.customer_id%TYPE;
  v_new_cust  customer.customer_id%TYPE;
  v_b1        booking.booking_id%TYPE;
  v_b2        booking.booking_id%TYPE;
  v_b3        booking.booking_id%TYPE;
  v_b4        booking.booking_id%TYPE;
  v_total     booking.total_amount%TYPE;
  v_pay       payment.payment_id%TYPE;
  v_due       booking.total_amount%TYPE;
  v_amount    booking.total_amount%TYPE;
  v_num       NUMBER;
  v_num2      NUMBER;
  v_txt       VARCHAR2(60);
  v_start     DATE := TRUNC(SYSDATE) + 400 + 10 / 24;  -- a future pickup, 10:00

  PROCEDURE log_test (p_id VARCHAR2, p_obj VARCHAR2, p_case VARCHAR2, p_kind VARCHAR2,
                      p_expected VARCHAR2, p_actual VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;    -- the log is kept even if the test rolls back
  BEGIN
    INSERT INTO test_log (test_id, object, test_case, kind, expected, actual, result)
    VALUES (p_id, p_obj, p_case, p_kind, p_expected, p_actual,
            CASE WHEN p_expected = p_actual THEN 'PASS' ELSE 'FAIL' END);
    COMMIT;
  END;
  FUNCTION err RETURN VARCHAR2 IS BEGIN RETURN 'ORA' || SQLCODE; END;
BEGIN
  SELECT MIN(c.car_id) INTO v_car FROM car c
  WHERE  c.status = 'AVAILABLE' AND NOT EXISTS (SELECT 1 FROM booking b WHERE b.car_id = c.car_id)
  AND    NOT EXISTS (SELECT 1 FROM maintenance m WHERE m.car_id = c.car_id);
  SELECT MIN(c.car_id) INTO v_car2 FROM car c
  WHERE  c.car_id > v_car AND c.status = 'AVAILABLE'
  AND    NOT EXISTS (SELECT 1 FROM booking b WHERE b.car_id = c.car_id)
  AND    NOT EXISTS (SELECT 1 FROM maintenance m WHERE m.car_id = c.car_id);
  SELECT daily_rate INTO v_rate FROM car WHERE car_id = v_car;
  SELECT MIN(customer_id) INTO v_loyal FROM (SELECT customer_id FROM booking
         WHERE status = 'CLOSED' GROUP BY customer_id HAVING COUNT(*) >= 3);
  DBMS_OUTPUT.PUT_LINE('Test car ' || v_car || ', second car ' || v_car2 || ', daily rate ' || v_rate);

  -- ============================== fn_calc_rental_price
  log_test('T01', 'fn_calc_rental_price', '3 days', 'normal',
           TO_CHAR(ROUND(v_rate * 3, -2)), TO_CHAR(fn_calc_rental_price(v_car, 'DAY', 3)));
  log_test('T02', 'fn_calc_rental_price', '12 hours (upper limit)', 'edge',
           TO_CHAR(ROUND(v_rate / 8 * 12, -2)), TO_CHAR(fn_calc_rental_price(v_car, 'HOUR', 12)));
  log_test('T03', 'fn_calc_rental_price', '1 week = 6 paid days', 'normal',
           TO_CHAR(ROUND(v_rate * 6, -2)), TO_CHAR(fn_calc_rental_price(v_car, 'week', 1)));
  BEGIN v_num := fn_calc_rental_price(v_car, 'HOUR', 13); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T04', 'fn_calc_rental_price', '13 hours (over the limit)', 'edge', 'ORA-20004', v_txt);
  BEGIN v_num := fn_calc_rental_price(v_car, 'MONTH', 1); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T05', 'fn_calc_rental_price', 'unit MONTH', 'invalid', 'ORA-20004', v_txt);
  BEGIN v_num := fn_calc_rental_price(v_car, 'DAY', 0); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T06', 'fn_calc_rental_price', 'quantity 0', 'invalid', 'ORA-20004', v_txt);
  BEGIN v_num := fn_calc_rental_price(0, 'DAY', 1); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T07', 'fn_calc_rental_price', 'car 0 does not exist', 'invalid', 'ORA-20002', v_txt);

  -- ============================== fn_is_car_available
  log_test('T08', 'fn_is_car_available', 'free car', 'normal', 'Y',
           fn_is_car_available(v_car, v_start, v_start + 2));
  BEGIN v_txt := fn_is_car_available(v_car, v_start + 2, v_start); 
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T09', 'fn_is_car_available', 'end before start', 'invalid', 'ORA-20010', v_txt);

  -- ============================== prc_make_booking
  prc_make_booking(v_cust, v_car, v_start, 'DAY', 2, v_b1, v_total);
  SELECT status INTO v_txt FROM booking WHERE booking_id = v_b1;
  log_test('T10', 'prc_make_booking', '2-day booking saved as RESERVED', 'normal', 'RESERVED', v_txt);
  log_test('T11', 'fn_is_car_available', 'same car, overlapping time', 'normal', 'N',
           fn_is_car_available(v_car, v_start + 1, v_start + 3));
  log_test('T12', 'fn_is_car_available', 'starts exactly when the booking ends', 'edge', 'Y',
           fn_is_car_available(v_car, v_start + 2, v_start + 3));
  BEGIN prc_make_booking(v_cust, v_car, v_start + 1, 'DAY', 1, v_b2, v_total); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T13', 'prc_make_booking', 'double booking of the same car', 'invalid', 'ORA-20003', v_txt);
  BEGIN prc_make_booking(999999, v_car2, v_start, 'DAY', 1, v_b2, v_total); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T14', 'prc_make_booking', 'customer 999999 does not exist', 'invalid', 'ORA-20001', v_txt);
  BEGIN prc_make_booking(v_cust, v_car2, SYSDATE - 1, 'DAY', 1, v_b2, v_total); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T15', 'prc_make_booking', 'pickup in the past', 'invalid', 'ORA-20010', v_txt);

  -- ============================== fn_customer_balance and prc_record_payment
  log_test('T16', 'fn_customer_balance', 'new booking, nothing paid', 'normal',
           TO_CHAR(v_total), TO_CHAR(fn_customer_balance(v_b1)));
  prc_record_payment(v_b1, 1000, 'DEPOSIT', 'MOMO', 'TEST-REF-0001', 'SUCCESS', v_pay);
  log_test('T17', 'prc_record_payment', 'MoMo deposit of 1,000 RWF', 'normal',
           TO_CHAR(v_total - 1000), TO_CHAR(fn_customer_balance(v_b1)));
  BEGIN prc_record_payment(v_b1, 1000, 'DEPOSIT', 'MOMO', 'TEST-REF-0001', 'SUCCESS', v_pay); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T18', 'prc_record_payment', 'same transaction reference again', 'invalid', 'ORA-20008', v_txt);
  BEGIN prc_record_payment(v_b1, 0, 'DEPOSIT', 'MOMO', 'TEST-REF-0002', 'SUCCESS', v_pay); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T19', 'prc_record_payment', 'amount 0', 'invalid', 'ORA-20007', v_txt);
  BEGIN prc_record_payment(v_b1, v_total, 'RENTAL_FEE', 'BANK', 'TEST-REF-0003', 'SUCCESS', v_pay); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T20', 'prc_record_payment', 'more than the balance', 'edge', 'ORA-20007', v_txt);
  BEGIN prc_record_payment(v_b1, 500, 'DEPOSIT', 'CASH', 'TEST-REF-0004', 'SUCCESS', v_pay); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T21', 'prc_record_payment', 'method CASH is not allowed', 'invalid', 'ORA-20009', v_txt);
  BEGIN v_num := fn_customer_balance(0); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T22', 'fn_customer_balance', 'booking 0 does not exist', 'invalid', 'ORA-20005', v_txt);

  -- ============================== prc_hand_over_car and prc_return_car
  prc_hand_over_car(v_b1);
  SELECT b.status || '/' || c.status INTO v_txt FROM booking b JOIN car c ON c.car_id = b.car_id
  WHERE  b.booking_id = v_b1;
  log_test('T23', 'prc_hand_over_car', 'pickup: booking and car status', 'normal', 'ACTIVE/RENTED', v_txt);
  BEGIN prc_hand_over_car(v_b1); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T24', 'prc_hand_over_car', 'hand over the same booking twice', 'invalid', 'ORA-20006', v_txt);
  BEGIN prc_return_car(v_b1, v_start - 1, 0, NULL, v_due); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T25', 'prc_return_car', 'return before pickup', 'invalid', 'ORA-20010', v_txt);
  -- Back 3 hours late with 100,000 RWF damage: fee = 3 x rate / 8, plus the damage.
  prc_return_car(v_b1, v_start + 2 + 3 / 24, 100000, 'Test: broken mirror', v_due);
  SELECT TO_CHAR(extra_charges) INTO v_txt FROM booking WHERE booking_id = v_b1;
  log_test('T26', 'prc_return_car', '3 hours late + 100,000 damage = extra charges', 'normal',
           TO_CHAR(ROUND(v_rate / 8 * 3, -2) + 100000), v_txt);
  SELECT b.status || '/' || c.status || '/' || COUNT(m.maintenance_id) INTO v_txt
  FROM booking b JOIN car c ON c.car_id = b.car_id
  LEFT JOIN maintenance m ON m.booking_id = b.booking_id
  WHERE b.booking_id = v_b1 GROUP BY b.status, c.status;
  log_test('T27', 'prc_return_car', 'booking closed, car in repair, 1 repair row', 'normal',
           'CLOSED/MAINTENANCE/1', v_txt);
  log_test('T28', 'prc_return_car', 'OUT amount due = balance', 'normal',
           TO_CHAR(fn_customer_balance(v_b1)), TO_CHAR(v_due));

  -- ============================== prc_cancel_booking
  prc_make_booking(v_cust, v_car2, v_start, 'HOUR', 4, v_b2, v_total);
  prc_cancel_booking(v_b2);
  SELECT status INTO v_txt FROM booking WHERE booking_id = v_b2;
  log_test('T29', 'prc_cancel_booking', 'cancel a reserved booking', 'normal', 'CANCELLED', v_txt);
  BEGIN prc_cancel_booking(v_b1); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T30', 'prc_cancel_booking', 'cancel a closed booking', 'invalid', 'ORA-20006', v_txt);

  -- Undo the test changes so far (nothing was committed by these procedures).
  ROLLBACK;
  SELECT COUNT(*) INTO v_num FROM booking WHERE booking_id IN (v_b1, v_b2);
  log_test('T31', 'transaction', 'procedures do not commit: rollback removes test rows', 'normal', '0', TO_CHAR(v_num));

  -- ============================== rentalflow_pkg
  v_amount := 100000;
  rentalflow_pkg.apply_loyalty_discount(v_loyal, v_amount);
  log_test('T32', 'rentalflow_pkg', 'loyal customer gets 5% off (IN OUT)', 'normal', '95000', TO_CHAR(v_amount));
  INSERT INTO customer (full_name, id_number, phone, licence_no)
  VALUES ('Test New Customer', '1200080000999001', '+250780999001', 'RW-DL-TEST01')
  RETURNING customer_id INTO v_new_cust;
  v_amount := 100000;
  rentalflow_pkg.apply_loyalty_discount(v_new_cust, v_amount);
  log_test('T33', 'rentalflow_pkg', 'new customer: no discount', 'edge', '100000', TO_CHAR(v_amount));
  COMMIT;   -- keep the test customer for the next tests (removed at the end)

  rentalflow_pkg.book_with_deposit(v_new_cust, v_car2, v_start + 10, 'DAY', 2, 'MOMO', 'TEST-REF-0100', v_b3);
  SELECT COUNT(*) INTO v_num FROM payment WHERE booking_id = v_b3 AND payment_type = 'DEPOSIT';
  log_test('T34', 'rentalflow_pkg', 'book_with_deposit saves booking + deposit', 'normal', '1', TO_CHAR(v_num));

  -- Failure part-way: the booking step works, then the deposit fails (same
  -- reference as T34). The whole unit must be undone: no new booking left.
  SELECT COUNT(*) INTO v_num FROM booking;
  BEGIN
    rentalflow_pkg.book_with_deposit(v_new_cust, v_car2, v_start + 20, 'DAY', 1, 'MOMO', 'TEST-REF-0100', v_b4);
    v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  SELECT COUNT(*) INTO v_num2 FROM booking;
  log_test('T35', 'rentalflow_pkg', 'deposit fails part-way: error', 'invalid', 'ORA-20008', v_txt);
  log_test('T36', 'rentalflow_pkg', 'deposit fails part-way: bookings unchanged', 'normal',
           TO_CHAR(v_num), TO_CHAR(v_num2));

  -- Bulk archive (explicit cursor): closed bookings that ended before 1 Feb 2026.
  SELECT COUNT(*) INTO v_num FROM booking WHERE status = 'CLOSED' AND due_datetime < DATE '2026-02-01';
  rentalflow_pkg.archive_old_bookings(DATE '2026-02-01', v_num2);
  log_test('T37', 'rentalflow_pkg', 'archive_old_bookings count', 'normal', TO_CHAR(v_num), TO_CHAR(v_num2));
  BEGIN rentalflow_pkg.archive_old_bookings(SYSDATE + 30, v_num2); v_txt := 'no error';
  EXCEPTION WHEN OTHERS THEN v_txt := err; END;
  log_test('T38', 'rentalflow_pkg', 'archive date in the future', 'invalid', 'ORA-20010', v_txt);

  -- Clean-up: remove the committed test rows and undo the archive.
  DELETE FROM payment WHERE booking_id = v_b3;
  DELETE FROM booking WHERE booking_id = v_b3;
  DELETE FROM customer WHERE customer_id = v_new_cust;
  UPDATE booking SET status = 'CLOSED' WHERE status = 'ARCHIVED';
  COMMIT;
END;
/

-- Recorded results: expected next to actual.
COLUMN object FORMAT A22
COLUMN test_case FORMAT A50
COLUMN expected FORMAT A14
COLUMN actual FORMAT A14
SELECT test_id, object, test_case, kind, expected, actual, result
FROM   test_log ORDER BY test_id;

SELECT result, COUNT(*) AS tests FROM test_log GROUP BY result;
