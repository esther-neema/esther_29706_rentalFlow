# Normalization: Raw CSV to 3NF

The same 5 real cars are used at every step (rows 43, 90, 105, 91 and 103 of [the raw file](../../data/raw/CarRentalData.csv)).

## UNF (the raw data)

| fuelType | rating | trips | reviews | city | country | lat | long | state | owner.id | rate | make | model | type | year |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GASOLINE | 5 | 2 | 2 | Atlanta | US | 33.89 | -84.45 | GA | OWNER_0036 | 200 | BMW | 7 Series | car | 2018 |
| GASOLINE | 5 | 2 | 2 | Atlanta | US | 33.89 | -84.45 | GA | OWNER_0036 | 120 | Chevrolet | Camaro | car | 2019 |
| GASOLINE | 4.89 | 11 | 9 | Atlanta | US | 33.89 | -84.45 | GA | OWNER_0036 | 150 | BMW | X6 | suv | 2018 |
| GASOLINE | 5 | 39 | 31 | Atlanta | US | 33.88 | -84.46 | GA | OWNER_0062 | 65 | Mercedes-Benz | C-Class | car | 2016 |
| GASOLINE | 4.97 | 41 | 34 | Atlanta | US | 33.88 | -84.46 | GA | OWNER_0062 | 35 | Ford | Fiesta | car | 2015 |

**Problems:** no primary key, four nested groups in one row (location, owner, rate, vehicle), and the same values repeated ("Atlanta, GA, US" in 96 rows, "BMW" in 456).

## 1NF

Add a primary key **car_id** (the row number, because no column is unique). Every cell already holds one value, and no row has a list inside it.

| car_id | fuel | rating | trips | reviews | city | region | country | lat | long | owner_code | rate | make | model | type | year |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 43 | GASOLINE | 5 | 2 | 2 | Atlanta | GA | US | 33.89 | -84.45 | OWNER_0036 | 200 | BMW | 7 Series | car | 2018 |
| 90 | GASOLINE | 5 | 2 | 2 | Atlanta | GA | US | 33.89 | -84.45 | OWNER_0036 | 120 | Chevrolet | Camaro | car | 2019 |
| 105 | GASOLINE | 4.89 | 11 | 9 | Atlanta | GA | US | 33.89 | -84.45 | OWNER_0036 | 150 | BMW | X6 | suv | 2018 |
| 91 | GASOLINE | 5 | 39 | 31 | Atlanta | GA | US | 33.88 | -84.46 | OWNER_0062 | 65 | Mercedes-Benz | C-Class | car | 2016 |
| 103 | GASOLINE | 4.97 | 41 | 34 | Atlanta | GA | US | 33.88 | -84.46 | OWNER_0062 | 35 | Ford | Fiesta | car | 2015 |

## 2NF

**No change.** A partial dependency needs a key of two or more columns, and our key `car_id` is one column. The table and its 5 rows stay the same as in 1NF.

## 3NF

Remove columns that depend on another non-key column (transitive dependencies).

| Split | Dependency removed (one sentence) | New table and rows |
|---|---|---|
| REGION | Transitive: the country depends on the region, not on the car (`car_id → region → country`). | (GA, US) |
| CITY | Transitive: the city name and region describe the place, not the car (`car_id → city → region`). | (11, Atlanta, GA) |
| MODEL | Transitive: the body type depends on the model, not on the car (`car_id → model → type`). | (39, 20, 7 Series, car), (54, 15, Camaro, car), (74, 20, X6, suv), (52, 5, C-Class, car), (29, 3, Fiesta, car) |
| MAKE | Repeated value: the make name repeats for every model of the make (`model → make`). | (20, BMW), (15, Chevrolet), (5, Mercedes-Benz), (3, Ford) |
| OWNER | Repeated value: one owner has many cars. | (36, OWNER_0036), (62, OWNER_0062) |

**CAR** keeps only facts about the car, plus foreign keys:

| car_id | model_id | owner_id | city_id | year | fuel | rate | lat | long | rating | reviews | trips |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 43 | 39 | 36 | 11 | 2018 | GASOLINE | 200 | 33.89 | -84.45 | 5 | 2 | 2 |
| 90 | 54 | 36 | 11 | 2019 | GASOLINE | 120 | 33.89 | -84.45 | 5 | 2 | 2 |
| 105 | 74 | 36 | 11 | 2018 | GASOLINE | 150 | 33.89 | -84.45 | 4.89 | 9 | 11 |
| 91 | 52 | 62 | 11 | 2016 | GASOLINE | 65 | 33.88 | -84.46 | 5 | 31 | 39 |
| 103 | 29 | 62 | 11 | 2015 | GASOLINE | 35 | 33.88 | -84.46 | 4.97 | 34 | 41 |

The fuel type stays in CAR, because cars of the same model can use different fuels (83 models do).

**Result:** 6 tables from the data: REGION, CITY, MAKE, MODEL, OWNER and CAR. Four more come from the Phase I process: CUSTOMER, BOOKING, PAYMENT and MAINTENANCE. That makes **10 tables** in total (see the [ERD](erd.png)).

## Field mapping (cleaning checklist for Phase IV)

| Raw field | Goes to | Conversion or cleaning |
|---|---|---|
| (none) | CAR.car_id | New key (row number) |
| fuelType | CAR.fuel_type | 75 empty become NULL |
| rating | CAR.rating | Text to NUMBER. 501 empty become NULL |
| renterTripsTaken | CAR.trips_taken | Text to NUMBER |
| reviewCount | CAR.review_count | Text to NUMBER. Fix the 2 rows with more reviews than trips |
| location.city | CITY.city_name | Trim spaces, one spelling per city |
| location.state | REGION.region_code | None |
| location.country | REGION.country_code | None |
| location.latitude | CAR.latitude | Text to NUMBER |
| location.longitude | CAR.longitude | Text to NUMBER |
| owner.id | OWNER.owner_code | None (already anonymised) |
| rate.daily | CAR.daily_rate | Text to NUMBER, then USD to RWF |
| vehicle.make | MAKE.make_name | One spelling per make |
| vehicle.model | MODEL.model_name | One spelling per model |
| vehicle.type | MODEL.vehicle_type | Upper case. For the 6 models with two types, keep the most common |
| vehicle.year | CAR.model_year | Text to NUMBER |

**Dropped fields:** none.
