# RentalFlow: Car Rental Management System

**Student name:** Esther Neema\
**Student ID:** 29706\
**Course:** Database Development with PL/SQL (INSY8311)\
**Lecturer:** Eric M.\
**Database:** Oracle Database with PL/SQL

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
4. Record payments made by **mobile money (MTN MoMo, Airtel Money)**, cash, or card.
5. Give the owner reports on the most rented cars, income per month, and car use.
6. Protect the data with rules, checks, and an audit trail of every change.

## 3. Data source

- **Dataset:** Cornell Car Rental Dataset (Kumar, 2020), from Kaggle.
- **Size:** 5,851 real rental cars with make, model, type, year, fuel type, daily price, rating, and number of times rented (195,876 rentals in total).
- **Licence:** CC BY 4.0 (allows educational use with credit to the creator).
- **Privacy:** The owner ID is replaced by an anonymous code (OWNER_0001, ...) and the car coordinates are rounded to about 1 km, so the data has no information that identifies real people.
- **Use in this project:** The cars and prices come from the dataset. Bookings follow the real number of rentals per car. Payments are calculated from real prices. Customers are sample (made-up) records. Prices are converted from US dollars to Rwandan francs (RWF).

Full details: [data/dataset_card.md](data/dataset_card.md) and [data/data_source.md](data/data_source.md). Data file: [data/raw/CarRentalData.csv](data/raw/CarRentalData.csv).

## 4. Innovation

What makes this system different from the systems we studied:

1. **Flexible rental time:** one booking can be by hour, day, or week, and the database picks the right price.
2. **Mobile money ready:** payments store the method (MoMo, Airtel Money, cash, card) and the transaction reference.
3. **No double booking by design:** a trigger checks the dates before a booking is saved, so the rule works for every app that uses the database.
4. **Owner reports inside the database:** analytic (window) functions rank the most rented cars, show income per month with running totals, and show how busy each car is.
5. **Full audit trail:** every insert, update, and delete on key tables is recorded with the user and the time.

**Innovation option and tool:** a **user interface** built with **Python (Streamlit)**. Staff use it to book cars, record payments, and return cars, and the owner views reports. Every action calls RentalFlow's PL/SQL procedures on the real Oracle database, so the business rules stay in PL/SQL.

## 5. Planned tables

| Table | Purpose | Main columns |
|-------|---------|--------------|
| BRANCHES | Places where cars are picked up and returned | branch_id (PK), branch_name, district, phone |
| CAR_CATEGORIES | Car groups and their prices | category_id (PK), category_name, hourly_rate, daily_rate, weekly_rate |
| CARS | Each car in the fleet | car_id (PK), plate_no (UNIQUE), make, model, car_year, fuel_type, category_id (FK), branch_id (FK), status |
| CUSTOMERS | People who rent cars | customer_id (PK), full_name, national_id_or_passport (UNIQUE), phone, email, licence_no |
| BOOKINGS | Each rental | booking_id (PK), customer_id (FK), car_id (FK), start_time, end_time, rental_unit (HOUR/DAY/WEEK), total_amount, status |
| PAYMENTS | Money received for bookings | payment_id (PK), booking_id (FK), amount, method (MOMO/AIRTEL/CASH/CARD), reference_no, paid_at |
| MAINTENANCE | Car service records, so cars under repair are not rented | maintenance_id (PK), car_id (FK), start_date, end_date, cost, description |
| PUBLIC_HOLIDAYS | Rwanda public holidays, used by the business rules | holiday_date (PK), holiday_name |
| AUDIT_LOG | Record of every change to key tables | audit_id (PK), table_name, action, done_by, done_at, status, details |

Main rules (constraints): end_time must be after start_time, amounts must be above zero, and status and method columns only accept listed values (CHECK constraints).

## 6. Planned PL/SQL features

