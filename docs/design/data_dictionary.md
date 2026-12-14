# Data Dictionary (Phase IV, final Oracle design)

Diagram: [erd.png](erd.png) (source: [study/erd_final.drawio](../../study/erd_final.drawio)). Scripts: [database/ddl](../../database/ddl/).

All tables are in tablespace `rentalflow_data`, and all indexes in `rentalflow_idx`. Every constraint has its own name: `pk_`, `fk_`, `uq_`, `ck_`, and `nn_` for NOT NULL. There are no many-to-many relationships, so no junction table is needed.

## Key choices for all tables

- **Surrogate keys** (numbers from a sequence) are used for most tables, because names can change or repeat (for example, 40 city names exist in two regions).
- **Two exceptions:**
  - REGION uses its natural 2-letter code (`GA`), which is short and never changes.
  - CAR uses the record number of the raw file, so every car can be traced back to its line in the CSV.
- **3NF:** every non-key column depends only on its table's key (see [normalization.md](normalization.md)).

---

## REGION
**Purpose:** a region (US state in the data) where cars are offered. **3NF:** the country depends on the region, so it was moved here out of CAR (transitive dependency). **Key:** natural code.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| region_code | VARCHAR2(2) | No | PK, CK 2 capital letters | Short fixed code, e.g. GA |
| country_code | VARCHAR2(2) | No | CK 2 capital letters, DEFAULT 'US' | Every raw row is in the US |

## CITY
**Purpose:** a city inside a region. **3NF:** the city name and region describe a place, not a car (transitive dependency removed from CAR). **Key:** surrogate, because a city name alone is not unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| city_id | NUMBER(10) | No | PK, DEFAULT seq_city | Surrogate key |
| city_name | VARCHAR2(60) | No | UQ with region_code, CK no extra spaces | Name, e.g. Atlanta. Trimmed in cleaning. |
| region_code | VARCHAR2(2) | No | FK → REGION, UQ with city_name | The same name in two regions = two cities |

## CAR_MAKE
**Purpose:** a car brand. **3NF:** the make name repeated for every model, so it has its own table. **Key:** surrogate. The name is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| make_id | NUMBER(10) | No | PK, DEFAULT seq_make | Surrogate key |
| make_name | VARCHAR2(40) | No | UQ | One spelling per brand, e.g. Mercedes-Benz |

## CAR_MODEL
**Purpose:** a model of a make, with its body type. **3NF:** the body type depends on the model, not on the car (transitive dependency removed from CAR). **Key:** surrogate. The make and the name together are unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| model_id | NUMBER(10) | No | PK, DEFAULT seq_model | Surrogate key |
| make_id | NUMBER(10) | No | FK → CAR_MAKE, UQ with model_name | Brand of the model |
| model_name | VARCHAR2(60) | No | UQ with make_id | Two makes may use the same model name |
| vehicle_type | VARCHAR2(10) | No | CK in (CAR, SUV, MINIVAN, TRUCK, VAN) | Only known body types |

## CAR_OWNER
**Purpose:** a person or company whose cars the business rents out. **3NF:** the owner repeated for many cars. **Key:** surrogate. The code is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| owner_id | NUMBER(10) | No | PK, DEFAULT seq_owner | Surrogate key |
| owner_code | VARCHAR2(12) | No | UQ, CK pattern OWNER_9999 | Anonymised code only |

