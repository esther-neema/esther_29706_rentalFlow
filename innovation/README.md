# RentalFlow Innovation: User Interface (Streamlit)

**Student:** Esther Neema (29706), Monday Group I
**Project:** RentalFlow (Car Rental Management System)
**PDB:** `mon_29706_esther_rentalflow_db`

## 1. What it does

This app lets the rental desk and the owner work with the database without writing SQL. It is the innovation option chosen in Phase 0: a **user interface**.

| Page | Who uses it | What it does | What it calls in Oracle |
|------|-------------|--------------|-------------------------|
| Dashboard | Owner | Bookings, money received, cars available, money per month, most rented models with a body type filter | `vw_app_status_counts`, `vw_monthly_revenue`, `vw_app_cars`, `vw_top_models` |
| New booking | Desk clerk | Shows the price and whether the car is free, then books the car and records the 30% deposit | `fn_calc_rental_price`, `fn_is_car_available`, `rentalflow_pkg.book_with_deposit` |
| Hand over / return | Desk clerk | Hands over a reserved car, cancels a booking, or returns a car with any damage cost | `prc_hand_over_car`, `prc_cancel_booking`, `prc_return_car` |
| Payments | Desk clerk | Shows the balance of a booking and records a payment | `fn_customer_balance`, `prc_record_payment` |
| Security | Owner | Audit log: every attempt, allowed or denied, and the denied attempts per user per day | `audit_log` |

**The rules stay in PL/SQL.** The app does not calculate prices or check dates itself. When a clerk books a car on a weekday or a public holiday, the Phase VI trigger blocks it, the app shows the trigger's message, and the attempt appears as DENIED on the Security page.

## 2. Tool and version

| Item | Version |
|------|---------|
| Python | 3.10 or newer (tested with 3.12.10) |
| Streamlit | 1.30 or newer (tested with 1.68.0) |
| python-oracledb | 2.0 or newer, tested with 26.2.0 (thin mode, no Oracle client needed) |
| pandas | 2.0 or newer |
| Oracle Database | 21c, PDB `mon_29706_esther_rentalflow_db` |

## 3. How it is kept secure

- **Own user with few rights.** The app connects as `RF_APP`, not as `esther_admin`. RF_APP may only run the RentalFlow procedures and functions and read a few views. It has **no INSERT, UPDATE or DELETE on any table**, so every change must go through the PL/SQL rules.
- **It cannot get around the weekday rule.** RF_APP has no right on `audit_pkg`, so it cannot set a test date. The triggers fire for every change, whoever makes it.
- **Bind variables only.** Every query in `app.py` passes the user's values as bind variables (`:t`, `:d`, `:r`), and the procedures are called with parameters. Typed text is never joined into SQL, so SQL injection is not possible.
- **Only on this computer.** The app is started with `--server.address localhost`, so other computers on the network cannot open it.
- **No password in the code.** The password is read from `.streamlit/secrets.toml`, which is in `.gitignore` and never pushed. Only the example file with `<your_password>` is in the repository.
- **Read-only views.** The views made for the app are `WITH READ ONLY`, and they show only the columns the app needs (for example the customer's name, not the ID card number or phone).

## 4. How to connect it to your PDB

1. Install Python 3.10 or newer.
2. In SQL*Plus, connect as `esther_admin` to the PDB and create the app user. Choose your own password:

   ```
   @innovation/setup/01_create_app_user.sql <your_password>
   ```

3. In the `innovation` folder, install the packages:

   ```
   pip install -r requirements.txt
   ```

4. Copy `.streamlit/secrets.toml.example` to `.streamlit/secrets.toml` (with `copy` or File Explorer) and put your password in it with Notepad. The DSN is `localhost:1521/mon_29706_esther_rentalflow_db`. Do not create it with PowerShell `Set-Content -Encoding utf8`: that adds a hidden BOM character and Streamlit then cannot read the file.

## 5. How to run it

```
cd innovation
python -m streamlit run app.py --server.address localhost
```

`--server.address localhost` keeps the app on this computer only (without it, Streamlit also listens on the network). The browser opens at `http://localhost:8501`. The sidebar shows the PDB name, the connected user (RF_APP) and the date and time, so every screenshot proves it runs live on the real database.

## 6. Demo steps

1. **Dashboard:** show the numbers and change the body type filter.
2. **New booking:** pick a customer, a city, a car and the dates. Click **Get price**, then **Book and pay deposit**.
   - On a weekday or holiday: the trigger blocks it with the message *"INSERT on BOOKING is not allowed: it is a weekday ..."*.
   - On a weekend: the booking and its deposit are saved.
3. **Security:** the attempt is there, with user RF_APP and result DENIED (or ALLOWED).

## 7. Screenshots

| Screenshot | What it shows |
|------------|---------------|
| [01_dashboard.png](screenshots/01_dashboard.png) | Owner dashboard on live data, with the PDB name |
| [02_booking_price.png](screenshots/02_booking_price.png) | Price and availability from the PL/SQL functions |
| [03_booking_denied_weekday.png](screenshots/03_booking_denied_weekday.png) | A weekday booking blocked by the trigger |
| [04_security_audit_log.png](screenshots/04_security_audit_log.png) | The denied attempt by RF_APP in the audit log |
| [05_payments.png](screenshots/05_payments.png) | Booking balance from `fn_customer_balance` |
| [06_app_user_privileges.png](screenshots/06_app_user_privileges.png) | RF_APP has only EXECUTE and SELECT rights |

## 8. Files

| File | Purpose |
|------|---------|
| `app.py` | The Streamlit app |
| `requirements.txt` | Python packages |
| `.streamlit/secrets.toml.example` | Connection template (no real password) |
| `setup/01_create_app_user.sql` | Creates RF_APP, its views and its rights |
| `screenshots/` | Evidence of the working app |