| Feature | How it will be used |
|---------|--------------------|
| **Procedures** | `make_booking`, `cancel_booking`, `return_car`, `record_payment` |
| **Functions** | `calc_rental_price` (price for hour, day, or week), `is_car_available`, `customer_balance` |
| **Cursors** | Loop through bookings to build the monthly income report and the list of late returns |
| **Packages** | `rental_pkg` (booking and payment logic) and `report_pkg` (owner reports) |
| **Triggers** | Block double bookings; update car status when a car is rented or returned; write to AUDIT_LOG |
| **Compound trigger** | Audit all changes on BOOKINGS and PAYMENTS in one place |
| **Business rule** | Block changes to data on weekdays and on public holidays (using PUBLIC_HOLIDAYS) as the course requires, with every blocked try saved in AUDIT_LOG |
| **Exception handling** | Custom errors such as "car not available" and "payment more than amount due" |
| **Window functions** | `RANK()` for the most rented cars, `SUM() OVER` for running income, `LAG()` to compare months |
| **Sequences and indexes** | Automatic IDs and faster searches on bookings by car and date |

## 7. Project folders

```
docs/research/       Research log and sources
docs/proposal/       Project proposal
docs/presentation/   Presentation slides
docs/business_process/  Phase I: process diagram (PDF) and explanation
docs/design/          Phase II: normalization, ERD and data dictionary
study/                Study notes, summaries and editable .drawio files (not deliverables)
data/                Dataset and data source notes
```

Later phases will add more folders (for example, SQL scripts).

## Phase I – Business Process Modeling

**Selected process: Car Rental Process, from request to return.** A customer requests a car. The booking officer collects the customer's details and the rental manager checks if the car is available. If it is not, the booking officer suggests another car or date, and the customer agrees or refuses. If it is available, the rental manager saves the booking and marks the car as reserved. The customer pays the deposit or rental fee, the accountant processes it by MoMo or bank, and the rental manager records the payment. The booking officer hands over the keys, the customer uses and returns the car, and the car inspector checks it for damage or late return. Extra charges are added if needed, and the rental manager closes the rental and updates the car.

The diagram is a UML activity diagram with five swimlanes (Customer, Booking Officer, Rental Manager, Accountant, Car Inspector). Dashed arrows link activities to the database tables (CARS, BOOKINGS, PAYMENTS) to show where data is read, saved or updated.

