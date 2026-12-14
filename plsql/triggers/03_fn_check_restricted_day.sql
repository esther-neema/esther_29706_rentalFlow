-- =============================================================================
-- Script      : 03_fn_check_restricted_day.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : VI - Advanced Programming and Auditing
-- Purpose     : Returns NULL when changes are allowed, or the reason when they are not: a weekday (Monday to Friday) or a public holiday stored in HOLIDAYS.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
COLUMN pdb_name FORMAT A32
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, USER AS connected_user,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI Dy') AS run_at FROM dual;


CREATE OR REPLACE FUNCTION fn_check_restricted_day (
  p_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
  v_day     DATE := TRUNC(NVL(p_date, audit_pkg.rule_date));
  v_holiday holidays.holiday_name%TYPE;
BEGIN
  -- Holiday first, so a holiday on a weekend is still blocked.
  BEGIN
    SELECT holiday_name INTO v_holiday FROM holidays WHERE holiday_date = v_day;
    RETURN 'it is a public holiday (' || v_holiday || ', ' || TO_CHAR(v_day, 'DD Mon YYYY') || ')';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
  END;
  -- Weekday check that does not depend on the language setting (Monday = 1).
  IF TRUNC(v_day) - TRUNC(v_day, 'IW') < 5 THEN
    RETURN 'it is a weekday (' || TO_CHAR(v_day, 'fmDay DD Mon YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') || ')';
  END IF;
  RETURN NULL;
END fn_check_restricted_day;
/
SHOW ERRORS FUNCTION fn_check_restricted_day

-- Upcoming month's holidays (planning view): ADD_MONTHS moves December to
-- January of the next year, and TRUNC(...,'MM') / LAST_DAY give the month limits.
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date, holiday_name, TO_CHAR(holiday_date, 'fmDay', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday
FROM   holidays
WHERE  holiday_date BETWEEN TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM')
                        AND LAST_DAY(ADD_MONTHS(SYSDATE, 1));

SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;
