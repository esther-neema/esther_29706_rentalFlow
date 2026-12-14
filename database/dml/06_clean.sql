-- =============================================================================
-- Script      : 06_clean.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Clean the staging data step by step and record how many rows
--               each step changed in CLEANING_LOG. The raw file itself is
--               never changed (it is still readable through ext_car_rental).
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON

-- The raw file uses "." for decimals (4.92), whatever the Windows settings are.
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- Log of the cleaning steps (step, what it did, how many rows it changed).
CREATE TABLE cleaning_log (
  step_no      NUMBER(2),
  step_name    VARCHAR2(80),
  rows_changed NUMBER(6),
  logged_at    DATE DEFAULT SYSDATE
) TABLESPACE rentalflow_data;

-- Step 1: remove spaces and Windows line-break characters (CHR(13)) at the
-- start and end of every text value (for example "Denver " -> "Denver").
DECLARE n NUMBER;
BEGIN
  UPDATE stg_car_rental SET
    fuel_type          = TRIM(REPLACE(fuel_type, CHR(13))),
    rating             = TRIM(REPLACE(rating, CHR(13))),
    renter_trips_taken = TRIM(REPLACE(renter_trips_taken, CHR(13))),
    review_count       = TRIM(REPLACE(review_count, CHR(13))),
    location_city      = TRIM(REPLACE(location_city, CHR(13))),
    location_country   = TRIM(REPLACE(location_country, CHR(13))),
    location_latitude  = TRIM(REPLACE(location_latitude, CHR(13))),
    location_longitude = TRIM(REPLACE(location_longitude, CHR(13))),
    location_state     = TRIM(REPLACE(location_state, CHR(13))),
    owner_id           = TRIM(REPLACE(owner_id, CHR(13))),
    rate_daily         = TRIM(REPLACE(rate_daily, CHR(13))),
    vehicle_make       = TRIM(REPLACE(vehicle_make, CHR(13))),
    vehicle_model      = TRIM(REPLACE(vehicle_model, CHR(13))),
    vehicle_type       = TRIM(REPLACE(vehicle_type, CHR(13))),
    vehicle_year       = TRIM(REPLACE(vehicle_year, CHR(13)))
  WHERE location_city <> TRIM(location_city)
     OR vehicle_make  <> TRIM(vehicle_make)
     OR vehicle_model <> TRIM(vehicle_model)
     OR INSTR(vehicle_year, CHR(13)) > 0
     OR fuel_type <> TRIM(fuel_type);
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (1, 'Trim spaces and line-break characters', n);
END;
/

-- Step 2: one letter case for codes (vehicle type "suv" -> "SUV").
DECLARE n NUMBER;
BEGIN
  UPDATE stg_car_rental SET
    vehicle_type     = UPPER(vehicle_type),
    fuel_type        = UPPER(fuel_type),
    location_state   = UPPER(location_state),
    location_country = UPPER(location_country)
  WHERE vehicle_type <> UPPER(vehicle_type)
     OR fuel_type <> UPPER(fuel_type)
     OR location_state <> UPPER(location_state);
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (2, 'Upper-case vehicle type, fuel and region codes', n);
END;
/

-- Step 3: merge make spellings ("Mercedes-benz" -> "Mercedes-Benz").
-- Two spellings are the same make when they match after removing spaces and
-- punctuation and ignoring case. The most used spelling wins.
DECLARE n NUMBER;
BEGIN
  MERGE INTO stg_car_rental s
  USING (
    SELECT s2.ROWID AS rid, c.best
    FROM   stg_car_rental s2
    JOIN  (SELECT mkey, best FROM (
             SELECT UPPER(REGEXP_REPLACE(vehicle_make, '[^[:alnum:]]')) AS mkey,
                    vehicle_make AS best,
                    ROW_NUMBER() OVER (PARTITION BY UPPER(REGEXP_REPLACE(vehicle_make, '[^[:alnum:]]'))
                                       ORDER BY COUNT(*) DESC, vehicle_make) AS rn
             FROM   stg_car_rental
             GROUP  BY vehicle_make)
           WHERE rn = 1) c
      ON  UPPER(REGEXP_REPLACE(s2.vehicle_make, '[^[:alnum:]]')) = c.mkey
    WHERE  s2.vehicle_make <> c.best
  ) x
  ON (s.ROWID = x.rid)
  WHEN MATCHED THEN UPDATE SET s.vehicle_make = x.best;
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (3, 'Merge make spelling variants', n);
END;
/

-- Step 4: merge model spellings inside the same make ("3-Series" -> "3 Series").
DECLARE n NUMBER;
BEGIN
  MERGE INTO stg_car_rental s
  USING (
    SELECT s2.ROWID AS rid, c.best
    FROM   stg_car_rental s2
    JOIN  (SELECT vehicle_make, mkey, best FROM (
             SELECT vehicle_make,
                    UPPER(REGEXP_REPLACE(vehicle_model, '[^[:alnum:]]')) AS mkey,
                    vehicle_model AS best,
                    ROW_NUMBER() OVER (PARTITION BY vehicle_make,
                                         UPPER(REGEXP_REPLACE(vehicle_model, '[^[:alnum:]]'))
                                       ORDER BY COUNT(*) DESC, vehicle_model) AS rn
             FROM   stg_car_rental
             GROUP  BY vehicle_make, vehicle_model)
           WHERE rn = 1) c
      ON  s2.vehicle_make = c.vehicle_make
      AND UPPER(REGEXP_REPLACE(s2.vehicle_model, '[^[:alnum:]]')) = c.mkey
    WHERE  s2.vehicle_model <> c.best
  ) x
  ON (s.ROWID = x.rid)
  WHEN MATCHED THEN UPDATE SET s.vehicle_model = x.best;
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (4, 'Merge model spelling variants', n);
END;
/

