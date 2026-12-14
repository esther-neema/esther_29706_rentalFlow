-- =============================================================================
-- Script      : 02_constraints.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Add every PRIMARY KEY, UNIQUE, CHECK and FOREIGN KEY constraint
--               with its own name (no SYS_C... names). Key indexes go to the
--               index tablespace. All constraints are ENABLED and VALIDATED.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200

-- ============================================================ PRIMARY KEYS ===
ALTER TABLE region      ADD CONSTRAINT pk_region      PRIMARY KEY (region_code)    USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE city        ADD CONSTRAINT pk_city        PRIMARY KEY (city_id)        USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car_make    ADD CONSTRAINT pk_car_make    PRIMARY KEY (make_id)        USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car_model   ADD CONSTRAINT pk_car_model   PRIMARY KEY (model_id)       USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car_owner   ADD CONSTRAINT pk_car_owner   PRIMARY KEY (owner_id)       USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE customer    ADD CONSTRAINT pk_customer    PRIMARY KEY (customer_id)    USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car         ADD CONSTRAINT pk_car         PRIMARY KEY (car_id)         USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE booking     ADD CONSTRAINT pk_booking     PRIMARY KEY (booking_id)     USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE payment     ADD CONSTRAINT pk_payment     PRIMARY KEY (payment_id)     USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE maintenance ADD CONSTRAINT pk_maintenance PRIMARY KEY (maintenance_id) USING INDEX TABLESPACE rentalflow_idx;

-- ================================================================== UNIQUE ===
-- The same city name exists in more than one region, so the pair is unique.
ALTER TABLE city      ADD CONSTRAINT uq_city_name_region     UNIQUE (city_name, region_code) USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car_make  ADD CONSTRAINT uq_car_make_make_name   UNIQUE (make_name)              USING INDEX TABLESPACE rentalflow_idx;
-- Two makes can use the same model name, so the pair is unique.
ALTER TABLE car_model ADD CONSTRAINT uq_car_model_make_model UNIQUE (make_id, model_name)    USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE car_owner ADD CONSTRAINT uq_car_owner_owner_code UNIQUE (owner_code)             USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE customer  ADD CONSTRAINT uq_customer_id_number   UNIQUE (id_number)              USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE customer  ADD CONSTRAINT uq_customer_phone       UNIQUE (phone)                  USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE customer  ADD CONSTRAINT uq_customer_licence_no  UNIQUE (licence_no)             USING INDEX TABLESPACE rentalflow_idx;
ALTER TABLE payment   ADD CONSTRAINT uq_payment_transaction_ref UNIQUE (transaction_ref)     USING INDEX TABLESPACE rentalflow_idx;

-- =================================================================== CHECK ===
ALTER TABLE region    ADD CONSTRAINT ck_region_region_code  CHECK (REGEXP_LIKE(region_code,  '^[A-Z]{2}$'));
ALTER TABLE region    ADD CONSTRAINT ck_region_country_code CHECK (REGEXP_LIKE(country_code, '^[A-Z]{2}$'));
ALTER TABLE city      ADD CONSTRAINT ck_city_city_name      CHECK (city_name = TRIM(city_name));
ALTER TABLE car_model ADD CONSTRAINT ck_car_model_vehicle_type
                      CHECK (vehicle_type IN ('CAR', 'SUV', 'MINIVAN', 'TRUCK', 'VAN'));
ALTER TABLE car_owner ADD CONSTRAINT ck_car_owner_owner_code CHECK (REGEXP_LIKE(owner_code, '^OWNER_[0-9]{4}$'));

ALTER TABLE customer  ADD CONSTRAINT ck_customer_id_number  CHECK (REGEXP_LIKE(id_number, '^[0-9]{16}$'));
ALTER TABLE customer  ADD CONSTRAINT ck_customer_phone      CHECK (REGEXP_LIKE(phone, '^\+2507[2389][0-9]{7}$'));
ALTER TABLE customer  ADD CONSTRAINT ck_customer_email      CHECK (email IS NULL OR REGEXP_LIKE(email, '^[^@ ]+@[^@ ]+\.[a-z]{2,}$'));

ALTER TABLE car ADD CONSTRAINT ck_car_model_year   CHECK (model_year BETWEEN 1950 AND 2030);
ALTER TABLE car ADD CONSTRAINT ck_car_fuel_type    CHECK (fuel_type IS NULL OR fuel_type IN ('GASOLINE', 'ELECTRIC', 'HYBRID', 'DIESEL'));
ALTER TABLE car ADD CONSTRAINT ck_car_daily_rate   CHECK (daily_rate > 0);
ALTER TABLE car ADD CONSTRAINT ck_car_latitude     CHECK (latitude  BETWEEN -90  AND 90);
ALTER TABLE car ADD CONSTRAINT ck_car_longitude    CHECK (longitude BETWEEN -180 AND 180);
ALTER TABLE car ADD CONSTRAINT ck_car_rating       CHECK (rating IS NULL OR rating BETWEEN 1 AND 5);
ALTER TABLE car ADD CONSTRAINT ck_car_review_count CHECK (review_count >= 0 AND review_count <= trips_taken);
ALTER TABLE car ADD CONSTRAINT ck_car_trips_taken  CHECK (trips_taken >= 0);
ALTER TABLE car ADD CONSTRAINT ck_car_status       CHECK (status IN ('AVAILABLE', 'RESERVED', 'RENTED', 'MAINTENANCE'));

