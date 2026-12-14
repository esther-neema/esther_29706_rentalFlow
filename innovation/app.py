# =============================================================================
# Script      : app.py
# Name        : Esther Neema
# Student ID  : 29706
# Group       : Monday Group I
# Project     : RentalFlow (Car Rental Management System)
# Phase       : VII - Innovation (user interface)
# Purpose     : A Streamlit app for the rental desk and the owner. It connects
#               to the real Oracle PDB as RF_APP and only CALLS the RentalFlow
#               PL/SQL procedures and READS views. All business rules (prices,
#               availability, weekday/holiday rule, audit log) stay in PL/SQL.
# Run         : streamlit run app.py   (from the innovation folder)
# =============================================================================

import os
import uuid
from datetime import datetime, date, time, timedelta

import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(page_title="RentalFlow", layout="wide")


# ----------------------------------------------------------------- connection
def connection_settings():
    """Read the connection from .streamlit/secrets.toml or from environment
    variables. Nothing secret is written in this file."""
    try:
        cfg = st.secrets["oracle"]
        return cfg["user"], cfg["password"], cfg["dsn"]
    except Exception:
        return (os.environ.get("RF_USER", "rf_app"),
                os.environ.get("RF_PASSWORD"),
                os.environ.get("RF_DSN", "localhost:1521/mon_29706_esther_rentalflow_db"))


@st.cache_resource
def get_connection():
    user, password, dsn = connection_settings()
    if not password:
        st.error("No password set. Copy .streamlit/secrets.toml.example to "
                 ".streamlit/secrets.toml and fill it in.")
        st.stop()
    return oracledb.connect(user=user, password=password, dsn=dsn)


def query(sql, params=None):
    """Run a SELECT with BIND VARIABLES (never string joining) and return a table."""
    with get_connection().cursor() as cur:
        cur.execute(sql, params or {})
        cols = [c[0].lower() for c in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=cols)


def show_db_error(err):
    """Show the clear message raised by the PL/SQL code (ORA-200xx / ORA-20100)."""
    error, = err.args
    message = error.message.split("\n")[0]
    st.error(message)
    if error.code == 20100:
        st.info("This change was blocked by the Phase VI trigger and saved in "
                "the audit log as DENIED. See the Security page.")


def owner(name):
    return "esther_admin." + name


# ----------------------------------------------------------------- header
conn = get_connection()
info = query("SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS app_user, "
             "TO_CHAR(SYSDATE,'Dy DD Mon YYYY HH24:MI','NLS_DATE_LANGUAGE=ENGLISH') AS now FROM dual")
st.sidebar.title("RentalFlow")
st.sidebar.caption("Car rental management, Rwanda")
st.sidebar.write(f"**PDB:** {info.pdb[0]}")
st.sidebar.write(f"**User:** {info.app_user[0]}")
st.sidebar.write(f"**Now:** {info.now[0]}")
page = st.sidebar.radio("Page", ["Dashboard", "New booking", "Hand over / return",
                                 "Payments", "Security"])

# ----------------------------------------------------------------- dashboard
if page == "Dashboard":
    st.header("Owner dashboard")
    status = query(f"SELECT status, bookings, amount_rwf FROM {owner('vw_app_status_counts')} ORDER BY bookings DESC")
    revenue = query(f"SELECT month, bookings_paid, revenue_rwf FROM {owner('vw_monthly_revenue')} ORDER BY month")
    cars = query(f"SELECT status, COUNT(*) AS cars FROM {owner('vw_app_cars')} GROUP BY status")

    k1, k2, k3, k4 = st.columns(4)
    k1.metric("Bookings", f"{int(status.bookings.sum()):,}")
    k2.metric("Money received (RWF)", f"{int(revenue.revenue_rwf.sum()):,}")
    k3.metric("Cars", f"{int(cars.cars.sum()):,}")
    k4.metric("Cars available", f"{int(cars.loc[cars.status == 'AVAILABLE', 'cars'].sum()):,}")

    left, right = st.columns(2)
    with left:
        st.subheader("Money received per month")
        st.bar_chart(revenue.set_index("month")["revenue_rwf"])
    with right:
        st.subheader("Bookings by status")
        st.dataframe(status, hide_index=True, width="stretch")

    st.subheader("Most rented models")
    types = query(f"SELECT DISTINCT vehicle_type FROM {owner('vw_top_models')} ORDER BY 1").vehicle_type.tolist()
    chosen = st.selectbox("Body type", ["All"] + types)
    top = query(f"SELECT make_name, model_name, vehicle_type, bookings, booked_amount_rwf "
                f"FROM {owner('vw_top_models')} "
                f"WHERE (:t = 'All' OR vehicle_type = :t) ORDER BY bookings DESC FETCH FIRST 10 ROWS ONLY",
                {"t": chosen})
    st.dataframe(top, hide_index=True, width="stretch")

