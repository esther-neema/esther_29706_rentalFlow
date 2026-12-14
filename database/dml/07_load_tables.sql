-- =============================================================================
-- Script      : 07_load_tables.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Part 1 moves the cleaned real data from staging into the
--               tables, parents first (REGION, CITY, CAR_MAKE, CAR_MODEL,
--               CAR_OWNER, then CAR).
--               Part 2 generates sample data for the tables that are not in
--               the raw file (CUSTOMER, BOOKING, PAYMENT, MAINTENANCE). The
--               customers are made-up people: no real personal data is used.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- Exchange rate used to turn USD prices into Rwandan francs (RWF):
-- 1 USD = 1,478 RWF (mid-market rate on 8 December 2026, xe.com).
-- Replace it with the National Bank of Rwanda rate of the loading day if needed.
DEFINE usd_to_rwf = 1478

-- ================================================ PART 1: REAL DATA (6 tables)
INSERT INTO region (region_code, country_code)
SELECT DISTINCT location_state, location_country FROM stg_car_rental;

INSERT INTO city (city_name, region_code)
SELECT city_name, region_code FROM (
  SELECT DISTINCT location_city AS city_name, location_state AS region_code
  FROM stg_car_rental)
ORDER BY region_code, city_name;

INSERT INTO car_make (make_name)
SELECT make_name FROM (SELECT DISTINCT vehicle_make AS make_name FROM stg_car_rental)
ORDER BY make_name;

INSERT INTO car_model (make_id, model_name, vehicle_type)
SELECT make_id, model_name, vehicle_type FROM (
  SELECT DISTINCT m.make_id, s.vehicle_model AS model_name, s.vehicle_type
  FROM   stg_car_rental s
  JOIN   car_make m ON m.make_name = s.vehicle_make)
ORDER BY make_id, model_name;

INSERT INTO car_owner (owner_code)
SELECT owner_code FROM (SELECT DISTINCT owner_id AS owner_code FROM stg_car_rental)
ORDER BY owner_code;

-- CAR keeps the record number of the raw file as its key (car_id = raw_row_no),
-- so any car can be traced back to its line in CarRentalData.csv.
INSERT INTO car (car_id, model_id, owner_id, city_id, model_year, fuel_type,
                 daily_rate, latitude, longitude, rating, review_count,
                 trips_taken, status)
SELECT s.raw_row_no,
       mo.model_id,
       o.owner_id,
       c.city_id,
       TO_NUMBER(s.vehicle_year),
       s.fuel_type,
       ROUND(TO_NUMBER(s.rate_daily) * &usd_to_rwf, -2),     -- USD to RWF, nearest 100
       TO_NUMBER(s.location_latitude),
       TO_NUMBER(s.location_longitude),
       TO_NUMBER(s.rating),
       TO_NUMBER(s.review_count),
       TO_NUMBER(s.renter_trips_taken),
       'AVAILABLE'
FROM   stg_car_rental s
JOIN   car_make  mk ON mk.make_name  = s.vehicle_make
JOIN   car_model mo ON mo.make_id    = mk.make_id AND mo.model_name = s.vehicle_model
JOIN   car_owner o  ON o.owner_code  = s.owner_id
JOIN   city      c  ON c.city_name   = s.location_city AND c.region_code = s.location_state;

COMMIT;

-- =========================================== PART 2: SAMPLE DATA (4 tables)
-- DBMS_RANDOM.SEED makes the "random" values the same every time it runs.
DECLARE
  TYPE t_names IS TABLE OF VARCHAR2(20);
  v_first t_names := t_names('Aline','Eric','Grace','Jean','Diane','Patrick','Claudine',
                             'Emmanuel','Josiane','Olivier','Chantal','Eric','Sandrine',
                             'Fabrice','Divine','Kevin','Ange','Yves','Clarisse','David');
  v_last  t_names := t_names('Uwase','Mugisha','Niyonsaba','Habimana','Ingabire','Nshimiyimana',
                             'Uwimana','Mukamana','Hakizimana','Iradukunda','Ishimwe','Nkurunziza',
                             'Umutoni','Bizimana','Tuyisenge');
  c_today       CONSTANT DATE := DATE '2026-12-10';
  c_customers   CONSTANT PLS_INTEGER := 300;
  v_pick        DATE;
  v_due         DATE;
  v_return      DATE;
  v_unit        VARCHAR2(5);
  v_len         NUMBER;
  v_amount      NUMBER;
  v_extra       NUMBER;
  v_status      VARCHAR2(10);
  v_booking_id  NUMBER;
  v_bookings    PLS_INTEGER;
  v_cost        NUMBER;
  v_r           NUMBER;
  v_method      VARCHAR2(12);
  v_pay_id      NUMBER;
  v_fname       VARCHAR2(20);
  v_lname       VARCHAR2(20);

  PROCEDURE add_payment(p_booking NUMBER, p_amount NUMBER, p_type VARCHAR2,
                        p_status VARCHAR2, p_when DATE) IS
    v_m VARCHAR2(12);
    v_x NUMBER := DBMS_RANDOM.VALUE;
  BEGIN
    v_m := CASE WHEN v_x < 0.55 THEN 'MOMO' WHEN v_x < 0.80 THEN 'AIRTEL_MONEY' ELSE 'BANK' END;
    v_pay_id := seq_payment.NEXTVAL;
    INSERT INTO payment (payment_id, booking_id, amount, payment_type, method,
                         transaction_ref, payment_status, paid_at)
    VALUES (v_pay_id, p_booking, ROUND(p_amount, -2), p_type, v_m,
            CASE v_m WHEN 'MOMO' THEN 'MM' WHEN 'AIRTEL_MONEY' THEN 'AM' ELSE 'BK' END
              || TO_CHAR(p_when, 'YYMMDD') || LPAD(v_pay_id, 8, '0'),
            p_status, p_when);
  END;
