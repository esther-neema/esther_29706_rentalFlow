# Phase V Test Results

Run on 2026-12-10 in `mon_29706_esther_rentalflow_db` as `esther_admin`, with [02_test_plsql.sql](02_test_plsql.sql). The rows below are copied from the TEST_LOG table. Screenshots: [T01-T19](../screenshots/phase5/03_test_log_T01_T19.png), [T20-T38 and summary](../screenshots/phase5/04_test_log_T20_T38_summary.png).

The test car was car 1 (daily rate 199,500 RWF) and the second car was car 2.

| ID | Object | Case | Kind | Expected | Actual | Result |
|----|--------|------|------|----------|--------|--------|
| T01 | fn_calc_rental_price | 3 days | normal | 598500 | 598500 | PASS |
| T02 | fn_calc_rental_price | 12 hours (upper limit) | edge | 299300 | 299300 | PASS |
| T03 | fn_calc_rental_price | 1 week = 6 paid days | normal | 1197000 | 1197000 | PASS |
| T04 | fn_calc_rental_price | 13 hours (over the limit) | edge | ORA-20004 | ORA-20004 | PASS |
| T05 | fn_calc_rental_price | unit MONTH | invalid | ORA-20004 | ORA-20004 | PASS |
| T06 | fn_calc_rental_price | quantity 0 | invalid | ORA-20004 | ORA-20004 | PASS |
| T07 | fn_calc_rental_price | car 0 does not exist | invalid | ORA-20002 | ORA-20002 | PASS |
| T08 | fn_is_car_available | free car | normal | Y | Y | PASS |
| T09 | fn_is_car_available | end before start | invalid | ORA-20010 | ORA-20010 | PASS |
| T10 | prc_make_booking | 2-day booking saved as RESERVED | normal | RESERVED | RESERVED | PASS |
| T11 | fn_is_car_available | same car, overlapping time | normal | N | N | PASS |
| T12 | fn_is_car_available | starts exactly when the booking ends | edge | Y | Y | PASS |
| T13 | prc_make_booking | double booking of the same car | invalid | ORA-20003 | ORA-20003 | PASS |
| T14 | prc_make_booking | customer 999999 does not exist | invalid | ORA-20001 | ORA-20001 | PASS |
| T15 | prc_make_booking | pickup in the past | invalid | ORA-20010 | ORA-20010 | PASS |
| T16 | fn_customer_balance | new booking, nothing paid | normal | 399000 | 399000 | PASS |
| T17 | prc_record_payment | MoMo deposit of 1,000 RWF | normal | 398000 | 398000 | PASS |
| T18 | prc_record_payment | same transaction reference again | invalid | ORA-20008 | ORA-20008 | PASS |
| T19 | prc_record_payment | amount 0 | invalid | ORA-20007 | ORA-20007 | PASS |
| T20 | prc_record_payment | more than the balance | edge | ORA-20007 | ORA-20007 | PASS |
| T21 | prc_record_payment | method CASH is not allowed | invalid | ORA-20009 | ORA-20009 | PASS |
| T22 | fn_customer_balance | booking 0 does not exist | invalid | ORA-20005 | ORA-20005 | PASS |
| T23 | prc_hand_over_car | pickup: booking and car status | normal | ACTIVE/RENTED | ACTIVE/RENTED | PASS |
| T24 | prc_hand_over_car | hand over the same booking twice | invalid | ORA-20006 | ORA-20006 | PASS |
| T25 | prc_return_car | return before pickup | invalid | ORA-20010 | ORA-20010 | PASS |
| T26 | prc_return_car | 3 hours late + 100,000 damage = extra charges | normal | 174800 | 174800 | PASS |
| T27 | prc_return_car | booking closed, car in repair, 1 repair row | normal | CLOSED/MAINTENANCE/1 | CLOSED/MAINTENANCE/1 | PASS |
| T28 | prc_return_car | OUT amount due = balance | normal | 572800 | 572800 | PASS |
| T29 | prc_cancel_booking | cancel a reserved booking | normal | CANCELLED | CANCELLED | PASS |
| T30 | prc_cancel_booking | cancel a closed booking | invalid | ORA-20006 | ORA-20006 | PASS |
| T31 | transaction | procedures do not commit: rollback removes test rows | normal | 0 | 0 | PASS |
| T32 | rentalflow_pkg | loyal customer gets 5% off (IN OUT) | normal | 95000 | 95000 | PASS |
| T33 | rentalflow_pkg | new customer: no discount | edge | 100000 | 100000 | PASS |
| T34 | rentalflow_pkg | book_with_deposit saves booking + deposit | normal | 1 | 1 | PASS |
| T35 | rentalflow_pkg | deposit fails part-way: error | invalid | ORA-20008 | ORA-20008 | PASS |
| T36 | rentalflow_pkg | deposit fails part-way: bookings unchanged | normal | 2893 | 2893 | PASS |
| T37 | rentalflow_pkg | archive_old_bookings count | normal | 1618 | 1618 | PASS |
| T38 | rentalflow_pkg | archive date in the future | invalid | ORA-20010 | ORA-20010 | PASS |

**Total: 38 tests, 38 PASS, 0 FAIL** (17 normal, 5 edge, 16 invalid).

## How the rollback tests prove the data is safe

- **T31:** tests T10 to T30 made two bookings, a payment, a repair row and car status changes, but none of the 5 procedures commits. One `ROLLBACK` removed all of it: 0 test bookings were left.
- **T35 and T36:** `book_with_deposit` saved a booking and then failed on the deposit (the same MoMo reference as T34, so ORA-20008). The package rolled back the whole unit: the booking count was 2,893 before and after, so no half-saved booking was kept.
- Each procedure also rolls back to its own SAVEPOINT when it fails, so a failed call never leaves part of its work behind.

## Data after the run

The script deletes its committed test rows and turns the archived bookings back to CLOSED. Checked after the run: BOOKING 2,892, PAYMENT 6,130, CUSTOMER 300, MAINTENANCE 147, 0 ARCHIVED bookings, all 5,847 cars AVAILABLE. These are the same numbers as before the run.
