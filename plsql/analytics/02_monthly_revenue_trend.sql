-- =============================================================================
-- Script      : 02_monthly_revenue_trend.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (window functions)
-- Question    : Is income growing month by month, and how much has come in so far this year?
-- Decision    : Plan cash and marketing: a fall compared with last month (LAG) is a warning sign.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

SELECT month,
       revenue_rwf,
       LAG(revenue_rwf) OVER (ORDER BY month)                       AS previous_month_rwf,
       revenue_rwf - LAG(revenue_rwf) OVER (ORDER BY month)         AS change_rwf,
       SUM(revenue_rwf) OVER (ORDER BY month ROWS UNBOUNDED PRECEDING) AS running_total_rwf
FROM  (SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month, SUM(amount) AS revenue_rwf
       FROM   payment WHERE payment_status = 'SUCCESS'
       GROUP  BY TO_CHAR(paid_at, 'YYYY-MM'))
ORDER BY month;
