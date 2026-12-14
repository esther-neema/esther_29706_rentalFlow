-- =============================================================================
-- Script      : 02_audit_pkg.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Audit package: writes every attempt to AUDIT_LOG in an AUTONOMOUS transaction (so a denied attempt is saved even when the change is cancelled), and holds a test date so weekend and holiday behaviour can be tested on a weekday.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


CREATE OR REPLACE PACKAGE audit_pkg AS
  -- Test date for this session only (NULL = use the real date).
  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
  FUNCTION  rule_date RETURN DATE;
  PROCEDURE log_attempt (p_table IN audit_log.table_name%TYPE,
                         p_operation IN audit_log.operation%TYPE,
                         p_result IN audit_log.result%TYPE,
                         p_rows IN audit_log.rows_changed%TYPE,
                         p_message IN audit_log.message%TYPE);
END audit_pkg;
/
SHOW ERRORS PACKAGE audit_pkg

CREATE OR REPLACE PACKAGE BODY audit_pkg AS
  g_test_date DATE;                       -- hidden: only changed through set_test_date

  PROCEDURE set_test_date (p_date IN DATE) IS
  BEGIN g_test_date := p_date; END;

  PROCEDURE clear_test_date IS
  BEGIN g_test_date := NULL; END;

  FUNCTION rule_date RETURN DATE IS
  BEGIN RETURN NVL(g_test_date, SYSDATE); END;

  PROCEDURE log_attempt (p_table IN audit_log.table_name%TYPE,
                         p_operation IN audit_log.operation%TYPE,
                         p_result IN audit_log.result%TYPE,
                         p_rows IN audit_log.rows_changed%TYPE,
                         p_message IN audit_log.message%TYPE) IS
    PRAGMA AUTONOMOUS_TRANSACTION;        -- saved even if the main change rolls back
  BEGIN
    INSERT INTO audit_log (db_user, os_user, rule_date, table_name, operation,
                           result, rows_changed, message)
    VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), SYS_CONTEXT('USERENV', 'OS_USER'),
            rule_date, p_table, p_operation, p_result, p_rows, SUBSTR(p_message, 1, 200));
    COMMIT;
  END log_attempt;
END audit_pkg;
/
SHOW ERRORS PACKAGE BODY audit_pkg