# ----------------------------------------------------------------- new booking
elif page == "New booking":
    st.header("New booking with deposit")
    st.caption("Calls rentalflow_pkg.book_with_deposit: price, availability, "
               "the 30% deposit and the weekday/holiday rule are all checked in PL/SQL.")
    customers = query(f"SELECT customer_id, full_name FROM {owner('vw_app_customers')} ORDER BY full_name")
    city = st.selectbox("City", query(f"SELECT DISTINCT city FROM {owner('vw_app_cars')} "
                                      f"WHERE status = 'AVAILABLE' ORDER BY 1").city.tolist())
    cars = query(f"SELECT car_id, car, vehicle_type, daily_rate FROM {owner('vw_app_cars')} "
                 f"WHERE status = 'AVAILABLE' AND city = :c ORDER BY car", {"c": city})

    with st.form("booking"):
        cust = st.selectbox("Customer", customers.itertuples(index=False),
                            format_func=lambda r: f"{r.full_name} (#{r.customer_id})")
        car = st.selectbox("Car", cars.itertuples(index=False),
                           format_func=lambda r: f"{r.car} #{r.car_id}, {r.daily_rate:,.0f} RWF/day")
        c1, c2, c3, c4 = st.columns(4)
        day = c1.date_input("Pickup date", date.today() + timedelta(days=1))
        hour = c2.time_input("Pickup time", time(9, 0))
        unit = c3.selectbox("Unit", ["HOUR", "DAY", "WEEK"], index=1)
        qty = c4.number_input("How many", min_value=1, max_value=30, value=2)
        method = st.selectbox("Deposit paid by", ["MOMO", "AIRTEL_MONEY", "BANK"])
        price_btn = st.form_submit_button("1. Get price")
        book_btn = st.form_submit_button("2. Book and pay deposit", type="primary")

    if price_btn or book_btn:
        pickup = datetime.combine(day, hour)
        try:
            with conn.cursor() as cur:
                price = cur.callfunc(owner("fn_calc_rental_price"), oracledb.NUMBER,
                                     [car.car_id, unit, qty])
                free = cur.callfunc(owner("fn_is_car_available"), oracledb.STRING,
                                    [car.car_id, pickup, pickup + timedelta(hours=1)])
            st.write(f"**Price:** {price:,.0f} RWF. **Deposit (30%):** {price * 0.3:,.0f} RWF. "
                     f"**Car free at pickup:** {'Yes' if free == 'Y' else 'No'}")
        except oracledb.DatabaseError as e:
            show_db_error(e)
            st.stop()

    if book_btn:
        ref = "APP-" + uuid.uuid4().hex[:12].upper()
        try:
            with conn.cursor() as cur:
                new_id = cur.var(oracledb.NUMBER)
                cur.callproc(owner("rentalflow_pkg.book_with_deposit"),
                             [cust.customer_id, car.car_id, pickup, unit, qty, method, ref, new_id])
            st.success(f"Booking {int(new_id.getvalue())} saved with a deposit (ref {ref}).")
            st.dataframe(query(f"SELECT * FROM {owner('vw_booking_details')} WHERE booking_id = :b",
                               {"b": int(new_id.getvalue())}), hide_index=True)
        except oracledb.DatabaseError as e:
            show_db_error(e)

