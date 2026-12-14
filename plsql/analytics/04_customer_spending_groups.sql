-- =============================================================================
-- Script      : 04_customer_spending_groups.sql
-- Name        : Esther Neema
-- Student ID  : 29706
-- Group       : Monday Group I
-- Project     : RentalFlow (Car Rental Management System)
-- Phase       : V - PL/SQL Development (window functions)
-- Question    : Which customers are in the top 25% by spending, and what share of income do they bring?
-- Decision    : Send loyalty offers to group 1, the customers who bring the most money.
-- Run as      : esther_admin in mon_29706_esther_rentalflow_db
-- =============================================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 60
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') AS run_at FROM dual;

SELECT spend_group,
       COUNT(*)                 AS customers,
       MIN(spent_rwf)           AS from_rwf,
       MAX(spent_rwf)           AS to_rwf,
       SUM(spent_rwf)           AS group_total_rwf,
       ROUND(100 * SUM(spent_rwf) / SUM(SUM(spent_rwf)) OVER (), 1) AS share_pct
FROM  (SELECT customer_id, SUM(amount) AS spent_rwf,
              NTILE(4) OVER (ORDER BY SUM(amount) DESC) AS spend_group
       FROM   payment p JOIN booking b ON b.booking_id = p.booking_id
       WHERE  p.payment_status = 'SUCCESS'
       GROUP  BY customer_id)
GROUP BY spend_group
ORDER BY spend_group;
