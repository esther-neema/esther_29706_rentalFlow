-- =============================================================================
-- Script      : 01_holidays_and_audit.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : HOLIDAYS table (Rwanda public holidays) and AUDIT_LOG table that records every attempt.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


CREATE TABLE holidays (
  holiday_date DATE          CONSTRAINT nn_holidays_holiday_date NOT NULL,
  holiday_name VARCHAR2(60)  CONSTRAINT nn_holidays_holiday_name NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_date) USING INDEX TABLESPACE rentalflow_idx,
  CONSTRAINT ck_holidays_holiday_date CHECK (holiday_date = TRUNC(holiday_date))
) TABLESPACE rentalflow_data;

-- Rwanda public holidays (fixed dates and Easter) for 2026 and 2027.
INSERT INTO holidays VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays VALUES (DATE '2027-01-02', 'Day after New Year');
INSERT INTO holidays VALUES (DATE '2027-02-01', 'National Heroes'' Day');
INSERT INTO holidays VALUES (DATE '2027-03-26', 'Good Friday');
INSERT INTO holidays VALUES (DATE '2027-03-29', 'Easter Monday');
INSERT INTO holidays VALUES (DATE '2027-04-07', 'Genocide against the Tutsi Memorial Day');
INSERT INTO holidays VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO holidays VALUES (DATE '2027-08-06', 'Umuganura Day');
INSERT INTO holidays VALUES (DATE '2027-08-15', 'Assumption Day');
INSERT INTO holidays VALUES (DATE '2027-12-25', 'Christmas Day');
INSERT INTO holidays VALUES (DATE '2027-12-26', 'Boxing Day');
COMMIT;

CREATE SEQUENCE seq_audit_log START WITH 1 INCREMENT BY 1 NOCACHE;

CREATE TABLE audit_log (
  audit_id     NUMBER(12)     DEFAULT seq_audit_log.NEXTVAL
                              CONSTRAINT nn_audit_log_audit_id NOT NULL,
  db_user      VARCHAR2(128)  CONSTRAINT nn_audit_log_db_user NOT NULL,
  os_user      VARCHAR2(128),
  action_time  TIMESTAMP      DEFAULT SYSTIMESTAMP
                              CONSTRAINT nn_audit_log_action_time NOT NULL,
  rule_date    DATE,          -- the date the rule was checked for (real or test)
  table_name   VARCHAR2(30)   CONSTRAINT nn_audit_log_table_name NOT NULL,
  operation    VARCHAR2(6)    CONSTRAINT nn_audit_log_operation NOT NULL,
  result       VARCHAR2(7)    CONSTRAINT nn_audit_log_result NOT NULL,
  rows_changed NUMBER(8),
  message      VARCHAR2(200),
  CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE rentalflow_idx,
  CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
  CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED', 'DENIED'))
) TABLESPACE rentalflow_data;

CREATE INDEX idx_audit_log_user_time ON audit_log (db_user, action_time) TABLESPACE rentalflow_idx;

SELECT * FROM holidays ORDER BY holiday_date;
