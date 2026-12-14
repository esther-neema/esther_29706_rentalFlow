# RentalFlow: Car Rental Management System

| | |
|---|---|
| **Project** | RentalFlow, a car rental management system for a business in Rwanda |
| **Student** | Esther Neema |
| **Student ID** | 29706 |
| **Group** | Monday Group I |
| **Course** | Database Development with PL/SQL (INSY8311) |
| **Lecturer** | Eric M. |
| **PDB** | `mon_29706_esther_rentalflow_db` (Oracle Database 21c) |
| **Final presentation** | [docs/presentation/MondayGroupI_29706_Esther_RentalFlow_presentation.pptx](docs/presentation/MondayGroupI_29706_Esther_RentalFlow_presentation.pptx) |

## 1. Problem statement

Car rental is growing in Rwanda. The number of registered vehicles grew from 268,537 in 2021 to 366,549 in 2024 (NISR, 2025), and visits to national parks grew from 107,976 in 2022 to 135,869 in 2023 (NISR, n.d.). Many visitors and local people need a car for a few hours, a few days, or a few weeks.

But many small rental businesses still keep their records on paper and check if a car is free by phone. This causes double bookings, lost records, and mistakes in payments (Hasan & Mat Nawi, 2026). Existing systems also have gaps:

- They rent cars by full day or half day, not by hour, day, and week (Hasan & Mat Nawi, 2026; Europcar, n.d.).
- They accept credit cards, cash, or QR codes, but not mobile money, which many people in Rwanda use (Europcar, n.d.).
- They give the owner weak reports, so the owner cannot easily see which cars are rented most or how much money the business earns (Hasan & Mat Nawi, 2026; Ogbiti & Aaron, 2024).

There is also no public Rwandan data on car rental (NISR, 2025), so each business must keep good records of its own.

## 2. Objectives

### Main objective

To build an Oracle PL/SQL database system that helps a Rwandan car rental business manage cars, customers, bookings, and payments, and gives the owner clear reports to make better decisions.

### Specific objectives

1. Keep accurate records of cars, customers, bookings, and payments in one database.
2. Support rentals by the **hour, day, or week**, with the price calculated automatically.
3. Stop double bookings, so the same car cannot be booked twice for the same time.
4. Record payments made by **mobile money (MTN MoMo, Airtel Money)** or bank transfer.
5. Give the owner reports on the most rented cars, income per month, and car use.
6. Protect the data with rules, checks, and an audit trail of every change.

## 3. Data source

| Item | Value |
|------|-------|
| Dataset | Cornell Car Rental Dataset (Kumar, 2020), Kaggle: https://www.kaggle.com/datasets/kushleshkumar/cornell-car-rental-dataset |
| Licence | CC BY 4.0 (free for education, with credit to the creator) |
| Size | 5,851 records, 0.5 MB CSV: make, model, type, year, fuel, daily price, rating and trips (195,876 rentals in total) |
| Privacy | Owner IDs replaced by codes (OWNER_0001, ...) and coordinates rounded to about 1 km |
| Files | [data/dataset_card.md](data/dataset_card.md) (quality report), [data/data_source.md](data/data_source.md), [data/raw/CarRentalData.csv](data/raw/CarRentalData.csv) |

The cars and prices are real. Bookings follow the real number of trips per car, and payments are calculated from the real prices. Customers are made-up sample people. Prices are converted from US dollars to Rwandan francs (1 USD = 1,478 RWF).

## 4. Business process (Phase I)

