# Data Dictionary

Diagram: [erd.png](erd.png). PK = primary key, FK = foreign key. Data types are added in Phase IV.

## Tables from the raw data

| Table | Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|---|
| REGION | region_code | Region (state) code, e.g. GA | PK | Yes | Yes |
| | country_code | Country, e.g. US | | Yes | No |
| CITY | city_id | City number | PK | Yes | Yes |
| | city_name | City name, e.g. Atlanta | | Yes | Yes (with region) |
| | region_code | Region of the city | FK → REGION | Yes | No |
| MAKE | make_id | Make number | PK | Yes | Yes |
| | make_name | Brand, e.g. BMW | | Yes | Yes |
| MODEL | model_id | Model number | PK | Yes | Yes |
| | make_id | Brand of the model | FK → MAKE | Yes | No |
| | model_name | Model, e.g. X6 | | Yes | Yes (with make) |
| | vehicle_type | CAR, SUV, MINIVAN, TRUCK or VAN | | Yes | No |
| OWNER | owner_id | Owner number | PK | Yes | Yes |
| | owner_code | Anonymised code, e.g. OWNER_0036 | | Yes | Yes |
| CAR | car_id | Car number | PK | Yes | Yes |
| | model_id | Model of the car | FK → MODEL | Yes | No |
| | owner_id | Owner of the car | FK → OWNER | Yes | No |
| | city_id | City of the car | FK → CITY | Yes | No |
| | model_year | Year made | | Yes | No |
| | fuel_type | GASOLINE, ELECTRIC, HYBRID or DIESEL | | No | No |
| | daily_rate | Price per day (RWF) | | Yes | No |
| | latitude, longitude | Where the car is parked | | Yes | No |
| | rating | Average rating, 1 to 5 | | No | No |
| | review_count | Number of reviews | | Yes | No |
| | trips_taken | Past rentals | | Yes | No |
| | status | AVAILABLE, RESERVED, RENTED or MAINTENANCE | | Yes | No |

## Tables from the business process

| Table | Column | Meaning | Key | Required | Unique |
|---|---|---|---|---|---|
| CUSTOMER | customer_id | Customer number | PK | Yes | Yes |
| | full_name | Full name | | Yes | No |
| | id_number | National ID or passport | | Yes | Yes |
| | phone | Phone (used for MoMo) | | Yes | Yes |
| | email | Email | | No | No |
| | licence_no | Driving licence number | | Yes | Yes |
| | registered_at | When registered | | Yes | No |
| BOOKING | booking_id | Booking number | PK | Yes | Yes |
| | customer_id | Who rents | FK → CUSTOMER | Yes | No |
| | car_id | Which car | FK → CAR | Yes | No |
| | pickup_datetime | Start of rental | | Yes | No |
| | due_datetime | When the car must come back | | Yes | No |
| | actual_return_datetime | When it really came back | | No | No |
| | rental_unit | HOUR, DAY or WEEK | | Yes | No |
| | total_amount | Price (RWF) | | Yes | No |
| | extra_charges | Damage or late fee (RWF) | | No | No |
| | contract_signed_at | When the contract was signed | | No | No |
| | status | RESERVED, ACTIVE, CLOSED, CANCELLED or ARCHIVED | | Yes | No |
| | created_at | When the booking was saved | | Yes | No |
| PAYMENT | payment_id | Payment number | PK | Yes | Yes |
| | booking_id | Booking paid | FK → BOOKING | Yes | No |
| | amount | Amount (RWF) | | Yes | No |
| | payment_type | DEPOSIT, RENTAL_FEE or EXTRA_CHARGE | | Yes | No |
| | method | MOMO, AIRTEL_MONEY or BANK | | Yes | No |
| | transaction_ref | Reference from MoMo or the bank | | Yes | Yes |
| | payment_status | SUCCESS or FAILED | | Yes | No |
| | paid_at | When paid | | Yes | No |
| MAINTENANCE | maintenance_id | Maintenance number | PK | Yes | Yes |
| | car_id | Car repaired | FK → CAR | Yes | No |
| | booking_id | Rental where damage was found | FK → BOOKING | No | No |
| | start_date | Start of repair | | Yes | No |
| | end_date | End of repair | | No | No |
| | description | What was done | | Yes | No |
| | cost | Cost (RWF) | | No | No |

## Relationships (crow's foot)

| Relationship | Cardinality and optionality |
|---|---|
| REGION has CITY | One region has one or many cities. A city has exactly one region. |
| CITY has CAR | One city has zero or many cars. A car has exactly one city. |
| MAKE makes MODEL | One make has one or many models. A model has exactly one make. |
| MODEL is model of CAR | One model has zero or many cars. A car has exactly one model. |
| OWNER owns CAR | One owner has one or many cars. A car has exactly one owner. |
| CUSTOMER makes BOOKING | One customer has zero or many bookings. A booking has exactly one customer. |
| CAR is booked in BOOKING | One car has zero or many bookings. A booking has exactly one car. |
| BOOKING is paid by PAYMENT | One booking has zero or many payments. A payment has exactly one booking. |
| CAR gets MAINTENANCE | One car has zero or many repairs. A repair has exactly one car. |
| BOOKING may lead to MAINTENANCE | A repair may come from zero or one booking. |