BEGIN
  DBMS_RANDOM.SEED(29706);

  -- CUSTOMER: 300 made-up customers with Rwandan-style details.
  FOR i IN 1 .. c_customers LOOP
    -- Pick the names in PL/SQL first: a collection method such as .COUNT
    -- cannot be used inside a SQL statement (PLS-00425).
    v_fname := v_first(MOD(i * 7, v_first.COUNT) + 1);
    v_lname := v_last(MOD(i * 11, v_last.COUNT) + 1);
    INSERT INTO customer (full_name, id_number, phone, email, licence_no, registered_at)
    VALUES (v_fname || ' ' || v_lname,
            '1' || TO_CHAR(1975 + MOD(i, 30)) || '8' || LPAD(i, 7, '0') || '0' || LPAD(MOD(i * 13, 100), 2, '0'),
            '+2507' || CASE MOD(i, 4) WHEN 0 THEN '8' WHEN 1 THEN '9' WHEN 2 THEN '2' ELSE '3' END
                    || LPAD(1000000 + i * 37, 7, '0'),
            CASE WHEN MOD(i, 5) = 0 THEN NULL
                 ELSE LOWER(v_fname) || '.customer' || i || '@example.com' END,
            'RW-DL-' || LPAD(i, 6, '0'),
            DATE '2025-06-01' + TRUNC(DBMS_RANDOM.VALUE(0, 210)));
  END LOOP;

  -- BOOKING, PAYMENT and MAINTENANCE: cars that were rented more often in the
  -- real data get more bookings (one booking per 40 real trips), so the
  -- "most rented cars" report follows the real data. Bookings of the same car
  -- never overlap.
  FOR c IN (SELECT car_id, daily_rate, trips_taken FROM car
            WHERE trips_taken >= 40 ORDER BY car_id) LOOP
    v_bookings := FLOOR(c.trips_taken / 40);
    v_pick := DATE '2026-01-05' + TRUNC(DBMS_RANDOM.VALUE(0, 30)) + 9 / 24;
    FOR b IN 1 .. v_bookings LOOP
      EXIT WHEN v_pick > DATE '2026-12-28';
      v_r := DBMS_RANDOM.VALUE;
      IF v_r < 0.2 THEN
        v_unit := 'HOUR'; v_len := TRUNC(DBMS_RANDOM.VALUE(3, 13));
        v_due := v_pick + v_len / 24;
        v_amount := c.daily_rate / 8 * v_len;
      ELSIF v_r < 0.8 THEN
        v_unit := 'DAY'; v_len := TRUNC(DBMS_RANDOM.VALUE(1, 6));
        v_due := v_pick + v_len;
        v_amount := c.daily_rate * v_len;
      ELSE
        v_unit := 'WEEK'; v_len := TRUNC(DBMS_RANDOM.VALUE(1, 3));
        v_due := v_pick + 7 * v_len;
        v_amount := c.daily_rate * 6 * v_len;          -- one free day per week
      END IF;

      v_extra := 0; v_return := NULL;
      IF v_due < c_today THEN
        v_status := CASE WHEN DBMS_RANDOM.VALUE < 0.05 THEN 'CANCELLED' ELSE 'CLOSED' END;
      ELSIF v_pick <= c_today THEN
        v_status := 'ACTIVE';
      ELSE
        v_status := 'RESERVED';
      END IF;

      IF v_status = 'CLOSED' THEN
        IF DBMS_RANDOM.VALUE < 0.10 THEN                -- 10% come back late
          v_len := TRUNC(DBMS_RANDOM.VALUE(1, 25));
          v_return := v_due + v_len / 24;
          v_extra := ROUND(c.daily_rate / 8 * v_len, -2);
        ELSE
          v_return := v_due - TRUNC(DBMS_RANDOM.VALUE(0, 120)) / 1440;
        END IF;
      END IF;

      v_booking_id := seq_booking.NEXTVAL;
      INSERT INTO booking (booking_id, customer_id, car_id, pickup_datetime, due_datetime,
                           actual_return_datetime, rental_unit, total_amount, extra_charges,
                           contract_signed_at, status, created_at)
      VALUES (v_booking_id, TRUNC(DBMS_RANDOM.VALUE(1, c_customers + 1)), c.car_id,
              v_pick, v_due, v_return, v_unit, ROUND(v_amount, -2), v_extra,
              CASE WHEN v_status IN ('CLOSED', 'ACTIVE') THEN v_pick - 30 / 1440 END,
              v_status, v_pick - TRUNC(DBMS_RANDOM.VALUE(1, 15)));

      -- 4% of closed rentals come back damaged: a repair record and a charge.
      IF v_status = 'CLOSED' AND DBMS_RANDOM.VALUE < 0.04 THEN
        v_cost := ROUND(DBMS_RANDOM.VALUE(50000, 500000), -3);
        INSERT INTO maintenance (car_id, booking_id, start_date, end_date, description, cost)
        VALUES (c.car_id, v_booking_id, TRUNC(v_return),
                TRUNC(v_return) + TRUNC(DBMS_RANDOM.VALUE(1, 6)),
                'Damage found at return: body or tyre repair', v_cost);
        UPDATE booking SET extra_charges = extra_charges + v_cost WHERE booking_id = v_booking_id;
        v_extra := v_extra + v_cost;
      END IF;

      -- Payments: a deposit when the booking is made (sometimes a failed try
      -- first), the rental fee at pickup, and any extra charge at return.
      IF v_status = 'CANCELLED' THEN
        add_payment(v_booking_id, v_amount * 0.3, 'DEPOSIT', 'FAILED', v_pick - 1);
      ELSE
        IF DBMS_RANDOM.VALUE < 0.05 THEN
          add_payment(v_booking_id, v_amount * 0.3, 'DEPOSIT', 'FAILED', v_pick - 2);
        END IF;
        add_payment(v_booking_id, v_amount * 0.3, 'DEPOSIT', 'SUCCESS', v_pick - 1);
        IF v_status IN ('CLOSED', 'ACTIVE') THEN
          add_payment(v_booking_id, v_amount * 0.7, 'RENTAL_FEE', 'SUCCESS', v_pick);
        END IF;
        IF v_extra > 0 THEN
          add_payment(v_booking_id, v_extra, 'EXTRA_CHARGE', 'SUCCESS', v_return);
        END IF;
      END IF;

      v_pick := v_due + TRUNC(DBMS_RANDOM.VALUE(1, 11)) + 9 / 24 - (v_due - TRUNC(v_due));
    END LOOP;
  END LOOP;

  -- Routine services (no booking): 40 cars get a check-up.
  FOR c IN (SELECT car_id FROM car WHERE MOD(car_id, 140) = 0) LOOP
    v_pick := DATE '2026-02-01' + TRUNC(DBMS_RANDOM.VALUE(0, 300));
    INSERT INTO maintenance (car_id, booking_id, start_date, end_date, description, cost)
    VALUES (c.car_id, NULL, v_pick, v_pick + 1, 'Routine service: oil, brakes and tyres',
            ROUND(DBMS_RANDOM.VALUE(40000, 120000), -3));
  END LOOP;

  -- Car status today: rented if a booking is active, in maintenance if a
  -- repair is still open, otherwise available.
  UPDATE car SET status = 'RENTED'
  WHERE car_id IN (SELECT car_id FROM booking WHERE status = 'ACTIVE');
  UPDATE car SET status = 'MAINTENANCE'
  WHERE status = 'AVAILABLE'
    AND car_id IN (SELECT car_id FROM maintenance WHERE end_date > c_today);
  COMMIT;
END;
/

-- Rows in every table.
SELECT 'REGION' AS table_name, COUNT(*) AS row_count FROM region
UNION ALL SELECT 'CITY',        COUNT(*) FROM city
UNION ALL SELECT 'CAR_MAKE',    COUNT(*) FROM car_make
UNION ALL SELECT 'CAR_MODEL',   COUNT(*) FROM car_model
UNION ALL SELECT 'CAR_OWNER',   COUNT(*) FROM car_owner
UNION ALL SELECT 'CAR',         COUNT(*) FROM car
UNION ALL SELECT 'CUSTOMER',    COUNT(*) FROM customer
UNION ALL SELECT 'BOOKING',     COUNT(*) FROM booking
UNION ALL SELECT 'PAYMENT',     COUNT(*) FROM payment
UNION ALL SELECT 'MAINTENANCE', COUNT(*) FROM maintenance;