# ----------------------------------------------------------------- hand over / return
elif page == "Hand over / return":
    st.header("Hand over, return or cancel")
    open_b = query(f"SELECT booking_id, customer, car, status, pickup_datetime, due_datetime "
                   f"FROM {owner('vw_booking_details')} WHERE status IN ('RESERVED','ACTIVE') "
                   f"ORDER BY pickup_datetime")
    if open_b.empty:
        st.info("No RESERVED or ACTIVE bookings right now.")
        st.stop()
    st.dataframe(open_b, hide_index=True, width="stretch")
    b = st.selectbox("Booking", open_b.itertuples(index=False),
                     format_func=lambda r: f"#{r.booking_id} {r.customer}, {r.car} ({r.status})")
    try:
        if b.status == "RESERVED":
            c1, c2 = st.columns(2)
            if c1.button("Hand over the car", type="primary"):
                with conn.cursor() as cur:
                    cur.callproc(owner("prc_hand_over_car"), [b.booking_id])
                conn.commit()
                st.success(f"Booking {b.booking_id} is now ACTIVE.")
            if c2.button("Cancel booking"):
                with conn.cursor() as cur:
                    cur.callproc(owner("prc_cancel_booking"), [b.booking_id])
                conn.commit()
                st.success(f"Booking {b.booking_id} is CANCELLED.")
        else:
            with st.form("return"):
                rday = st.date_input("Return date", date.today())
                rtime = st.time_input("Return time", datetime.now().time().replace(second=0, microsecond=0))
                damage = st.number_input("Damage cost (RWF)", min_value=0, step=1000)
                note = st.text_input("Damage note", max_chars=200)
                go = st.form_submit_button("Return the car", type="primary")
            if go:
                with conn.cursor() as cur:
                    due = cur.var(oracledb.NUMBER)
                    cur.callproc(owner("prc_return_car"),
                                 [b.booking_id, datetime.combine(rday, rtime), damage, note or None, due])
                conn.commit()
                st.success(f"Car returned. Balance still to pay: {due.getvalue():,.0f} RWF.")
    except oracledb.DatabaseError as e:
        conn.rollback()
        show_db_error(e)

# ----------------------------------------------------------------- payments
elif page == "Payments":
    st.header("Record a payment")
    bid = st.number_input("Booking number", min_value=1, step=1)
    try:
        with conn.cursor() as cur:
            bal = cur.callfunc(owner("fn_customer_balance"), oracledb.NUMBER, [int(bid)])
        st.write(f"**Balance to pay:** {bal:,.0f} RWF")
    except oracledb.DatabaseError as e:
        show_db_error(e)
        st.stop()
    with st.form("pay"):
        amount = st.number_input("Amount (RWF)", min_value=0.0, value=float(max(bal, 0)), step=1000.0)
        ptype = st.selectbox("Type", ["RENTAL_FEE", "EXTRA_CHARGE", "DEPOSIT"])
        method = st.selectbox("Method", ["MOMO", "AIRTEL_MONEY", "BANK"])
        ref = st.text_input("Transaction reference", "APP-" + uuid.uuid4().hex[:12].upper(), max_chars=40)
        pay = st.form_submit_button("Save payment", type="primary")
    if pay:
        try:
            with conn.cursor() as cur:
                pid = cur.var(oracledb.NUMBER)
                cur.callproc(owner("prc_record_payment"),
                             [int(bid), amount, ptype, method, ref, "SUCCESS", pid])
            conn.commit()
            st.success(f"Payment {int(pid.getvalue())} saved.")
        except oracledb.DatabaseError as e:
            conn.rollback()
            show_db_error(e)

# ----------------------------------------------------------------- security
elif page == "Security":
    st.header("Security monitor (audit log)")
    st.caption("Every INSERT, UPDATE and DELETE attempt, allowed or denied, written by the Phase VI triggers.")
    days = st.slider("Last N days", 1, 60, 7)
    result = st.radio("Result", ["All", "DENIED", "ALLOWED"], horizontal=True)
    log = query(f"SELECT audit_id, db_user, TO_CHAR(action_time,'YYYY-MM-DD HH24:MI:SS') AS action_time, "
                f"table_name, operation, result, message FROM {owner('audit_log')} "
                f"WHERE action_time >= SYSTIMESTAMP - NUMTODSINTERVAL(:d,'DAY') "
                f"AND (:r = 'All' OR result = :r) ORDER BY audit_id DESC FETCH FIRST 200 ROWS ONLY",
                {"d": days, "r": result})
    per_user = query(f"SELECT db_user, TO_CHAR(TRUNC(action_time),'YYYY-MM-DD') AS day, COUNT(*) AS denied "
                     f"FROM {owner('audit_log')} WHERE result = 'DENIED' "
                     f"AND action_time >= SYSTIMESTAMP - NUMTODSINTERVAL(:d,'DAY') "
                     f"GROUP BY db_user, TRUNC(action_time) ORDER BY 2, 1", {"d": days})
    k1, k2 = st.columns(2)
    k1.metric("Attempts shown", len(log))
    k2.metric("Denied attempts", int(per_user.denied.sum()) if not per_user.empty else 0)
    st.subheader("Denied attempts per user per day")
    st.dataframe(per_user, hide_index=True, width="stretch")
    st.subheader("Latest attempts")
    st.dataframe(log, hide_index=True, width="stretch")