## CAR
**Purpose:** one car that can be rented (the centre of the design). **3NF:** only facts about the car itself, plus foreign keys. **Key:** the raw record number.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| car_id | NUMBER(10) | No | PK | Raw record number. New cars use seq_car (from 10001). |
| model_id | NUMBER(10) | No | FK → CAR_MODEL | Every car has a model |
| owner_id | NUMBER(10) | Yes | FK → CAR_OWNER (SET NULL) | Nullable, so the car stays if its owner leaves |
| city_id | NUMBER(10) | No | FK → CITY | Where the car is offered |
| model_year | NUMBER(4) | No | CK 1950 to 2030 | Rejects impossible years (oldest real car is 1955) |
| fuel_type | VARCHAR2(10) | Yes | CK in (GASOLINE, ELECTRIC, HYBRID, DIESEL) | Null for the 75 cars with no fuel in the data |
| daily_rate | NUMBER(12,2) | No | CK > 0 | Price per day in RWF (USD × 1,478) |
| latitude | NUMBER(5,2) | No | CK -90 to 90 | Valid map position (rounded to about 1 km) |
| longitude | NUMBER(6,2) | No | CK -180 to 180 | Valid map position |
| rating | NUMBER(3,2) | Yes | CK 1 to 5 | Null when there are no reviews yet |
| review_count | NUMBER(6) | No | CK 0 to trips_taken, DEFAULT 0 | Cannot have more reviews than trips |
| trips_taken | NUMBER(6) | No | CK >= 0, DEFAULT 0 | Past rentals before RentalFlow |
| status | VARCHAR2(12) | No | CK in (AVAILABLE, RESERVED, RENTED, MAINTENANCE), DEFAULT 'AVAILABLE' | A new car is ready to rent |

## CUSTOMER
**Purpose:** a person who rents a car (Phase I process). **3NF:** every column is about the customer. **Key:** surrogate. The ID number, phone and licence are unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| customer_id | NUMBER(10) | No | PK, DEFAULT seq_customer | Surrogate key |
| full_name | VARCHAR2(100) | No | NOT NULL | Needed on the contract |
| id_number | VARCHAR2(16) | No | UQ, CK 16 digits | Rwandan national ID has 16 digits |
| phone | VARCHAR2(13) | No | UQ, CK +2507[2389] + 7 digits | Rwandan mobile number, used for MoMo |
| email | VARCHAR2(100) | Yes | CK simple email pattern | Optional contact |
| licence_no | VARCHAR2(20) | No | UQ | One licence per person |
| registered_at | DATE | No | DEFAULT SYSDATE | Filled automatically |

## BOOKING
**Purpose:** one rental of one car by one customer. **3NF:** every column describes this rental. **Key:** surrogate.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| booking_id | NUMBER(10) | No | PK, DEFAULT seq_booking | Surrogate key |
| customer_id | NUMBER(10) | No | FK → CUSTOMER (NO ACTION) | Who rents |
| car_id | NUMBER(10) | No | FK → CAR (NO ACTION) | Which car |
| pickup_datetime | DATE | No | NOT NULL | Start of the rental (date and time) |
| due_datetime | DATE | No | CK > pickup_datetime | A rental must end after it starts |
| actual_return_datetime | DATE | Yes | CK > pickup_datetime | Null until the car comes back |
| rental_unit | VARCHAR2(5) | No | CK in (HOUR, DAY, WEEK) | Flexible rental time |
| total_amount | NUMBER(12,2) | No | CK > 0 | Price in RWF |
| extra_charges | NUMBER(12,2) | No | CK >= 0, DEFAULT 0 | Late or damage charges |
| contract_signed_at | DATE | Yes | none | Null until pickup |
| status | VARCHAR2(10) | No | CK in (RESERVED, ACTIVE, CLOSED, CANCELLED, ARCHIVED), DEFAULT 'RESERVED' | Life cycle of a booking |
| created_at | DATE | No | DEFAULT SYSDATE | When the booking was saved |

## PAYMENT
**Purpose:** one payment try for a booking. **3NF:** every column describes this payment. **Key:** surrogate. The transaction reference is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| payment_id | NUMBER(10) | No | PK, DEFAULT seq_payment | Surrogate key |
| booking_id | NUMBER(10) | No | FK → BOOKING (NO ACTION) | Payments are money history |
| amount | NUMBER(12,2) | No | CK > 0 | No zero or negative payments |
| payment_type | VARCHAR2(12) | No | CK in (DEPOSIT, RENTAL_FEE, EXTRA_CHARGE) | What is paid for |
| method | VARCHAR2(12) | No | CK in (MOMO, AIRTEL_MONEY, BANK) | Payment channel |
| transaction_ref | VARCHAR2(30) | No | UQ | The same MoMo or bank reference cannot be recorded twice |
| payment_status | VARCHAR2(7) | No | CK in (SUCCESS, FAILED), DEFAULT 'SUCCESS' | Failed tries are kept too |
| paid_at | DATE | No | DEFAULT SYSDATE | When it was paid |

