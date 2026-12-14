-- =============================================================================
-- Script      : 05_staging_load.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : IV - Tables, Data Loading and Validation
-- Purpose     : Load the raw CSV (data/raw/CarRentalData.csv) into a staging
--               table through an EXTERNAL TABLE. Every staging column is text,
--               so no row is rejected during the load.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200

-- Folder that holds CarRentalData.csv on the database computer.
-- Change this path if the project is somewhere else.
-- The Oracle service cannot read the user's Documents folder (KUP-04040),
-- so a copy of data\raw\CarRentalData.csv is kept in a folder Oracle can read.
DEFINE raw_dir = 'C:\oracle\rentalflow_raw'

-- 1. A directory object lets Oracle read files in that folder.
CREATE OR REPLACE DIRECTORY rentalflow_raw_dir AS '&raw_dir';

-- 2. External table: Oracle reads the CSV file as if it were a table.
--    All 15 columns are VARCHAR2, the header line is skipped, and an empty
--    field becomes NULL.
CREATE TABLE ext_car_rental (
  fuel_type          VARCHAR2(100),
  rating             VARCHAR2(100),
  renter_trips_taken VARCHAR2(100),
  review_count       VARCHAR2(100),
  location_city      VARCHAR2(100),
  location_country   VARCHAR2(100),
  location_latitude  VARCHAR2(100),
  location_longitude VARCHAR2(100),
  location_state     VARCHAR2(100),
  owner_id           VARCHAR2(100),
  rate_daily         VARCHAR2(100),
  vehicle_make       VARCHAR2(100),
  vehicle_model      VARCHAR2(100),
  vehicle_type       VARCHAR2(100),
  vehicle_year       VARCHAR2(100)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY rentalflow_raw_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    SKIP 1
    NOBADFILE NODISCARDFILE NOLOGFILE
    FIELDS TERMINATED BY ','
    MISSING FIELD VALUES ARE NULL
    ( fuel_type CHAR(100), rating CHAR(100), renter_trips_taken CHAR(100),
      review_count CHAR(100), location_city CHAR(100), location_country CHAR(100),
      location_latitude CHAR(100), location_longitude CHAR(100),
      location_state CHAR(100), owner_id CHAR(100), rate_daily CHAR(100),
      vehicle_make CHAR(100), vehicle_model CHAR(100), vehicle_type CHAR(100),
      vehicle_year CHAR(100) )
  )
  LOCATION ('CarRentalData.csv')
)
REJECT LIMIT UNLIMITED;

-- 3. Staging table: a normal table holding the same text, plus raw_row_no,
--    the record number in the raw file (record 1 = line 2 of the file).
CREATE TABLE stg_car_rental (
  raw_row_no         NUMBER(6),
  fuel_type          VARCHAR2(100),
  rating             VARCHAR2(100),
  renter_trips_taken VARCHAR2(100),
  review_count       VARCHAR2(100),
  location_city      VARCHAR2(100),
  location_country   VARCHAR2(100),
  location_latitude  VARCHAR2(100),
  location_longitude VARCHAR2(100),
  location_state     VARCHAR2(100),
  owner_id           VARCHAR2(100),
  rate_daily         VARCHAR2(100),
  vehicle_make       VARCHAR2(100),
  vehicle_model      VARCHAR2(100),
  vehicle_type       VARCHAR2(100),
  vehicle_year       VARCHAR2(100)
) TABLESPACE rentalflow_data;

-- The file is read in order (no parallel read), so ROWNUM = record number.
INSERT /*+ NO_PARALLEL */ INTO stg_car_rental
SELECT ROWNUM, e.* FROM ext_car_rental e;
COMMIT;

-- 4. Check: 5,851 rows expected, and none rejected.
SELECT COUNT(*) AS rows_in_staging FROM stg_car_rental;
SELECT COUNT(*) AS rows_in_file    FROM ext_car_rental;

-- First 3 rows exactly as loaded.
COLUMN location_city FORMAT A15
COLUMN vehicle_make FORMAT A12
COLUMN vehicle_model FORMAT A12
SELECT raw_row_no, fuel_type, rating, location_city, location_state,
       owner_id, rate_daily, vehicle_make, vehicle_model, vehicle_year
FROM   stg_car_rental
WHERE  raw_row_no <= 3
ORDER  BY raw_row_no;
