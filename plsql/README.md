# Phase V: PL/SQL Design (RentalFlow)

Esther Neema, 29706, Monday Group I. PDB `mon_29706_esther_rentalflow_db`, user `esther_admin`.

## Objects (run in this order)

| # | Object | Type | What it does |
|---|---|---|---|
| 01 | `rf_constants` | Package (spec only) | All values that may change: prices rules, limits, error codes |
| 02 | `fn_calc_rental_price` | Function | Price of a rental for HOUR, DAY or WEEK |
| 03 | `fn_is_car_available` | Function | Is a car free between two times? (Y or N) |
| 04 | `fn_customer_balance` | Function | How much is still unpaid on a booking |
| 05 | `prc_make_booking` | Procedure | Save a new booking after all checks |
| 06 | `prc_record_payment` | Procedure | Save a MoMo, Airtel Money or bank payment |
| 07 | `prc_hand_over_car` | Procedure | Pickup: booking ACTIVE, car RENTED |
| 08 | `prc_return_car` | Procedure | Return: late fee, damage, booking CLOSED |
| 09 | `prc_cancel_booking` | Procedure | Cancel a booking that has not started |
| 10 | `rentalflow_pkg` | Package | Booking with deposit in one transaction, loyalty discount, bulk archiving |

Tests: [tests/](../tests/). Window functions: [analytics/](analytics/).

## Design questions

**1. Which business problem does each subprogram solve, and why in the database?**
- **Each subprogram:**
  - `fn_calc_rental_price` gives the same price everywhere.
  - `fn_is_car_available` stops double bookings.
  - `fn_customer_balance` shows what a customer still owes.
  - The procedures follow the Phase I process: book, pay, hand over, return, cancel.
  - The package joins booking and deposit into one safe step, rewards loyal customers, and archives old bookings in bulk.
- **Why in the database:** the rules then work the same for every program that uses the data (desk app, reports, scripts), and nobody can skip a check by using another tool.

**2. What if a column's type or size changes?**
Every parameter and variable is declared with `%TYPE` (for example `p_car_id car.car_id%TYPE`), so it follows the column automatically. After a change, the objects are recompiled and keep working.

**3. Which values may change, and how are they kept out of the code?**
The hour price share (1/8 of a day), the paid days per week (6), the deposit share (30%), the late grace time (30 minutes), the limits (12 hours, 30 days, 8 weeks), the loyalty rule (3 rentals, 5%), the archive age (6 months) and all error codes are constants in one place: the `rf_constants` package. A change is made there once.

**4. Which errors can happen, and what does the user see?**
Each subprogram turns Oracle errors into a clear message with `RAISE_APPLICATION_ERROR`:

| Code | Message the user sees | Raised when |
|---|---|---|
| -20001 | Customer ... does not exist | NO_DATA_FOUND on CUSTOMER |
| -20002 | Car ... does not exist | NO_DATA_FOUND on CAR |
| -20003 | Car ... is not available at that time | overlapping booking or open repair |
| -20004 | Rental unit or quantity is not valid | unit not HOUR/DAY/WEEK, quantity out of range |
| -20005 | Booking ... does not exist | NO_DATA_FOUND on BOOKING |
| -20006 | Booking is ... so this action is not allowed | wrong status for the action |
| -20007 | Payment amount is not valid | amount not above zero, or more than the balance |
| -20008 | Transaction reference ... was already recorded | DUP_VAL_ON_INDEX (ORA-00001) |
| -20009 | Payment type, method or status is not valid | ORA-02290 check constraint |
| -20010 | The dates are not valid | end before start, or pickup in the past |
| -20099 | Unexpected error: ... | any other error (WHEN OTHERS, with the Oracle text) |

**5. Where does COMMIT happen?**
- **The 5 procedures do not commit.** They set a SAVEPOINT and roll back to it if they fail, so a failed call leaves no half-change. The program that calls them commits, so it can join several steps into one unit (for example a booking and its deposit).
- **`rentalflow_pkg.book_with_deposit` commits:** it is the complete business task. If any step fails, it rolls back everything.
- **`archive_old_bookings` commits:** it is a batch job that runs alone.

**6. What does each window function tell the business?** (see [analytics/](analytics/))
- **RANK of models per body type:** which models to buy more of.
- **Monthly revenue with LAG and a running total:** whether income grows, and the total so far this year.
- **LEAD between bookings of a car:** idle days. Cars that wait long between rentals can get a lower price or move to another city.
- **NTILE of customers by spending:** the top 25% of customers, for loyalty offers.

**7. How is it proven that everything compiled?**
[tests/01_check_compile.sql](../tests/01_check_compile.sql) lists every object with `STATUS` from `USER_OBJECTS` (all VALID) and shows `USER_ERRORS` (no rows).

**8. Naming convention**
- **Prefixes:**
  - `prc_` for procedures and `fn_` for functions.
  - `_pkg` at the end of package names (`rf_constants` holds the constants).
  - `c_` for cursors and constants, and `e_` for exceptions.
  - `p_` for parameters, `v_` for local variables, and `sp_` for savepoints.
- **Why it matters:** a name shows at once what something is and where it comes from, so `p_car_id` (input) is never confused with `v_car_id` (local) or the column `car_id`.

## Explicit cursor and bulk processing

`rentalflow_pkg.archive_old_bookings` must handle many rows: every CLOSED booking older than 6 months becomes ARCHIVED. It uses an explicit cursor with `BULK COLLECT ... LIMIT 500` and `FORALL`, so Oracle moves 500 rows per trip between PL/SQL and SQL instead of one. This is faster when there are hundreds or thousands of rows. Row by row is only better for a few rows that each need different logic.

## Package: public and hidden parts

- **Public:** `book_with_deposit`, `apply_loyalty_discount` and `archive_old_bookings`.
- **Hidden (only in the body):** `closed_rentals` (counts a customer's closed rentals) and `check_customer`. Other users cannot call them directly. They are helpers that may change without affecting callers.