## MAINTENANCE
**Purpose:** one repair or service of a car. **3NF:** every column describes this repair. **Key:** surrogate.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| maintenance_id | NUMBER(10) | No | PK, DEFAULT seq_maintenance | Surrogate key |
| car_id | NUMBER(10) | No | FK → CAR (CASCADE) | The car repaired |
| booking_id | NUMBER(10) | Yes | FK → BOOKING (SET NULL) | Rental where the damage was found. Null for routine service. |
| start_date | DATE | No | NOT NULL | Start of the repair |
| end_date | DATE | Yes | CK >= start_date | Null while the car is in repair |
| description | VARCHAR2(200) | No | NOT NULL | What was done |
| cost | NUMBER(12,2) | Yes | CK > 0 | Known at the end of the repair |

---

## Referential actions

| Rule | Oracle support | What happens to the child rows | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | They are deleted together with the parent. | When a child has no meaning without its parent, like a repair record of a car that no longer exists. |
| ON DELETE SET NULL | Supported (FK column must be nullable) | They stay, but their foreign key becomes NULL. | When the child must be kept but the link is optional, like a car whose owner leaves. |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). RESTRICT is not supported in Oracle. | Nothing happens: the parent cannot be deleted while it has children (ORA-02292). | When the history must never be lost, like bookings and payments. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available. | Avoided by using surrogate keys that never change (see below). |

## Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_city_region | CITY | REGION | NO ACTION | A region with cities must stay |
| fk_car_model_car_make | CAR_MODEL | CAR_MAKE | NO ACTION | A make with models must stay |
| fk_car_car_model | CAR | CAR_MODEL | NO ACTION | A model used by cars must stay |
| fk_car_city | CAR | CITY | NO ACTION | A city with cars must stay |
| fk_car_car_owner | CAR | CAR_OWNER | ON DELETE SET NULL | The car stays on record if the owner leaves |
| fk_booking_customer | BOOKING | CUSTOMER | NO ACTION | Rental history must never be lost |
| fk_booking_car | BOOKING | CAR | NO ACTION | A car with bookings cannot disappear |
| fk_payment_booking | PAYMENT | BOOKING | NO ACTION | Money history must never be lost |
| fk_maintenance_car | MAINTENANCE | CAR | ON DELETE CASCADE | A repair record has no meaning without its car |
| fk_maintenance_booking | MAINTENANCE | BOOKING | ON DELETE SET NULL | The repair stays even if the booking is removed |

## How key updates are handled without ON UPDATE CASCADE

Oracle cannot change a primary key and carry the change to the children automatically. Our keys are surrogate numbers (or the raw record number) with no business meaning, so they never need to change. If a key ever had to change, we would do it in one transaction: insert the parent with the new key, update the children to point to it, then delete the old parent.

## Indexes (all in `rentalflow_idx`)

- **Primary key and unique indexes:** Oracle creates one for every PK and UQ constraint.
- **One index per foreign key (10):** faster joins, and no full lock of the child table when a parent is deleted.
- **Other indexes:**

| Index | Why |
|---|---|
| idx_booking_status_pickup (status, pickup_datetime) | Composite: the booking desk searches by status and date together |
| idx_booking_car_dates (car_id, pickup_datetime, due_datetime) | Composite: checking if a car is free on given dates |
| idx_customer_upper_name (UPPER(full_name)) | Function-based: search a name in any letter case |
| idx_car_status (status) | "Which cars are free" searches |
| idx_payment_paid_at (paid_at) | Monthly payment reports |

## Views

| View | Type | Why |
|---|---|---|
| vw_booking_details | Reporting (6 tables joined), WITH READ ONLY | One readable line per booking; nobody can change data through it |
| vw_monthly_revenue | Summary (GROUP BY month) | Money received each month |
| vw_top_models | Summary (GROUP BY model) | Most rented models, for buying decisions |
| vw_available_cars | Protected, WITH CHECK OPTION | Desk can only see and change cars that stay AVAILABLE |