ALTER TABLE booking ADD CONSTRAINT ck_booking_rental_unit   CHECK (rental_unit IN ('HOUR', 'DAY', 'WEEK'));
ALTER TABLE booking ADD CONSTRAINT ck_booking_due_datetime  CHECK (due_datetime > pickup_datetime);
ALTER TABLE booking ADD CONSTRAINT ck_booking_actual_return CHECK (actual_return_datetime IS NULL OR actual_return_datetime > pickup_datetime);
ALTER TABLE booking ADD CONSTRAINT ck_booking_total_amount  CHECK (total_amount > 0);
ALTER TABLE booking ADD CONSTRAINT ck_booking_extra_charges CHECK (extra_charges >= 0);
ALTER TABLE booking ADD CONSTRAINT ck_booking_status
                    CHECK (status IN ('RESERVED', 'ACTIVE', 'CLOSED', 'CANCELLED', 'ARCHIVED'));

ALTER TABLE payment ADD CONSTRAINT ck_payment_amount         CHECK (amount > 0);
ALTER TABLE payment ADD CONSTRAINT ck_payment_payment_type   CHECK (payment_type IN ('DEPOSIT', 'RENTAL_FEE', 'EXTRA_CHARGE'));
ALTER TABLE payment ADD CONSTRAINT ck_payment_method         CHECK (method IN ('MOMO', 'AIRTEL_MONEY', 'BANK'));
ALTER TABLE payment ADD CONSTRAINT ck_payment_payment_status CHECK (payment_status IN ('SUCCESS', 'FAILED'));

ALTER TABLE maintenance ADD CONSTRAINT ck_maintenance_end_date CHECK (end_date IS NULL OR end_date >= start_date);
ALTER TABLE maintenance ADD CONSTRAINT ck_maintenance_cost     CHECK (cost IS NULL OR cost > 0);

-- ============================================================ FOREIGN KEYS ===
-- NO ACTION (Oracle's default, no clause): a parent that still has children
-- cannot be deleted. Used where history must never be lost.
ALTER TABLE city      ADD CONSTRAINT fk_city_region     FOREIGN KEY (region_code) REFERENCES region (region_code);
ALTER TABLE car_model ADD CONSTRAINT fk_car_model_car_make FOREIGN KEY (make_id)  REFERENCES car_make (make_id);
ALTER TABLE car       ADD CONSTRAINT fk_car_car_model   FOREIGN KEY (model_id)    REFERENCES car_model (model_id);
ALTER TABLE car       ADD CONSTRAINT fk_car_city        FOREIGN KEY (city_id)     REFERENCES city (city_id);
ALTER TABLE booking   ADD CONSTRAINT fk_booking_customer FOREIGN KEY (customer_id) REFERENCES customer (customer_id);
ALTER TABLE booking   ADD CONSTRAINT fk_booking_car     FOREIGN KEY (car_id)      REFERENCES car (car_id);
ALTER TABLE payment   ADD CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id)  REFERENCES booking (booking_id);

-- ON DELETE SET NULL: if an owner leaves, the car stays on record without one.
ALTER TABLE car ADD CONSTRAINT fk_car_car_owner FOREIGN KEY (owner_id)
    REFERENCES car_owner (owner_id) ON DELETE SET NULL;

-- ON DELETE CASCADE: repair records belong to their car and go with it.
ALTER TABLE maintenance ADD CONSTRAINT fk_maintenance_car FOREIGN KEY (car_id)
    REFERENCES car (car_id) ON DELETE CASCADE;

-- ON DELETE SET NULL: the repair stays even if the booking that caused it goes.
ALTER TABLE maintenance ADD CONSTRAINT fk_maintenance_booking FOREIGN KEY (booking_id)
    REFERENCES booking (booking_id) ON DELETE SET NULL;

-- ================================================================== CHECK ===
-- Every constraint with its type, table, status and validation.
COLUMN constraint_name FORMAT A32
COLUMN table_name FORMAT A12
COLUMN type FORMAT A11
SELECT constraint_name,
       DECODE(constraint_type, 'P', 'PRIMARY KEY', 'R', 'FOREIGN KEY',
                               'U', 'UNIQUE', 'C', 'CHECK') AS type,
       table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('REGION', 'CITY', 'CAR_MAKE', 'CAR_MODEL', 'CAR_OWNER',
                      'CUSTOMER', 'CAR', 'BOOKING', 'PAYMENT', 'MAINTENANCE')
ORDER  BY table_name, constraint_type, constraint_name;

-- No system-generated names may remain (expected: no rows).
SELECT constraint_name, table_name FROM user_constraints WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\';