| Item | Link |
|------|------|
| Modeling tool | draw.io (diagrams.net), UML activity diagram with 5 swimlanes |
| Published diagram | [Open the diagram in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=RentalFlow_Car_Rental_Process.drawio#R7V1Zc6O4Fv41qep5sAshNj9m6a1m0kkl03U79%2BWWDLLNDUa%2BICd2%2F%2FqR2AwCL7FZhK%2B7pjIgQML6js45OhtX8Ha%2BmrgevlKVGQnpFby7UlW0WAwdF00DNA%2BHPqasiV1foCkO4xsAb4Gfr5Rr1s7%2Fg7fJ%2FezER3Mc3%2FbInhiA%2BGnXidtu%2F3RC8ttcKv%2F%2BrN759%2Bbg28u72Fva53z1NUCL2T1xsMdanFUyumVYcafOOmkBihm3TIN0ILBpeHZ%2FJ28ElKR16TqFH6MqlBCPuotio018H9u00IaCgLwXb5sQrzgqn6tSw7ONvHLrv1yHzuJWS1c27d%2BwO53R7PclV%2BYovTlpCGfIIe%2B5pvJEptMZEEK3Xt7M%2BS32vBxgyThX6pePP5v9zAD79PTu7hbL9%2FFPFNgA%2FfrvyMNfJ5YxqBgjaQrpOp3v8N2de8hnZzczEri%2FiU%2BRxy6xYW7eZy7Fzwtk83vfGcHxm%2BicXwbsMKQooAkF8de6iTt%2FQ94y6fwJ896%2BeAwGTgoB%2B3uL%2BN%2F4AjsYL0PXx2GYPIoDildbVtKu6fiKyRzTYM0Xa546FCOZ1fcNLQE9JZlkpHTm18VTlFDyNOv7UHjYPQlC20muBOHLSH8wnzVz%2FPTizX9%2Bu8OB%2BTTQG4awhNjtMqTs5wYN4aFVwKFZRTi09uH4GChWGZRd4OWRogF5zfiaKiynGVrw%2B%2BarKeftwwlbNvaMLbFhtND%2Bo26Bc4EDl80IwwzesbdnjBo%2FbprKEDcDLSwjC4u4QgFXXTZcgXI0sAFZ%2Bg52EiT3LLrk5hxI1WvxCf9viZnmweaIC1zOOA2PvdeN476xwyk%2F%2FETXC66ikEl6yy2X%2Foji%2BGjh2q%2FLxR%2Fpk2zKcg83QwlVLFctkgIARVoA0q3xUTw0dkrayodpA%2FvONVeM2JntoTB07UpySBi2gydo6dG%2F0Bh7N8h%2BnUaXb4lHOJ3E2tONx68%2BIsdx%2FWn0nKpoGZ6MWUwxPYDOBZ5wIuyphhZgD1H3rThtOVrQd2B9yCtsXuSRuD7dEJWhDVPtd12UJOlQIVkGNk4eO4yy9owJBN1BHDHG4ogRE4rO5rp1Xqj2dwGcGV0Do0hjZvNULYwIzHMha02TS8Q%2FIk5uDl6Q0KXJPOZ2RxOMO5PRmrGbtXUvow3JwPwZ4lQJU5DvRDyDLgOf%2Fw4OLuFHdMZvcpY4U9M6wtccSY%2BvfqoMijjjARTUibDCK5f%2B4r0OFd1Mzl%2F49aE%2BspLzu1UyUHSyTk5kEHMJFQ2U4QiM6pF8bN4jdpj2s%2BDyJfxYL9tlmqIIYtQ4Rloe3n9mmPyoOGb3xzNxkgwfCVusUfNagzgDI%2BVc1AajbTPcDSGvnFuoysNk4toy2eMy5VAiww08UC4YbRlubMxZKOemmQknUghs4nnca8KOMkMrU%2F8ocr1QGmsMlA9g81hNwLjsRiWWyeI%2BU%2BtUZIqvM2p%2Fo22di8SEmlws%2BXk5naaMmLA9WJDt1CKvZHM7Mbif%2F0J9t4Gne%2F4LjVP5776dGOx0J%2Baz2f2VdBudxPswU0%2FPN%2Fuw6Gyd25X9yh3Hj6n6Abu3%2FVZ6KNc2T1FGZkMWTlVYAAA0znmhsFcxzobxmoX4HDROl9Ohzk1YoTKxZR8trOICRJ479fnqZB1GrmbOO10bedfJhbnrOLyPmwCH7u%2FkVfgSSLQI1rl%2Bc6XfsRbXZzzZpX%2FjFU16r1Xz2oQ1KGgaYFyjsl25knLLxjBqXzZpT2QyCXHfLPB606JEk8GopwwtCHNSAQyBYfbIqMeotg9WPV2QHANVqdWqJ%2FZvdLpB0a3i21iNi0nx9%2Bvq2Zj0VLk2KLczbL%2FmY3hCLkNTfxGT5jRA9saQNIv%2FR94imfaK12EUqFswLLVlThLivExToBn5HEuwj%2BYkzx2jN%2BI6T2RJ4yvgXEMeLG03CdXP6MQRB2cTyWMCuRjdtcMZF9PzgyiqccbnNayKbAxxbDKPrDQRa5sjNvvYR77NeaLLQx59jNmg8sU3Atmd66bWRx6YWWqUoV6w1ewx1BxoczHhxWa%2FN%2BJxpFcqoXX50cX%2Bs0DxjpwCYty61UJQqbXbIddfWdS2Hz2LpLtHPmMsQVM2%2Fo%2B70aEin5f10MQWs4MtkYLekMukguu5dC2Nq1w%2BuQ6OzlwwL67ymt0arUsOdY%2BBqLeC4wQiDmZkPl6GB6Sz8vy7737oOngbR%2FoeiuyIj%2FKlGXZkldmRIFJEuOXjRlA9GjcauYLyAFXhF2dUpkzGJ5HaMHE9T2j6gK%2BqwNRKJPCDtBYnYAhhAh3kKX8QbdBH2fN%2FZFeDRtsSSRzxfOxqmnJurO0Fh53xNjF4Xr4YVA3ItTt6RlGEcS6OeJwFjX%2Bao2CzcwpwiIO3yEra0bZJ3ZdQKAG88FTZtTcuAciQbFSIVDP1PoUkaIrVh5AEUU2rOyRhS8p5Q90PgNppzAO0BHOw0nzQQ2kKzmYfbShyCbEnbJPAiV5oPcfpbEqQDavKZ541LrurfkUttMCqSmEL5%2BMqgpI5IzwSxhl9iUcpDsBaLuLUkVjV7soroUJddv3aNC7cS%2B4yM1AXNK3mszCAJuz7S2P2l3%2BZx5N3XMSvujogo%2F1nyllO0RZ0xU0o%2FF%2FJcMSuTCbJFWlqAZaBl9Ad3nrxzWvbZqyJoqb04CqX0r44BUM%2BYDTjwKUF2qriFBA7qmG72caUwxnvH%2B4fsgpPN8h%2FlS1oUdvjHJAAeOtYHQLoFyWiDSVCzFABauM6hKHuGbK3KoSunMDn6o56yDibEi5tzu0mS6%2FD0AcRdfmYla4fj94l9kHwD5piaSnpikfro5Nl0z4HUsoPOk5s1fNprT3yH5lwV8lxafxHhugrHdXr4LGsWvqvy78jMvJSsHsDRlPrXGNSjFEvFeRq53SffNOKqhu9SN4R5Cg0lJqzd5Tq1JWOknfE%2Buzs9w6V3D%2B1hQLxoofmbLgNHLX%2BdZoonsn1wwW2KWnI4aIekc1jybf%2FMA61kqUwNm0l%2Bx7DlpXFxk7HbrOR9Mk8xtF1LytAvRi8mvCaKe2nhyrnmuVjWCewrBoNXndozuk7qQ3pxQ7%2BpJZ%2FdyavEu4SFhVQjgfwEhQvGr0AEKsvSWf1MvWzA7w7I2epaoiMWRCHfBcKHGjQVIF0SkrPzZy8cJ%2FRVJlWKMTI6s1%2FX01MH9PO5ktUOqxxIUnhGfiI9e7oissHFvJJa4DKYh%2B0dKMP9kFzZBQrkdecuyL2r8GafRulb%2FB0WjvIEBR2E%2BqN564YZxsNoZ1Y2DrluH0ubB0QyjgP8bdpHvH3BNEUuX47Fa4Zyx5B41LgOrclqlNDTi0iF5f%2FUWJXgyPQB7dc6TswSs1ZnUAsHtL8CAbo2PVX7erLfj%2BwGjfUilOiQ0aSev%2Fk8cRdDdY4HCzQert9TFbLjigADw6GYNMkMKVtETq6VeJF6eoqOBaNA6w5AlBb0GBCYBDgyTLEW1I62kwnOWKGjZ0TDIUSoMDamk9SZWGrYX7juR3QFd31KZH4Llnpf0J8%2Buz%2Bjrwcea3WwxPaIHgaVPaBZ7UCXqSA7V8dH1KnqlUi5TBbh1CzGBxk6qhFjUy%2FrpW3m5TZSBnSSo2rBoSc8cBGQVheW9dPz%2BUAkoRV2WvPZVAEcL%2BPbxyD9tc4a8hU34clZd2krr8wWR%2FZekmGBYcuELBzLQBDYGSZhT%2B3GkYVq8FQ6pxrXhio%2FInZh4c%2Fv%2F%2F4elbzDYEU812lJz1ev9x%2F%2FvH3WU23pUkx3Xacmr%2BVvuMsu3GQZtjFmftnx2ugqu5HI2trCg5QAiLAyNkldskC%2BztNGCicZbFo7Lkvruf1RhyXpN3%2B7z5aLctitYRYGJWWaxExcBRiSnsKVFq7TVSgcsK1RcTgBbH9llNlK2KJeG4RsLI3Mq0b0zBkVq8wS2v%2BVGCWyfj2UPMJxRWhgdGsswE4TDwxNpwxuJiMneEAR2WB%2BB%2BbvVD0nQKFS78w%2BaIbW6RhGlUYE0AYf3saRVHt2dfe4q9WfPGijvnlMYpqD316CJDt4T%2BGklocBAtDXslR61FyNPFDwWl1wEJUVW3mBXYaEEIrLKap9ZVN7OyeOLhoVY2uOi6aBmhevjBfsTlnk%2FL5Hw%3D%3D) |
| Diagram (PDF) | [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) |
| Explanation | [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) |

## 5. Database design (Phase II)

![RentalFlow ERD](docs/design/erd.png)

**Published ERD:** [Open the ERD in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=erd_final.drawio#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)

10 tables in Third Normal Form: REGION, CITY, CAR_MAKE, CAR_MODEL, CAR_OWNER and CAR (real data); CUSTOMER, BOOKING, PAYMENT and MAINTENANCE (business process). Phase VI added HOLIDAYS and AUDIT_LOG.

- Normalization (UNF to 3NF): [docs/design/normalization.md](docs/design/normalization.md)
- Data dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)

## 6. How to run

You need Oracle Database 21c (or 19c and newer) with SQL*Plus, and Python 3.10 or newer for the app. Open a command prompt **in the project folder** and run the scripts in this order. Replace `<sys_password>` and `<your_password>` with your own values.

**Step 1. Create the PDB (Phase III)**

```
sqlplus sys/<sys_password>@localhost:1521/ORCL AS SYSDBA
@database/setup/01_create_pdb.sql
@database/setup/02_create_user.sql
@database/setup/04_archive_log.sql
EXIT
sqlplus esther_admin/<your_password>@localhost:1521/mon_29706_esther_rentalflow_db
@database/setup/03_tablespaces.sql
@database/setup/05_verify.sql
```

**Step 2. Tables and data (Phase IV).** Still as `esther_admin`. The external table reads the CSV from `C:\oracle\rentalflow_raw`, so copy `data/raw/CarRentalData.csv` there first.

```
@database/ddl/01_create_tables.sql
@database/ddl/02_constraints.sql
@database/dml/05_staging_load.sql
@database/dml/06_clean.sql
@database/dml/07_load_tables.sql
@database/ddl/03_indexes.sql
@database/ddl/04_views.sql
@database/tests/08_constraint_tests.sql
@database/tests/09_cascade_tests.sql
@database/tests/10_validation.sql
@queries/01_joins.sql
@queries/02_group_by.sql
@queries/03_subqueries.sql
@queries/04_views.sql
```

**Step 3. PL/SQL (Phase V)**

```
@plsql/packages/01_rf_constants.sql
@plsql/functions/02_fn_calc_rental_price.sql
@plsql/functions/03_fn_is_car_available.sql
@plsql/functions/04_fn_customer_balance.sql
@plsql/procedures/05_prc_make_booking.sql
@plsql/procedures/06_prc_record_payment.sql
@plsql/procedures/07_prc_hand_over_car.sql
@plsql/procedures/08_prc_return_car.sql
@plsql/procedures/09_prc_cancel_booking.sql
@plsql/packages/10_rentalflow_pkg.sql
@tests/01_check_compile.sql
@tests/02_test_plsql.sql
@plsql/analytics/01_rank_models_by_type.sql
@plsql/analytics/02_monthly_revenue_trend.sql
@plsql/analytics/03_idle_days_between_bookings.sql
@plsql/analytics/04_customer_spending_groups.sql
```

**Step 4. Triggers, auditing and security (Phase VI).** After this step, no data can change on a weekday or a public holiday. To run tests that change data on a weekday, first run `EXEC audit_pkg.set_test_date(DATE '2026-12-12')` (a Saturday) in the same session.

```
@plsql/triggers/01_holidays_and_audit.sql
@plsql/triggers/02_audit_pkg.sql
@plsql/triggers/03_fn_check_restricted_day.sql
@plsql/triggers/04_simple_triggers.sql
@plsql/triggers/05_compound_trigger_booking.sql
@plsql/triggers/06_security.sql
@tests/03_test_phase6.sql
@tests/04_trace_transactions.sql
@queries/05_audit_log.sql
```

**Step 5. Innovation app (Phase VII).** See [innovation/README.md](innovation/README.md).

```
@innovation/setup/01_create_app_user.sql <your_password>
EXIT
cd innovation
pip install -r requirements.txt
python -m streamlit run app.py --server.address localhost
```

## 7. PL/SQL, triggers and security

| Part | What it does |
|------|--------------|
| Functions | `fn_calc_rental_price` (price by hour, day or week), `fn_is_car_available` (no double booking, no car in repair), `fn_customer_balance` (amount still unpaid) |
| Procedures | `prc_make_booking`, `prc_record_payment`, `prc_hand_over_car`, `prc_return_car` (late fee and damage), `prc_cancel_booking` |
| Packages | `rf_constants` (price rules, limits, error codes) and `rentalflow_pkg` (`book_with_deposit`, `apply_loyalty_discount`, `archive_old_bookings` with an explicit cursor, BULK COLLECT and FORALL) |
| Analytics | RANK, LAG with a running SUM, LEAD with DENSE_RANK, and NTILE, each answering an owner's question |
| Errors and transactions | Clear messages with codes -20001 to -20010; savepoints in the procedures; one COMMIT for a booking and its deposit |
| Weekday and holiday rule | `fn_check_restricted_day` and the HOLIDAYS table; simple triggers on CUSTOMER and PAYMENT and a compound trigger on BOOKING stop every change on Monday to Friday and public holidays with `ORA-20100` and a clear message |
| Audit log | `audit_pkg` writes every attempt (user, time, table, operation, ALLOWED or DENIED) in an autonomous transaction, so denied attempts are kept |
| Access control | Roles `rentalflow_staff` and `rentalflow_report`; users `rf_employee`, `rf_viewer` and the app user `rf_app` get only what they need |
| SQL injection | Bind variables in dynamic SQL and in the app; `DBMS_ASSERT` for table names |
| Testing and tracing | 38 PL/SQL tests (all PASS), the Phase VI tests, and two transactions traced with SQL Trace and TKPROF |

## 8. Innovation

**Option:** user interface (the option named in Phase 0). **Tool:** Python 3 with Streamlit and python-oracledb. **Folder:** [innovation/](innovation/README.md).

The app has five pages: an owner dashboard (bookings, money per month, cars, top models with a filter), a booking page that shows the price and books a car with a deposit, a hand over and return page, a payments page and a security page that shows the audit log. It connects to the real PDB as `RF_APP`, which can only **call** the PL/SQL procedures and **read** views. Because of this, every rule still runs in PL/SQL: a booking made in the app on a weekday is blocked by the Phase VI trigger and shown as DENIED in the audit log. The password is kept in a local secrets file that is never pushed.

## 9. Data pipeline

![RentalFlow data pipeline](docs/pipeline/data_pipeline.png)

**Published pipeline:** [Open the data pipeline in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=data_pipeline.drawio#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) (editable: [docs/pipeline/data_pipeline.drawio](docs/pipeline/data_pipeline.drawio))

The data travels in 8 stages: the Kaggle CSV (1) is checked and designed into 3NF tables (2), a PDB is created for it (3), the raw values are cleaned and loaded through an external and a staging table (4), PL/SQL code runs the business process (5), triggers allow or deny every change and write the audit log (6), the Streamlit app calls the procedures and reads the views (7), and the owner and the desk finally see the dashboard, bookings, payments and denied attempts (8).

## 10. Challenges

| Challenge | How it was solved |
|-----------|-------------------|
| No public Rwandan car rental data | Used a real open dataset for cars and prices, generated sample customers and bookings, and converted prices to RWF |
| Dirty data: extra spaces, mixed case, 66 make and 36 model spellings, 4 duplicates | 9 logged cleaning steps in a staging table before loading |
| MAKE, MODEL and OWNER are Oracle keywords | Renamed the tables CAR_MAKE, CAR_MODEL and CAR_OWNER |
| Oracle could not read the CSV in the Documents folder (KUP-04040) | Moved the file to `C:\oracle\rentalflow_raw` for the external table |
| Port conflict for EM Express (ORA-44718) | Moved the root to port 5500 and kept 5506 for the PDB |
| Denied attempts disappeared from the log | Wrote the log in an autonomous transaction |
| A staff user could not insert (ORA-00942) | Granted SELECT on the sequences used as column defaults |
| The bulk archive was slow (1.51 s) | TKPROF showed the trigger fired once per row; a set-based UPDATE took 0.10 s |

## 11. Future work

- **Online booking for customers:** let customers book and pay by MoMo from their phones, so the desk is not needed for simple bookings.
- **Real MoMo and Airtel Money payments:** connect to the payment APIs so payments are confirmed automatically.
- **Automatic alerts with DBMS_SCHEDULER:** a nightly job that warns about late returns, cars due for service and holidays not yet loaded for next year.
- **Faster batch jobs:** one set-based archive and one summary audit row per batch, as TKPROF showed.
- **Branches and staff accounts:** each staff member with their own login in the app, so the audit log shows the real person.

## Phase details and evidence

### Final repository structure

```
esther_29706_rentalFlow/
├── README.md
├── data/                raw/ · dataset_card.md · data_source.md
├── docs/
│   ├── research/        research_log.md
│   ├── proposal/        RentalFlow_Proposal.pdf
│   ├── business_process/ business_process_diagram.pdf · .drawio · business_process_explanation.pdf
│   ├── design/          normalization.md · erd.png · erd_final.drawio · data_dictionary.md
│   ├── pipeline/        data_pipeline.png · data_pipeline.drawio
│   ├── presentation/    final presentation (.pptx)
│   └── phase6_report.pdf
├── database/setup/      01_create_pdb.sql … 05_verify.sql
├── database/ddl, dml, tests/   Phase IV tables, loading and tests
├── plsql/               procedures/ · functions/ · packages/ · analytics/ · triggers/
├── queries/             test queries and audit log queries
├── tests/               test scripts and results
├── trace/               TKPROF output
├── innovation/          README.md · app.py · setup/ · screenshots/
└── screenshots/         evidence showing the PDB name (phase3/ … phase7/)
```

### Phase I – Business Process Modeling

**Selected process: Car Rental Process, from request to return.** A customer requests a car. The booking officer collects the customer's details and the rental manager checks if the car is available. If it is not, the booking officer suggests another car or date, and the customer agrees or refuses. If it is available, the rental manager saves the booking and marks the car as reserved. The customer pays the deposit or rental fee, the accountant processes it by MoMo or bank, and the rental manager records the payment. The booking officer hands over the keys, the customer uses and returns the car, and the car inspector checks it for damage or late return. Extra charges are added if needed, and the rental manager closes the rental and updates the car.

The diagram is a UML activity diagram with five swimlanes (Customer, Booking Officer, Rental Manager, Accountant, Car Inspector). Dashed arrows link activities to the database tables (CARS, BOOKINGS, PAYMENTS) to show where data is read, saved or updated.

| Item | Link |
|------|------|
| Modeling tool | draw.io (diagrams.net), UML activity diagram with swimlanes |
| Published diagram | [Open the diagram in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=RentalFlow_Car_Rental_Process.drawio#R7V1Zc6O4Fv41qep5sAshNj9m6a1m0kkl03U79%2BWWDLLNDUa%2BICd2%2F%2FqR2AwCL7FZhK%2B7pjIgQML6js45OhtX8Ha%2BmrgevlKVGQnpFby7UlW0WAwdF00DNA%2BHPqasiV1foCkO4xsAb4Gfr5Rr1s7%2Fg7fJ%2FezER3Mc3%2FbInhiA%2BGnXidtu%2F3RC8ttcKv%2F%2BrN759%2Bbg28u72Fva53z1NUCL2T1xsMdanFUyumVYcafOOmkBihm3TIN0ILBpeHZ%2FJ28ElKR16TqFH6MqlBCPuotio018H9u00IaCgLwXb5sQrzgqn6tSw7ONvHLrv1yHzuJWS1c27d%2BwO53R7PclV%2BYovTlpCGfIIe%2B5pvJEptMZEEK3Xt7M%2BS32vBxgyThX6pePP5v9zAD79PTu7hbL9%2FFPFNgA%2FfrvyMNfJ5YxqBgjaQrpOp3v8N2de8hnZzczEri%2FiU%2BRxy6xYW7eZy7Fzwtk83vfGcHxm%2BicXwbsMKQooAkF8de6iTt%2FQ94y6fwJ896%2BeAwGTgoB%2B3uL%2BN%2F4AjsYL0PXx2GYPIoDildbVtKu6fiKyRzTYM0Xa546FCOZ1fcNLQE9JZlkpHTm18VTlFDyNOv7UHjYPQlC20muBOHLSH8wnzVz%2FPTizX9%2Bu8OB%2BTTQG4awhNjtMqTs5wYN4aFVwKFZRTi09uH4GChWGZRd4OWRogF5zfiaKiynGVrw%2B%2BarKeftwwlbNvaMLbFhtND%2Bo26Bc4EDl80IwwzesbdnjBo%2FbprKEDcDLSwjC4u4QgFXXTZcgXI0sAFZ%2Bg52EiT3LLrk5hxI1WvxCf9viZnmweaIC1zOOA2PvdeN476xwyk%2F%2FETXC66ikEl6yy2X%2Foji%2BGjh2q%2FLxR%2Fpk2zKcg83QwlVLFctkgIARVoA0q3xUTw0dkrayodpA%2FvONVeM2JntoTB07UpySBi2gydo6dG%2F0Bh7N8h%2BnUaXb4lHOJ3E2tONx68%2BIsdx%2FWn0nKpoGZ6MWUwxPYDOBZ5wIuyphhZgD1H3rThtOVrQd2B9yCtsXuSRuD7dEJWhDVPtd12UJOlQIVkGNk4eO4yy9owJBN1BHDHG4ogRE4rO5rp1Xqj2dwGcGV0Do0hjZvNULYwIzHMha02TS8Q%2FIk5uDl6Q0KXJPOZ2RxOMO5PRmrGbtXUvow3JwPwZ4lQJU5DvRDyDLgOf%2Fw4OLuFHdMZvcpY4U9M6wtccSY%2BvfqoMijjjARTUibDCK5f%2B4r0OFd1Mzl%2F49aE%2BspLzu1UyUHSyTk5kEHMJFQ2U4QiM6pF8bN4jdpj2s%2BDyJfxYL9tlmqIIYtQ4Rloe3n9mmPyoOGb3xzNxkgwfCVusUfNagzgDI%2BVc1AajbTPcDSGvnFuoysNk4toy2eMy5VAiww08UC4YbRlubMxZKOemmQknUghs4nnca8KOMkMrU%2F8ocr1QGmsMlA9g81hNwLjsRiWWyeI%2BU%2BtUZIqvM2p%2Fo22di8SEmlws%2BXk5naaMmLA9WJDt1CKvZHM7Mbif%2F0J9t4Gne%2F4LjVP5776dGOx0J%2Baz2f2VdBudxPswU0%2FPN%2Fuw6Gyd25X9yh3Hj6n6Abu3%2FVZ6KNc2T1FGZkMWTlVYAAA0znmhsFcxzobxmoX4HDROl9Ohzk1YoTKxZR8trOICRJ479fnqZB1GrmbOO10bedfJhbnrOLyPmwCH7u%2FkVfgSSLQI1rl%2Bc6XfsRbXZzzZpX%2FjFU16r1Xz2oQ1KGgaYFyjsl25knLLxjBqXzZpT2QyCXHfLPB606JEk8GopwwtCHNSAQyBYfbIqMeotg9WPV2QHANVqdWqJ%2FZvdLpB0a3i21iNi0nx9%2Bvq2Zj0VLk2KLczbL%2FmY3hCLkNTfxGT5jRA9saQNIv%2FR94imfaK12EUqFswLLVlThLivExToBn5HEuwj%2BYkzx2jN%2BI6T2RJ4yvgXEMeLG03CdXP6MQRB2cTyWMCuRjdtcMZF9PzgyiqccbnNayKbAxxbDKPrDQRa5sjNvvYR77NeaLLQx59jNmg8sU3Atmd66bWRx6YWWqUoV6w1ewx1BxoczHhxWa%2FN%2BJxpFcqoXX50cX%2Bs0DxjpwCYty61UJQqbXbIddfWdS2Hz2LpLtHPmMsQVM2%2Fo%2B70aEin5f10MQWs4MtkYLekMukguu5dC2Nq1w%2BuQ6OzlwwL67ymt0arUsOdY%2BBqLeC4wQiDmZkPl6GB6Sz8vy7737oOngbR%2FoeiuyIj%2FKlGXZkldmRIFJEuOXjRlA9GjcauYLyAFXhF2dUpkzGJ5HaMHE9T2j6gK%2BqwNRKJPCDtBYnYAhhAh3kKX8QbdBH2fN%2FZFeDRtsSSRzxfOxqmnJurO0Fh53xNjF4Xr4YVA3ItTt6RlGEcS6OeJwFjX%2Bao2CzcwpwiIO3yEra0bZJ3ZdQKAG88FTZtTcuAciQbFSIVDP1PoUkaIrVh5AEUU2rOyRhS8p5Q90PgNppzAO0BHOw0nzQQ2kKzmYfbShyCbEnbJPAiV5oPcfpbEqQDavKZ541LrurfkUttMCqSmEL5%2BMqgpI5IzwSxhl9iUcpDsBaLuLUkVjV7soroUJddv3aNC7cS%2B4yM1AXNK3mszCAJuz7S2P2l3%2BZx5N3XMSvujogo%2F1nyllO0RZ0xU0o%2FF%2FJcMSuTCbJFWlqAZaBl9Ad3nrxzWvbZqyJoqb04CqX0r44BUM%2BYDTjwKUF2qriFBA7qmG72caUwxnvH%2B4fsgpPN8h%2FlS1oUdvjHJAAeOtYHQLoFyWiDSVCzFABauM6hKHuGbK3KoSunMDn6o56yDibEi5tzu0mS6%2FD0AcRdfmYla4fj94l9kHwD5piaSnpikfro5Nl0z4HUsoPOk5s1fNprT3yH5lwV8lxafxHhugrHdXr4LGsWvqvy78jMvJSsHsDRlPrXGNSjFEvFeRq53SffNOKqhu9SN4R5Cg0lJqzd5Tq1JWOknfE%2Buzs9w6V3D%2B1hQLxoofmbLgNHLX%2BdZoonsn1wwW2KWnI4aIekc1jybf%2FMA61kqUwNm0l%2Bx7DlpXFxk7HbrOR9Mk8xtF1LytAvRi8mvCaKe2nhyrnmuVjWCewrBoNXndozuk7qQ3pxQ7%2BpJZ%2FdyavEu4SFhVQjgfwEhQvGr0AEKsvSWf1MvWzA7w7I2epaoiMWRCHfBcKHGjQVIF0SkrPzZy8cJ%2FRVJlWKMTI6s1%2FX01MH9PO5ktUOqxxIUnhGfiI9e7oissHFvJJa4DKYh%2B0dKMP9kFzZBQrkdecuyL2r8GafRulb%2FB0WjvIEBR2E%2BqN564YZxsNoZ1Y2DrluH0ubB0QyjgP8bdpHvH3BNEUuX47Fa4Zyx5B41LgOrclqlNDTi0iF5f%2FUWJXgyPQB7dc6TswSs1ZnUAsHtL8CAbo2PVX7erLfj%2BwGjfUilOiQ0aSev%2Fk8cRdDdY4HCzQert9TFbLjigADw6GYNMkMKVtETq6VeJF6eoqOBaNA6w5AlBb0GBCYBDgyTLEW1I62kwnOWKGjZ0TDIUSoMDamk9SZWGrYX7juR3QFd31KZH4Llnpf0J8%2Buz%2Bjrwcea3WwxPaIHgaVPaBZ7UCXqSA7V8dH1KnqlUi5TBbh1CzGBxk6qhFjUy%2FrpW3m5TZSBnSSo2rBoSc8cBGQVheW9dPz%2BUAkoRV2WvPZVAEcL%2BPbxyD9tc4a8hU34clZd2krr8wWR%2FZekmGBYcuELBzLQBDYGSZhT%2B3GkYVq8FQ6pxrXhio%2FInZh4c%2Fv%2F%2F4elbzDYEU812lJz1ev9x%2F%2FvH3WU23pUkx3Xacmr%2BVvuMsu3GQZtjFmftnx2ugqu5HI2trCg5QAiLAyNkldskC%2BztNGCicZbFo7Lkvruf1RhyXpN3%2B7z5aLctitYRYGJWWaxExcBRiSnsKVFq7TVSgcsK1RcTgBbH9llNlK2KJeG4RsLI3Mq0b0zBkVq8wS2v%2BVGCWyfj2UPMJxRWhgdGsswE4TDwxNpwxuJiMneEAR2WB%2BB%2BbvVD0nQKFS78w%2BaIbW6RhGlUYE0AYf3saRVHt2dfe4q9WfPGijvnlMYpqD316CJDt4T%2BGklocBAtDXslR61FyNPFDwWl1wEJUVW3mBXYaEEIrLKap9ZVN7OyeOLhoVY2uOi6aBmhevjBfsTlnk%2FL5Hw%3D%3D) |
| Diagram (PDF) | [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) |
| Editable diagram file | [docs/business_process/RentalFlow_Car_Rental_Process.drawio](docs/business_process/RentalFlow_Car_Rental_Process.drawio) |
| Explanation document | [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) |

### Phase II – Data Sourcing, Normalization and Logical Design

The raw dataset is organised into relational tables in Third Normal Form (3NF).

| Item | Link |
|------|------|
| Raw data (as downloaded, anonymised) | [data/raw/CarRentalData.csv](data/raw/CarRentalData.csv) (5,851 records) |
| Dataset card and quality report | [data/dataset_card.md](data/dataset_card.md) |
| Normalization (UNF to 3NF) and field mapping | [docs/design/normalization.md](docs/design/normalization.md) |
| Logical ERD (crow's foot) | [Open the ERD in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=erd_final.drawio#R7V1tc9o4EP41zLQfrmObl5CPlJBepgn0kvTu8olRbAU0sS1OFiHcr79dWfILmAQoNlyA6TToxStp9ejZlbw2tXo3eH1iPq3VezWrU3Ms/FfveoyMBAkgwbxa/aLmOIKGkvhPPp/9RoUHGVAWkoDGpdd8xFziQ17vFtM5cUZo8PpNkMn4hnsUa3qv8bWO7bRjed48zrGdlh3njIRpP5Nxx/7VzdqWzp0yj0a5ipJzX7JJPtPlYUhdmcsjQvBZvtoT9/OtTshIt2ilGXcwYLpU7S/myXGc225mav9O2WhsWrYtXRIQU1lnRGPi8Vkma1mRRp2Cc7myONV5l/p+Zh51OzXncvNrk2EiGH5d3G3v29WgvyxTNxPJudFvNGOBT0JIfR3LwIdMG75GkgipwVCHFr4CkP0u97mAjJCr6pEU/JmazJpTt9QHK/NQ3ukmbJOOhdkNvFK3ebksVPBp6FEchRFU1EA8ihfiT+nyeF+okPQ1M963tZdZQpQHVIo5pMcZSJ3pJTRL4eec6cnRzTR0Ui+yc50kGvujRPC6Ewp19JxuOfXDx+XJzyopgwBQlszPPvHZKITvPn3CElQoUlBHZ0s+wUmcEJeFo2tV56Kd5txj8UVjYd4dnb4kAfNRT10+FYwK6Eufwqr8OhszSe9ABFafAZsVzfOP7zWnRQIsCx+juMqvpQUdMR4OXWBOKPJxvI/QqdYIv3V33pwL+AYk6PbKgGvjDbhqfNb3ic/u1f3D8RBTOtpdz/N5611aatr5ed8rL6Emilgp1dCJkwxJMDkfgt6W+OjnHzWn+z4pqeuVB7kk4RIu7qKYDVixDPS23kDvIbDU4K9+7/aIaKpzO8wMeQ8u1Hn7gLhKqaKIrDI6OrGVTvNZSMWv0FUs4Hg9opvO995xUU064v1v1up7n/siokk1dOIZnQ7IM11JMyU0FTtQR0lIg4ve9ZExUjrkXc+2Dd3edKe2Z1JCZRSyUqqlEy0ZrsAz90JeWnOvVSWvqb4W7wx3f9b1QsfM9elQziclEWn7jZV1CEQKzHJUNFrOLDtn7x91LW4f69ae573wqMto6ESe5qSKFO8cLyum6dJ2xLn8T+HU9z9X0YOVJ4i7Z/lYsXNKRBWtPU2hsdigrKfb3XfBI7CEhoLISoyoTyST02puTvk8HFXWGCgQ6Gp/0yjoC6OzobohV0V7UrBJNJTg7IVVNAfeg5xGJRnkxoGf3t90rvr3x+N5qeH2+p1+t6RTNbv1/rGa3WguIGD/ECg+WUuwcXLDki0oCyUNSegW70RLcFAqc/weOX+GCdnAHdt1D9agaiGHXkUOBQ0909ZBasOjkQumUjJeiZ10eSRXqaIUKq0f+OFv9+fd/eDmqG5+50a8D9u5ePx75hwCAgqPMHK6OhlQwyLTSMIMFdu0qhn0CdhrxSHvmnfkmTcMp8EjLdjSrylhMsYlWYU5A9/FX9eW7f5E3WcuRa8p5PufdwzaiiQV1BsSeaTW6+tg8P2q/+14jFduwDvf6Dc3D9zar+3S6igyXTlNnSxX0fao/G3fW3ayul1m1cw8Ye7zdKK2XZJVc/PVm9JK2yOunBJ/KKicinBde1zGqS4+SzechqyaQ12OrZGgqkNkoCpBhu6YiBGN9o9rFwhNwMwPI2BG7Xbsa+bNgffedSIoLLvyXDDHOXAX7Efn4aZ3TMfvuQHv3ONubx78YFutAwBAkQ+WU9XJBzPuAZkHoKJ9HIiX7xdUZhuNFnV0QPmBD1SOeSVhe2BjwwjMLD6SJehTlco8FKs6IazEU43mgd/PFtp0Us+8LKHgfQHGvAKnuQWPxWfYFsUYE8kFoHjEQ+L30twFS5ihZRp6HXyrAyR7t2A17/kNCefGaKdFAQm9gTKqcAWaWi1KVcukoTTLzlnTrzPQzps3P9hfmu/bfn11Yvv1QFGaTx6pD1uV55EaYEbEpfpgh16Z/NsMFr4/YEdVs5i6eDX9xsQ8GQQA4e9sIr6qcXZuMtILVcpcGU+NRHfeHLCnDwynJmcMqHOsT/0B/N/p3sOcft4S9oJiQNFLHkX7wbSzHaYLn4w5IboiRFuNjRGdfbQihTRGvX9AUNe3A3XhQ/C7AvW/VPATqt9Atd2qb87TSbT7Xml6HdmmBZh1Ms/ImXAWymgzKWlvf+DVtWQP2l7cg5o7Re+vuK3k1xvNbeSr1R0rYr1pUWSQzEyZ1NHY0h4WPpN14o6KuKNuN3fCHQypI9Dvb+NPVfNI+ZaxuR28i9+4UIG/FyP/f43vFNMPGbS/h+8vzRzCd4JuPguVabzr3cOf/s/r6w+A6NaWvl7BU2Anut6Yrht2fSvC3pyuMxHjGUhDsYJ0t3PX7Vz0PgCez054PgJ6zgcMLTggeG8AJgVAEX48D6S9Jb5XhbyeQF6Vj+20dgbzD3rudL4dtlfFxJ2gfbD8nY82WOBvvE2GND7/eAi3rf8fxD/AHjLP3059Xac7D3N7R053oA4wfUoQ5ZLXqt1SHsxhq91s6+MUE3RtTkc/ymmoZNKnq9f3L0QOBczz1PLOLpJWgsEM2JKoBxP0cKuCSy99XN04mksWpj/MYD1xDCSSY+i2NRDExf4DpB/92N9wkRTAkYElhHeFI3UFx0kNuSQY25GESYLeHjOBFguhFz/GJELRV38q9S3ETZx1l0MprF4E3YrDnGhAag7UsZzzM6u1toSr/t1Du25r/e86AMM8OZ6JvzgzL/ApfmujsQZ7sUU+HQFfr4PO1IQgMovCy7YMecNLFplehbdtEipJhKuvbayF/98RwTHtCk3BY+V2JL9pshZ+v6PaBAuIwsEznceAxEg3XEQUh5vJx3gqaxqyf6BfKgOjnSx3TN3nZeEm3thSQ7C4eo5YLVKX+9MgjCUQNZ0cFwV2vz8wJmRZ4DWaykRebCp4GI3ZBBc1BtdYF73r3n0PS6c+LX6CelEow4fjLADRW9TwWbHMkjRYn7hElxcujEiJJYhN+O7Pk6xPgv4zZYJ6Bd3jK8Wh+4IiRCrHKLRomBni0DBY3UclM0CnqaA/a0jJdq1YzHJO7xWk4MrExZ7u6q1Eo7/BB4UudSDxIa2AEnWSHY9Ch1LiN4ovz4nM8qCvxJUZ/ZvnXjT89ATlS6z49vHyyEwz0Zdy2Dd513aGfutOnn7thuFjTcDJ/dgyGVjVWfFjPMYZSX/3KFtHlRpaigv0BelPMv0H), picture: [docs/design/erd.png](docs/design/erd.png) (editable: [docs/design/erd_final.drawio](docs/design/erd_final.drawio); Phase II version: [docs/design/erd_phase2_logical.drawio](docs/design/erd_phase2_logical.drawio)) |
| Data dictionary | [docs/design/data_dictionary.md](docs/design/data_dictionary.md) |

**Tables (10):** REGION, CITY, CAR_MAKE, CAR_MODEL, CAR_OWNER and CAR come from the raw data. CUSTOMER, BOOKING, PAYMENT and MAINTENANCE come from the Phase I business process and are filled with generated sample data in Phase IV.

### Phase III – Database (PDB) Creation

A pluggable database (PDB) was created for RentalFlow inside the Oracle container database ORCL.

| Setting | Value |
|---------|-------|
| Oracle version | Oracle Database 21c Enterprise Edition 21.3.0.0.0 |
| PDB name | `mon_29706_esther_rentalflow_db` (open READ WRITE, state saved) |
| Admin user | `esther_admin`, with the DBA role inside this PDB only |
| Data tablespace | `rentalflow_data`: 100 MB, grows by 10 MB, up to 1 GB |
| Index tablespace | `rentalflow_idx`: 50 MB, grows by 10 MB, up to 500 MB |
| Temporary tablespace | `rentalflow_temp`: 50 MB, grows by 10 MB, up to 500 MB |
| EM Express port | 5506 for this PDB (https://localhost:5506/em). The root (CDB$ROOT) was moved to 5500. |
| Archive log mode | ARCHIVELOG (set for the whole container database) |

| Script | What it does | Screenshot |
|--------|--------------|------------|
| [01_create_pdb.sql](database/setup/01_create_pdb.sql) | Creates and opens the PDB, saves its state, sets the EM Express port | [01_pdb_open.png](screenshots/phase3/01_pdb_open.png) |
| [02_create_user.sql](database/setup/02_create_user.sql) | Creates `esther_admin`, grants DBA, tests the connection | [02_connected_as_admin.png](screenshots/phase3/02_connected_as_admin.png) |
| [03_tablespaces.sql](database/setup/03_tablespaces.sql) | Creates the 3 tablespaces and sets the user's defaults and quotas | [03_tablespaces.png](screenshots/phase3/03_tablespaces.png) |
| [04_archive_log.sql](database/setup/04_archive_log.sql) | Turns on ARCHIVELOG mode (restarts the container database) | [04_archivelog.png](screenshots/phase3/04_archivelog.png) |
| [05_verify.sql](database/setup/05_verify.sql) | Checks the PDB, user, tablespaces and archive log mode | [05_verify.png](screenshots/phase3/05_verify.png) |
| EM Express | Home page and tablespaces page, signed in as `esther_admin` | [06_em_home.png](screenshots/phase3/06_em_home.png), [07_em_tablespaces.png](screenshots/phase3/07_em_tablespaces.png) |

### Phase IV – Tables, Data Loading and Validation

The 10 tables from the Phase II design were created in the PDB as `esther_admin`, filled with the cleaned real data and generated sample data, and then tested.

- **Tables (10):** REGION, CITY, CAR_MAKE, CAR_MODEL, CAR_OWNER and CAR hold the real data. CUSTOMER, BOOKING, PAYMENT and MAINTENANCE hold generated sample data (made-up people, no real personal data). Keys come from 9 sequences. All tables are in `rentalflow_data`.
- **Loading:** the raw CSV (5,851 records) is read through an external table into a staging table, cleaned in 9 logged steps, then moved into the tables, parents first. Prices are converted from USD to RWF (1 USD = 1,478 RWF).
- **Cleaning results:** 15 rows trimmed, 5,851 rows with codes put in upper case, 66 make spellings, 36 model spellings and 19 city spellings merged, 15 rows given one body type per model, 2 review counts fixed, 0 rows with bad numbers, 4 exact duplicates removed. 5,847 rows were left.
- **Row counts:** REGION 46, CITY 992, CAR_MAKE 51, CAR_MODEL 514, CAR_OWNER 3,093, CAR 5,847, CUSTOMER 300, BOOKING 2,892, PAYMENT 6,130, MAINTENANCE 147.
- **Constraints (108, all named, all ENABLED and VALIDATED):** 10 primary keys, 8 unique, 10 foreign keys, 29 checks and 51 not null. Delete rules: 7 NO ACTION, 2 ON DELETE SET NULL, 1 ON DELETE CASCADE.
- **Indexes (33, all in `rentalflow_idx`):** 18 for primary and unique keys, 10 on foreign keys, 2 composite, 1 function-based and 2 others. The booking search changed from a full table scan (cost 11) to an index range scan (cost 3).
- **Views (4):** `vw_booking_details` (6 tables joined, read only), `vw_monthly_revenue` and `vw_top_models` (GROUP BY), and `vw_available_cars` (WITH CHECK OPTION).
- **Validation:** 0 orphan rows on all 10 foreign keys, 0 overlapping bookings, and every test that should fail was rejected with the expected error.

| Script | What it does | Screenshots |
|--------|--------------|-------------|
| [01_create_tables.sql](database/ddl/01_create_tables.sql) | Sequences and the 10 tables with NOT NULL and DEFAULT | [01_tables_created.png](screenshots/phase4/01_tables_created.png) |
| [02_constraints.sql](database/ddl/02_constraints.sql) | Named PK, UNIQUE, CHECK and FK constraints with delete rules | [02_constraints_summary.png](screenshots/phase4/02_constraints_summary.png), [02_foreign_keys_checks.png](screenshots/phase4/02_foreign_keys_checks.png) |
| [05_staging_load.sql](database/dml/05_staging_load.sql) | External table and staging table for the raw CSV | [05_staging_count.png](screenshots/phase4/05_staging_count.png) |
| [06_clean.sql](database/dml/06_clean.sql) | 9 cleaning steps, logged in CLEANING_LOG | [06_cleaning_log.png](screenshots/phase4/06_cleaning_log.png) |
| [07_load_tables.sql](database/dml/07_load_tables.sql) | Real data into 6 tables, sample data into 4 tables | [07_row_counts.png](screenshots/phase4/07_row_counts.png) |
| [03_indexes.sql](database/ddl/03_indexes.sql) | 15 indexes and the execution plan before and after | [03_plan_before.png](screenshots/phase4/03_plan_before.png), [03_plan_after.png](screenshots/phase4/03_plan_after.png) |
| [04_views.sql](database/ddl/04_views.sql) | The 4 views, their results and the 2 rejected updates | [04_view_booking_details.png](screenshots/phase4/04_view_booking_details.png), [04_view_monthly_revenue.png](screenshots/phase4/04_view_monthly_revenue.png), [04_view_top_models_available.png](screenshots/phase4/04_view_top_models_available.png), [04_views_rejected_updates.png](screenshots/phase4/04_views_rejected_updates.png) |
| [08_constraint_tests.sql](database/tests/08_constraint_tests.sql) | 8 statements that must fail, 1 DEFAULT test, constraint status | [08_rejected_1.png](screenshots/phase4/08_rejected_1.png), [08_rejected_2.png](screenshots/phase4/08_rejected_2.png), [08_rejected_3.png](screenshots/phase4/08_rejected_3.png), [08_constraint_status.png](screenshots/phase4/08_constraint_status.png) |
| [09_cascade_tests.sql](database/tests/09_cascade_tests.sql) | ON DELETE SET NULL, CASCADE and NO ACTION, then ROLLBACK | [09_set_null.png](screenshots/phase4/09_set_null.png), [09_cascade.png](screenshots/phase4/09_cascade.png), [09_no_action.png](screenshots/phase4/09_no_action.png) |
| [10_validation.sql](database/tests/10_validation.sql) | Row counts, orphan check, constraint summary, test queries | [10_counts.png](screenshots/phase4/10_counts.png), [10_orphans_constraints.png](screenshots/phase4/10_orphans_constraints.png), [10_test_queries.png](screenshots/phase4/10_test_queries.png) |
| [queries/01_joins.sql](queries/01_joins.sql) | Joins (5 tables, 2 tables, LEFT JOIN) | [q01_joins.png](screenshots/phase4/q01_joins.png) |
| [queries/02_group_by.sql](queries/02_group_by.sql) | GROUP BY and HAVING | [q02_group_by.png](screenshots/phase4/q02_group_by.png) |
| [queries/03_subqueries.sql](queries/03_subqueries.sql) | Correlated, IN, NOT EXISTS and ranking subqueries | [q03_subqueries.png](screenshots/phase4/q03_subqueries.png) |
| [queries/04_views.sql](queries/04_views.sql) | Queries on the 4 views | [q04_views.png](screenshots/phase4/q04_views.png) |

### Phase V – PL/SQL Development

The Phase I process (book, pay, hand over, return, cancel) is now done by PL/SQL code inside the database, so every program follows the same rules. Design notes: [plsql/README.md](plsql/README.md).

- **Objects (11, all VALID):** the `rf_constants` package, 3 functions (`fn_calc_rental_price`, `fn_is_car_available`, `fn_customer_balance`), 5 procedures (`prc_make_booking`, `prc_record_payment`, `prc_hand_over_car`, `prc_return_car`, `prc_cancel_booking`) and the `rentalflow_pkg` package (spec and body).
- **Package:** public procedures are `book_with_deposit`, `apply_loyalty_discount` (IN OUT amount) and `archive_old_bookings`. The helpers `closed_rentals` and `check_customer` are hidden in the body.
- **No hard-coded values:** prices rules, limits and error codes live in `rf_constants`. Parameters and variables use `%TYPE`.
- **Cursor and bulk:** `archive_old_bookings` uses an explicit cursor with `BULK COLLECT ... LIMIT 500` and `FORALL`.
- **Window functions:** RANK, LAG with a running SUM, LEAD with DENSE_RANK, and NTILE.
- **Exceptions:** Oracle errors become clear messages with codes -20001 to -20010, and -20099 for anything unexpected.
- **Transactions:** the 5 procedures use a SAVEPOINT and never commit. `book_with_deposit` commits the booking and deposit as one unit, or rolls both back.
- **Tests:** 38 tests (17 normal, 5 edge, 16 invalid), 38 PASS, recorded in the TEST_LOG table. Results: [tests/test_results.md](tests/test_results.md). After the tests the data was unchanged (BOOKING 2,892, PAYMENT 6,130, CUSTOMER 300, MAINTENANCE 147).

| Script | What it does | Screenshots |
|--------|--------------|-------------|
| [01_rf_constants.sql](plsql/packages/01_rf_constants.sql) | Constants package: price rules, limits, error codes | [01_compile_show_errors.png](screenshots/phase5/01_compile_show_errors.png) |
| [02_fn_calc_rental_price.sql](plsql/functions/02_fn_calc_rental_price.sql) | Price for HOUR, DAY or WEEK | (same) |
| [03_fn_is_car_available.sql](plsql/functions/03_fn_is_car_available.sql) | Is the car free between two times (Y or N) | (same) |
| [04_fn_customer_balance.sql](plsql/functions/04_fn_customer_balance.sql) | Amount still unpaid on a booking | (same) |
| [05_prc_make_booking.sql](plsql/procedures/05_prc_make_booking.sql) | Save a new RESERVED booking after all checks | (same) |
| [06_prc_record_payment.sql](plsql/procedures/06_prc_record_payment.sql) | Save a MoMo, Airtel Money or bank payment | (same) |
| [07_prc_hand_over_car.sql](plsql/procedures/07_prc_hand_over_car.sql) | Pickup: booking ACTIVE, car RENTED | (same) |
| [08_prc_return_car.sql](plsql/procedures/08_prc_return_car.sql) | Return: late fee, damage, booking CLOSED | (same) |
| [09_prc_cancel_booking.sql](plsql/procedures/09_prc_cancel_booking.sql) | Cancel a booking that has not started | (same) |
| [10_rentalflow_pkg.sql](plsql/packages/10_rentalflow_pkg.sql) | Main package (spec and body) | (same) |
| [tests/01_check_compile.sql](tests/01_check_compile.sql) | All objects VALID, USER_ERRORS empty | [02_check_compile.png](screenshots/phase5/02_check_compile.png) |
| [tests/02_test_plsql.sql](tests/02_test_plsql.sql) | 38 tests recorded in TEST_LOG, then clean-up | [03_test_log_T01_T19.png](screenshots/phase5/03_test_log_T01_T19.png), [04_test_log_T20_T38_summary.png](screenshots/phase5/04_test_log_T20_T38_summary.png) |
| [01_rank_models_by_type.sql](plsql/analytics/01_rank_models_by_type.sql) | RANK: top 3 models per body type | [05_rank_models_by_type.png](screenshots/phase5/05_rank_models_by_type.png) |
| [02_monthly_revenue_trend.sql](plsql/analytics/02_monthly_revenue_trend.sql) | LAG and running total of monthly revenue | [06_monthly_revenue_trend.png](screenshots/phase5/06_monthly_revenue_trend.png) |
| [03_idle_days_between_bookings.sql](plsql/analytics/03_idle_days_between_bookings.sql) | LEAD: idle days between bookings of a car | [07_idle_days_rows_1_20.png](screenshots/phase5/07_idle_days_rows_1_20.png), [07_idle_days_rows_21_40.png](screenshots/phase5/07_idle_days_rows_21_40.png) |
| [04_customer_spending_groups.sql](plsql/analytics/04_customer_spending_groups.sql) | NTILE: customers in 4 spending groups | [08_customer_spending_groups.png](screenshots/phase5/08_customer_spending_groups.png) |

### Phase VI – Advanced Programming and Auditing

**Rule:** no INSERT, UPDATE or DELETE on CUSTOMER, BOOKING or PAYMENT on weekdays (Monday to Friday) or public holidays. Every attempt, allowed or denied, is written to an audit log with the user name. Full report: [docs/phase6_report.pdf](docs/phase6_report.pdf).

- **Tables:** HOLIDAYS (15 Rwanda public holidays, December 2026 and 2027) and AUDIT_LOG (user, time, simulated date, table, operation, ALLOWED or DENIED, rows, message).
- **audit_pkg:** writes the log in an autonomous transaction, so denied attempts are kept even though the change is rolled back. `set_test_date` simulates a weekend or holiday in one session for testing.
- **Triggers:** simple BEFORE and AFTER statement triggers on CUSTOMER and PAYMENT; a compound trigger on BOOKING that also counts the rows changed. All give `ORA-20100` with a clear message.
- **Security:** roles `rentalflow_staff` and `rentalflow_report`, lab users `rf_employee` and `rf_viewer` (least privilege). SQL injection is stopped with a bind variable and `DBMS_ASSERT`.
- **Results:** weekday and holiday changes denied, Saturday changes allowed, the injection string found 0 customers (not 300), "; DROP TABLE" gave ORA-20101, rf_viewer got ORA-00942/ORA-01031, rf_employee got ORA-20100/ORA-01031. Data unchanged after the tests (CUSTOMER 300, BOOKING 2,892, PAYMENT 6,130).
- **Tracing:** the booking transaction took 0.08 s in 52 parses and 66 executes. The bulk archive with FORALL took 1.51 s for 2,631 rows because the trigger fired once per row; one set-based UPDATE of the same rows took 0.10 s.

| Script | What it does | Screenshots |
|--------|--------------|-------------|
| [01_holidays_and_audit.sql](plsql/triggers/01_holidays_and_audit.sql) | HOLIDAYS and AUDIT_LOG tables | [01_compile_show_errors.png](screenshots/phase6/01_compile_show_errors.png) |
| [02_audit_pkg.sql](plsql/triggers/02_audit_pkg.sql) | Audit package (autonomous log, test date) | (same) |
| [03_fn_check_restricted_day.sql](plsql/triggers/03_fn_check_restricted_day.sql) | Weekday and holiday check, upcoming holidays view | (same) |
| [04_simple_triggers.sql](plsql/triggers/04_simple_triggers.sql) | Statement triggers on CUSTOMER and PAYMENT | (same) |
| [05_compound_trigger_booking.sql](plsql/triggers/05_compound_trigger_booking.sql) | Compound trigger on BOOKING | (same) |
| [06_security.sql](plsql/triggers/06_security.sql) | Roles, users, SQL injection protection | [05_sql_injection_blocked.png](screenshots/phase6/05_sql_injection_blocked.png) |
| [tests/03_test_phase6.sql](tests/03_test_phase6.sql) | Weekday, weekend, holiday, injection and privilege tests | [02_weekday_denied.png](screenshots/phase6/02_weekday_denied.png), [03_weekend_allowed.png](screenshots/phase6/03_weekend_allowed.png), [04_holiday_denied.png](screenshots/phase6/04_holiday_denied.png), [06_rf_viewer_blocked.png](screenshots/phase6/06_rf_viewer_blocked.png), [07_rf_employee_blocked.png](screenshots/phase6/07_rf_employee_blocked.png) |
| [queries/05_audit_log.sql](queries/05_audit_log.sql) | Audit log: every attempt, denied per user, totals | [08_audit_log_users.png](screenshots/phase6/08_audit_log_users.png) |
| [tests/04_trace_transactions.sql](tests/04_trace_transactions.sql) | SQL Trace of two transactions | [09_tkprof_tx1_overall.png](screenshots/phase6/09_tkprof_tx1_overall.png), [10_tkprof_tx2_overall.png](screenshots/phase6/10_tkprof_tx2_overall.png), [11_tkprof_tx2_forall_vs_set.png](screenshots/phase6/11_tkprof_tx2_forall_vs_set.png) |
| TKPROF | Formatted trace files: [trace/tx1_booking_tkprof.txt](trace/tx1_booking_tkprof.txt), [trace/tx2_report_tkprof.txt](trace/tx2_report_tkprof.txt) | (see the 3 TKPROF screenshots above) |

### Phase VII – Documentation, Innovation and Final Presentation

| Script or file | What it does | Screenshots |
|----------------|--------------|-------------|
| [innovation/setup/01_create_app_user.sql](innovation/setup/01_create_app_user.sql) | App views and the RF_APP user (EXECUTE and SELECT only) | [06_app_user_privileges.png](innovation/screenshots/06_app_user_privileges.png) |
| [innovation/app.py](innovation/app.py) | Streamlit app on the live PDB | [01_dashboard.png](innovation/screenshots/01_dashboard.png), [02_booking_price.png](innovation/screenshots/02_booking_price.png), [03_booking_denied_weekday.png](innovation/screenshots/03_booking_denied_weekday.png), [04_security_audit_log.png](innovation/screenshots/04_security_audit_log.png), [05_payments.png](innovation/screenshots/05_payments.png) |
| [tests/05_final_demo.sql](tests/05_final_demo.sql) | Live demo: PDB name, a function and a procedure, a denied action in the audit log | [01_demo_function_procedure.png](screenshots/phase7/01_demo_function_procedure.png), [02_demo_denied_and_audit.png](screenshots/phase7/02_demo_denied_and_audit.png) |
| [docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png) | Data pipeline diagram | [Open the data pipeline in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=data_pipeline.drawio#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) |
| [docs/presentation/](docs/presentation/MondayGroupI_29706_Esther_RentalFlow_presentation.pptx) | Final presentation (10 slides) | |

## 12. References

Europcar. (n.d.). *Car hire at Kigali Intl Airport (self drive)*. Retrieved November 18, 2026, from https://www.europcar.co.uk/en-gb/places/car-hire-rwanda/kigali/kigali-intl-airport-self-drive

Hasan, N. A. N., & Mat Nawi, R. (2026). Traveller-friendly vehicle rental web-based application (TWB): A web-based application to optimize business efficiency. *Applied Information Technology and Computer Science, 7*(1), 390-409. https://doi.org/10.30880/aitcs.2026.07.01.021

Kumar, K. (2020). *Cornell car rental dataset* (Version 2) [Data set]. Kaggle. https://www.kaggle.com/datasets/kushleshkumar/cornell-car-rental-dataset

National Institute of Statistics of Rwanda. (2025). *Rwanda statistical yearbook 2025*. https://statistics.gov.rw/sites/default/files/documents/2025-12/RWANDA_STATISTICAL_YEARBOOK_2025.pdf

National Institute of Statistics of Rwanda. (n.d.). *Tourism and transport*. Retrieved November 18, 2026, from https://statistics.gov.rw/statistical-publications/ict-water-sanitation-energy-tourism-and-transport/tourism-transport

Ogbiti, J. T., & Aaron, W. (2024). Development of a web-based car rental management system. *Science World Journal, 19*(3), 797-807. https://doi.org/10.4314/swj.v19i3.27

Oracle. (n.d.). Analytic functions. In *Oracle Database SQL language reference* (Release 19c). Retrieved November 18, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Analytic-Functions.html

Oracle. (n.d.). Data integrity. In *Oracle Database concepts* (Release 19c). Retrieved November 18, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

More details on each source: [docs/research/research_log.md](docs/research/research_log.md).