-- Step 5: merge city spellings inside the same region ("denver" -> "Denver").
DECLARE n NUMBER;
BEGIN
  MERGE INTO stg_car_rental s
  USING (
    SELECT s2.ROWID AS rid, c.best
    FROM   stg_car_rental s2
    JOIN  (SELECT location_state, ckey, best FROM (
             SELECT location_state,
                    UPPER(REGEXP_REPLACE(location_city, '[^[:alnum:]]')) AS ckey,
                    location_city AS best,
                    ROW_NUMBER() OVER (PARTITION BY location_state,
                                         UPPER(REGEXP_REPLACE(location_city, '[^[:alnum:]]'))
                                       ORDER BY COUNT(*) DESC, location_city) AS rn
             FROM   stg_car_rental
             GROUP  BY location_state, location_city)
           WHERE rn = 1) c
      ON  s2.location_state = c.location_state
      AND UPPER(REGEXP_REPLACE(s2.location_city, '[^[:alnum:]]')) = c.ckey
    WHERE  s2.location_city <> c.best
  ) x
  ON (s.ROWID = x.rid)
  WHEN MATCHED THEN UPDATE SET s.location_city = x.best;
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (5, 'Merge city spelling variants', n);
END;
/

-- Step 6: a model has one body type. For models with two types, keep the
-- type used most often (6 models, for example Subaru Outback -> SUV).
DECLARE n NUMBER;
BEGIN
  MERGE INTO stg_car_rental s
  USING (
    SELECT s2.ROWID AS rid, c.best
    FROM   stg_car_rental s2
    JOIN  (SELECT vehicle_make, vehicle_model, best FROM (
             SELECT vehicle_make, vehicle_model, vehicle_type AS best,
                    ROW_NUMBER() OVER (PARTITION BY vehicle_make, vehicle_model
                                       ORDER BY COUNT(*) DESC, vehicle_type) AS rn
             FROM   stg_car_rental
             GROUP  BY vehicle_make, vehicle_model, vehicle_type)
           WHERE rn = 1) c
      ON  s2.vehicle_make = c.vehicle_make AND s2.vehicle_model = c.vehicle_model
    WHERE  s2.vehicle_type <> c.best
  ) x
  ON (s.ROWID = x.rid)
  WHEN MATCHED THEN UPDATE SET s.vehicle_type = x.best;
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (6, 'One body type per model', n);
END;
/

-- Step 7: a car cannot have more reviews than trips (2 rows).
DECLARE n NUMBER;
BEGIN
  UPDATE stg_car_rental
  SET    review_count = renter_trips_taken
  WHERE  TO_NUMBER(review_count) > TO_NUMBER(renter_trips_taken);
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (7, 'Reviews set equal to trips when higher', n);
END;
/

-- Step 8: check that every number can be converted from text (expected 0).
DECLARE n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n
  FROM   stg_car_rental
  WHERE  VALIDATE_CONVERSION(rating             AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(renter_trips_taken AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(review_count       AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(location_latitude  AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(location_longitude AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(rate_daily         AS NUMBER) = 0
     OR  VALIDATE_CONVERSION(vehicle_year       AS NUMBER) = 0;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (8, 'Rows with text that is not a number (not changed)', n);
END;
/

-- Step 9: remove exact duplicate rows (same values in every column),
-- keeping the first one.
DECLARE n NUMBER;
BEGIN
  DELETE FROM stg_car_rental
  WHERE ROWID IN (
    SELECT rid FROM (
      SELECT ROWID AS rid,
             ROW_NUMBER() OVER (
               PARTITION BY fuel_type, rating, renter_trips_taken, review_count,
                            location_city, location_country, location_latitude,
                            location_longitude, location_state, owner_id, rate_daily,
                            vehicle_make, vehicle_model, vehicle_type, vehicle_year
               ORDER BY raw_row_no) AS rn
      FROM stg_car_rental)
    WHERE rn > 1);
  n := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_name, rows_changed)
  VALUES (9, 'Exact duplicate rows removed', n);
END;
/

COMMIT;

-- Result: rows changed by each cleaning step.
COLUMN step_name FORMAT A55
SELECT step_no, step_name, rows_changed FROM cleaning_log ORDER BY step_no;

-- After cleaning: distinct makes, models, cities and body types.
SELECT COUNT(DISTINCT vehicle_make)                        AS makes,
       COUNT(DISTINCT vehicle_make || '|' || vehicle_model) AS models,
       COUNT(DISTINCT location_city || '|' || location_state) AS cities,
       COUNT(DISTINCT vehicle_type)                        AS body_types,
       COUNT(*)                                            AS rows_left
FROM   stg_car_rental;
