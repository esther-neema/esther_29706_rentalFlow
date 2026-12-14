-- =============================================================================
-- Script      : 01_create_tables.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Create the sequences and the 10 tables (parents before children)
--               with named NOT NULL constraints and DEFAULT values.
--               Keys, foreign keys, UNIQUE and CHECK rules are added in
--               02_constraints.sql.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- Run order   : 01, 02, 05, 06, 07, 03, 04, then the tests 08, 09, 10
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER
SHOW CON_NAME

-- Sequences give the surrogate keys. (A sequence DEFAULT is used instead of an
-- identity column, because an identity column adds a system-named SYS_C...
-- constraint, and the brief asks for every constraint to have our own name.)
CREATE SEQUENCE seq_city        START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_make        START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_model       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_owner       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_car         START WITH 10001 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_customer    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_booking     START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_payment     START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_maintenance START WITH 1 INCREMENT BY 1 NOCACHE;

-- ---------------------------------------------------------------- parents ---
CREATE TABLE region (
  region_code   VARCHAR2(2)   CONSTRAINT nn_region_region_code  NOT NULL,
  country_code  VARCHAR2(2)   DEFAULT 'US'
                              CONSTRAINT nn_region_country_code NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE city (
  city_id       NUMBER(10)    DEFAULT seq_city.NEXTVAL
                              CONSTRAINT nn_city_city_id     NOT NULL,
  city_name     VARCHAR2(60)  CONSTRAINT nn_city_city_name   NOT NULL,
  region_code   VARCHAR2(2)   CONSTRAINT nn_city_region_code NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE car_make (
  make_id       NUMBER(10)    DEFAULT seq_make.NEXTVAL
                              CONSTRAINT nn_car_make_make_id   NOT NULL,
  make_name     VARCHAR2(40)  CONSTRAINT nn_car_make_make_name NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE car_model (
  model_id      NUMBER(10)    DEFAULT seq_model.NEXTVAL
                              CONSTRAINT nn_car_model_model_id     NOT NULL,
  make_id       NUMBER(10)    CONSTRAINT nn_car_model_make_id      NOT NULL,
  model_name    VARCHAR2(60)  CONSTRAINT nn_car_model_model_name   NOT NULL,
  vehicle_type  VARCHAR2(10)  CONSTRAINT nn_car_model_vehicle_type NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE car_owner (
  owner_id      NUMBER(10)    DEFAULT seq_owner.NEXTVAL
                              CONSTRAINT nn_car_owner_owner_id   NOT NULL,
  owner_code    VARCHAR2(12)  CONSTRAINT nn_car_owner_owner_code NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE customer (
  customer_id   NUMBER(10)    DEFAULT seq_customer.NEXTVAL
                              CONSTRAINT nn_customer_customer_id   NOT NULL,
  full_name     VARCHAR2(100) CONSTRAINT nn_customer_full_name     NOT NULL,
  id_number     VARCHAR2(16)  CONSTRAINT nn_customer_id_number     NOT NULL,
  phone         VARCHAR2(13)  CONSTRAINT nn_customer_phone         NOT NULL,
  email         VARCHAR2(100),
  licence_no    VARCHAR2(20)  CONSTRAINT nn_customer_licence_no    NOT NULL,
  registered_at DATE          DEFAULT SYSDATE
                              CONSTRAINT nn_customer_registered_at NOT NULL
) TABLESPACE rentalflow_data;

-- ------------------------------------------------------------------- CAR ---
CREATE TABLE car (
  car_id        NUMBER(10)    DEFAULT seq_car.NEXTVAL
                              CONSTRAINT nn_car_car_id       NOT NULL,
  model_id      NUMBER(10)    CONSTRAINT nn_car_model_id     NOT NULL,
  owner_id      NUMBER(10),                       -- nullable: ON DELETE SET NULL
  city_id       NUMBER(10)    CONSTRAINT nn_car_city_id      NOT NULL,
  model_year    NUMBER(4)     CONSTRAINT nn_car_model_year   NOT NULL,
  fuel_type     VARCHAR2(10),                     -- 75 raw rows have no fuel
  daily_rate    NUMBER(12,2)  CONSTRAINT nn_car_daily_rate   NOT NULL,
  latitude      NUMBER(5,2)   CONSTRAINT nn_car_latitude     NOT NULL,
  longitude     NUMBER(6,2)   CONSTRAINT nn_car_longitude    NOT NULL,
  rating        NUMBER(3,2),                      -- NULL when no reviews yet
  review_count  NUMBER(6)     DEFAULT 0
                              CONSTRAINT nn_car_review_count NOT NULL,
  trips_taken   NUMBER(6)     DEFAULT 0
                              CONSTRAINT nn_car_trips_taken  NOT NULL,
  status        VARCHAR2(12)  DEFAULT 'AVAILABLE'
                              CONSTRAINT nn_car_status       NOT NULL
) TABLESPACE rentalflow_data;

-- --------------------------------------------------------------- children ---
CREATE TABLE booking (
  booking_id             NUMBER(10)   DEFAULT seq_booking.NEXTVAL
                                      CONSTRAINT nn_booking_booking_id      NOT NULL,
  customer_id            NUMBER(10)   CONSTRAINT nn_booking_customer_id     NOT NULL,
  car_id                 NUMBER(10)   CONSTRAINT nn_booking_car_id          NOT NULL,
  pickup_datetime        DATE         CONSTRAINT nn_booking_pickup_datetime NOT NULL,
  due_datetime           DATE         CONSTRAINT nn_booking_due_datetime    NOT NULL,
  actual_return_datetime DATE,
  rental_unit            VARCHAR2(5)  CONSTRAINT nn_booking_rental_unit     NOT NULL,
  total_amount           NUMBER(12,2) CONSTRAINT nn_booking_total_amount    NOT NULL,
  extra_charges          NUMBER(12,2) DEFAULT 0
                                      CONSTRAINT nn_booking_extra_charges   NOT NULL,
  contract_signed_at     DATE,
  status                 VARCHAR2(10) DEFAULT 'RESERVED'
                                      CONSTRAINT nn_booking_status          NOT NULL,
  created_at             DATE         DEFAULT SYSDATE
                                      CONSTRAINT nn_booking_created_at      NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE payment (
  payment_id      NUMBER(10)   DEFAULT seq_payment.NEXTVAL
                               CONSTRAINT nn_payment_payment_id      NOT NULL,
  booking_id      NUMBER(10)   CONSTRAINT nn_payment_booking_id      NOT NULL,
  amount          NUMBER(12,2) CONSTRAINT nn_payment_amount          NOT NULL,
  payment_type    VARCHAR2(12) CONSTRAINT nn_payment_payment_type    NOT NULL,
  method          VARCHAR2(12) CONSTRAINT nn_payment_method          NOT NULL,
  transaction_ref VARCHAR2(30) CONSTRAINT nn_payment_transaction_ref NOT NULL,
  payment_status  VARCHAR2(7)  DEFAULT 'SUCCESS'
                               CONSTRAINT nn_payment_payment_status  NOT NULL,
  paid_at         DATE         DEFAULT SYSDATE
                               CONSTRAINT nn_payment_paid_at         NOT NULL
) TABLESPACE rentalflow_data;

CREATE TABLE maintenance (
  maintenance_id  NUMBER(10)    DEFAULT seq_maintenance.NEXTVAL
                                CONSTRAINT nn_maintenance_maintenance_id NOT NULL,
  car_id          NUMBER(10)    CONSTRAINT nn_maintenance_car_id         NOT NULL,
  booking_id      NUMBER(10),                     -- nullable: ON DELETE SET NULL
  start_date      DATE          CONSTRAINT nn_maintenance_start_date     NOT NULL,
  end_date        DATE,
  description     VARCHAR2(200) CONSTRAINT nn_maintenance_description    NOT NULL,
  cost            NUMBER(12,2)
) TABLESPACE rentalflow_data;

-- Check: 10 tables in the data tablespace.
COLUMN table_name FORMAT A15
COLUMN tablespace_name FORMAT A20
SELECT table_name, tablespace_name FROM user_tables ORDER BY table_name;