| Item | Link |
|------|------|
| Modeling tool | draw.io (diagrams.net), UML activity diagram with swimlanes |
| Published diagram | [Open the diagram in draw.io](https://viewer.diagrams.net/?lightbox=1&nav=1&title=RentalFlow_Car_Rental_Process.drawio#R7V1Zc6O4Fv41qep5sAshNj9m6a1m0kkl03U79%2BWWDLLNDUa%2BICd2%2F%2FqR2AwCL7FZhK%2B7pjIgQML6js45OhtX8Ha%2BmrgevlKVGQnpFby7UlW0WAwdF00DNA%2BHPqasiV1foCkO4xsAb4Gfr5Rr1s7%2Fg7fJ%2FezER3Mc3%2FbInhiA%2BGnXidtu%2F3RC8ttcKv%2F%2BrN759%2Bbg28u72Fva53z1NUCL2T1xsMdanFUyumVYcafOOmkBihm3TIN0ILBpeHZ%2FJ28ElKR16TqFH6MqlBCPuotio018H9u00IaCgLwXb5sQrzgqn6tSw7ONvHLrv1yHzuJWS1c27d%2BwO53R7PclV%2BYovTlpCGfIIe%2B5pvJEptMZEEK3Xt7M%2BS32vBxgyThX6pePP5v9zAD79PTu7hbL9%2FFPFNgA%2FfrvyMNfJ5YxqBgjaQrpOp3v8N2de8hnZzczEri%2FiU%2BRxy6xYW7eZy7Fzwtk83vfGcHxm%2BicXwbsMKQooAkF8de6iTt%2FQ94y6fwJ896%2BeAwGTgoB%2B3uL%2BN%2F4AjsYL0PXx2GYPIoDildbVtKu6fiKyRzTYM0Xa546FCOZ1fcNLQE9JZlkpHTm18VTlFDyNOv7UHjYPQlC20muBOHLSH8wnzVz%2FPTizX9%2Bu8OB%2BTTQG4awhNjtMqTs5wYN4aFVwKFZRTi09uH4GChWGZRd4OWRogF5zfiaKiynGVrw%2B%2BarKeftwwlbNvaMLbFhtND%2Bo26Bc4EDl80IwwzesbdnjBo%2FbprKEDcDLSwjC4u4QgFXXTZcgXI0sAFZ%2Bg52EiT3LLrk5hxI1WvxCf9viZnmweaIC1zOOA2PvdeN476xwyk%2F%2FETXC66ikEl6yy2X%2Foji%2BGjh2q%2FLxR%2Fpk2zKcg83QwlVLFctkgIARVoA0q3xUTw0dkrayodpA%2FvONVeM2JntoTB07UpySBi2gydo6dG%2F0Bh7N8h%2BnUaXb4lHOJ3E2tONx68%2BIsdx%2FWn0nKpoGZ6MWUwxPYDOBZ5wIuyphhZgD1H3rThtOVrQd2B9yCtsXuSRuD7dEJWhDVPtd12UJOlQIVkGNk4eO4yy9owJBN1BHDHG4ogRE4rO5rp1Xqj2dwGcGV0Do0hjZvNULYwIzHMha02TS8Q%2FIk5uDl6Q0KXJPOZ2RxOMO5PRmrGbtXUvow3JwPwZ4lQJU5DvRDyDLgOf%2Fw4OLuFHdMZvcpY4U9M6wtccSY%2BvfqoMijjjARTUibDCK5f%2B4r0OFd1Mzl%2F49aE%2BspLzu1UyUHSyTk5kEHMJFQ2U4QiM6pF8bN4jdpj2s%2BDyJfxYL9tlmqIIYtQ4Rloe3n9mmPyoOGb3xzNxkgwfCVusUfNagzgDI%2BVc1AajbTPcDSGvnFuoysNk4toy2eMy5VAiww08UC4YbRlubMxZKOemmQknUghs4nnca8KOMkMrU%2F8ocr1QGmsMlA9g81hNwLjsRiWWyeI%2BU%2BtUZIqvM2p%2Fo22di8SEmlws%2BXk5naaMmLA9WJDt1CKvZHM7Mbif%2F0J9t4Gne%2F4LjVP5776dGOx0J%2Baz2f2VdBudxPswU0%2FPN%2Fuw6Gyd25X9yh3Hj6n6Abu3%2FVZ6KNc2T1FGZkMWTlVYAAA0znmhsFcxzobxmoX4HDROl9Ohzk1YoTKxZR8trOICRJ479fnqZB1GrmbOO10bedfJhbnrOLyPmwCH7u%2FkVfgSSLQI1rl%2Bc6XfsRbXZzzZpX%2FjFU16r1Xz2oQ1KGgaYFyjsl25knLLxjBqXzZpT2QyCXHfLPB606JEk8GopwwtCHNSAQyBYfbIqMeotg9WPV2QHANVqdWqJ%2FZvdLpB0a3i21iNi0nx9%2Bvq2Zj0VLk2KLczbL%2FmY3hCLkNTfxGT5jRA9saQNIv%2FR94imfaK12EUqFswLLVlThLivExToBn5HEuwj%2BYkzx2jN%2BI6T2RJ4yvgXEMeLG03CdXP6MQRB2cTyWMCuRjdtcMZF9PzgyiqccbnNayKbAxxbDKPrDQRa5sjNvvYR77NeaLLQx59jNmg8sU3Atmd66bWRx6YWWqUoV6w1ewx1BxoczHhxWa%2FN%2BJxpFcqoXX50cX%2Bs0DxjpwCYty61UJQqbXbIddfWdS2Hz2LpLtHPmMsQVM2%2Fo%2B70aEin5f10MQWs4MtkYLekMukguu5dC2Nq1w%2BuQ6OzlwwL67ymt0arUsOdY%2BBqLeC4wQiDmZkPl6GB6Sz8vy7737oOngbR%2FoeiuyIj%2FKlGXZkldmRIFJEuOXjRlA9GjcauYLyAFXhF2dUpkzGJ5HaMHE9T2j6gK%2BqwNRKJPCDtBYnYAhhAh3kKX8QbdBH2fN%2FZFeDRtsSSRzxfOxqmnJurO0Fh53xNjF4Xr4YVA3ItTt6RlGEcS6OeJwFjX%2Bao2CzcwpwiIO3yEra0bZJ3ZdQKAG88FTZtTcuAciQbFSIVDP1PoUkaIrVh5AEUU2rOyRhS8p5Q90PgNppzAO0BHOw0nzQQ2kKzmYfbShyCbEnbJPAiV5oPcfpbEqQDavKZ541LrurfkUttMCqSmEL5%2BMqgpI5IzwSxhl9iUcpDsBaLuLUkVjV7soroUJddv3aNC7cS%2B4yM1AXNK3mszCAJuz7S2P2l3%2BZx5N3XMSvujogo%2F1nyllO0RZ0xU0o%2FF%2FJcMSuTCbJFWlqAZaBl9Ad3nrxzWvbZqyJoqb04CqX0r44BUM%2BYDTjwKUF2qriFBA7qmG72caUwxnvH%2B4fsgpPN8h%2FlS1oUdvjHJAAeOtYHQLoFyWiDSVCzFABauM6hKHuGbK3KoSunMDn6o56yDibEi5tzu0mS6%2FD0AcRdfmYla4fj94l9kHwD5piaSnpikfro5Nl0z4HUsoPOk5s1fNprT3yH5lwV8lxafxHhugrHdXr4LGsWvqvy78jMvJSsHsDRlPrXGNSjFEvFeRq53SffNOKqhu9SN4R5Cg0lJqzd5Tq1JWOknfE%2Buzs9w6V3D%2B1hQLxoofmbLgNHLX%2BdZoonsn1wwW2KWnI4aIekc1jybf%2FMA61kqUwNm0l%2Bx7DlpXFxk7HbrOR9Mk8xtF1LytAvRi8mvCaKe2nhyrnmuVjWCewrBoNXndozuk7qQ3pxQ7%2BpJZ%2FdyavEu4SFhVQjgfwEhQvGr0AEKsvSWf1MvWzA7w7I2epaoiMWRCHfBcKHGjQVIF0SkrPzZy8cJ%2FRVJlWKMTI6s1%2FX01MH9PO5ktUOqxxIUnhGfiI9e7oissHFvJJa4DKYh%2B0dKMP9kFzZBQrkdecuyL2r8GafRulb%2FB0WjvIEBR2E%2BqN564YZxsNoZ1Y2DrluH0ubB0QyjgP8bdpHvH3BNEUuX47Fa4Zyx5B41LgOrclqlNDTi0iF5f%2FUWJXgyPQB7dc6TswSs1ZnUAsHtL8CAbo2PVX7erLfj%2BwGjfUilOiQ0aSev%2Fk8cRdDdY4HCzQert9TFbLjigADw6GYNMkMKVtETq6VeJF6eoqOBaNA6w5AlBb0GBCYBDgyTLEW1I62kwnOWKGjZ0TDIUSoMDamk9SZWGrYX7juR3QFd31KZH4Llnpf0J8%2Buz%2Bjrwcea3WwxPaIHgaVPaBZ7UCXqSA7V8dH1KnqlUi5TBbh1CzGBxk6qhFjUy%2FrpW3m5TZSBnSSo2rBoSc8cBGQVheW9dPz%2BUAkoRV2WvPZVAEcL%2BPbxyD9tc4a8hU34clZd2krr8wWR%2FZekmGBYcuELBzLQBDYGSZhT%2B3GkYVq8FQ6pxrXhio%2FInZh4c%2Fv%2F%2F4elbzDYEU812lJz1ev9x%2F%2FvH3WU23pUkx3Xacmr%2BVvuMsu3GQZtjFmftnx2ugqu5HI2trCg5QAiLAyNkldskC%2BztNGCicZbFo7Lkvruf1RhyXpN3%2B7z5aLctitYRYGJWWaxExcBRiSnsKVFq7TVSgcsK1RcTgBbH9llNlK2KJeG4RsLI3Mq0b0zBkVq8wS2v%2BVGCWyfj2UPMJxRWhgdGsswE4TDwxNpwxuJiMneEAR2WB%2BB%2BbvVD0nQKFS78w%2BaIbW6RhGlUYE0AYf3saRVHt2dfe4q9WfPGijvnlMYpqD316CJDt4T%2BGklocBAtDXslR61FyNPFDwWl1wEJUVW3mBXYaEEIrLKap9ZVN7OyeOLhoVY2uOi6aBmhevjBfsTlnk%2FL5Hw%3D%3D) |
| Diagram (PDF) | [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf) |
| Editable diagram file | [study/RentalFlow_Car_Rental_Process.drawio](study/RentalFlow_Car_Rental_Process.drawio) |
| Explanation document | [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf) |

## Phase II – Data Sourcing, Normalization and Logical Design

The raw dataset is organised into relational tables in Third Normal Form (3NF).

| Item | Link |
|------|------|
| Raw data (as downloaded, anonymised) | [data/raw/CarRentalData.csv](data/raw/CarRentalData.csv) (5,851 records) |
| Dataset card and quality report | [data/dataset_card.md](data/dataset_card.md) |
| Normalization (UNF to 3NF) and field mapping | [docs/design/normalization.md](docs/design/normalization.md) |
| Logical ERD (crow's foot) | [docs/design/erd.png](docs/design/erd.png) (editable: [study/erd.drawio](study/erd.drawio)) |
| Data dictionary | [docs/design/data_dictionary.md](docs/design/data_dictionary.md) |

**Tables (10):** REGION, CITY, MAKE, MODEL, OWNER and CAR come from the raw data. CUSTOMER, BOOKING, PAYMENT and MAINTENANCE come from the Phase I business process and will be filled with generated sample data in Phase IV.

## 8. References

Europcar. (n.d.). *Car hire at Kigali Intl Airport (self drive)*. Retrieved November 18, 2026, from https://www.europcar.co.uk/en-gb/places/car-hire-rwanda/kigali/kigali-intl-airport-self-drive

Hasan, N. A. N., & Mat Nawi, R. (2026). Traveller-friendly vehicle rental web-based application (TWB): A web-based application to optimize business efficiency. *Applied Information Technology and Computer Science, 7*(1), 390-409. https://doi.org/10.30880/aitcs.2026.07.01.021

Kumar, K. (2020). *Cornell car rental dataset* (Version 2) [Data set]. Kaggle. https://www.kaggle.com/datasets/kushleshkumar/cornell-car-rental-dataset

National Institute of Statistics of Rwanda. (2025). *Rwanda statistical yearbook 2025*. https://statistics.gov.rw/sites/default/files/documents/2025-12/RWANDA_STATISTICAL_YEARBOOK_2025.pdf

National Institute of Statistics of Rwanda. (n.d.). *Tourism and transport*. Retrieved November 18, 2026, from https://statistics.gov.rw/statistical-publications/ict-water-sanitation-energy-tourism-and-transport/tourism-transport

Ogbiti, J. T., & Aaron, W. (2024). Development of a web-based car rental management system. *Science World Journal, 19*(3), 797-807. https://doi.org/10.4314/swj.v19i3.27

Oracle. (n.d.). Analytic functions. In *Oracle Database SQL language reference* (Release 19c). Retrieved November 18, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/Analytic-Functions.html

Oracle. (n.d.). Data integrity. In *Oracle Database concepts* (Release 19c). Retrieved November 18, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html

More details on each source: [docs/research/research_log.md](docs/research/research_log.md).
