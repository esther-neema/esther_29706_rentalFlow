# Dataset Card

**Raw file:** [raw/CarRentalData.csv](raw/CarRentalData.csv) (never edited after it was stored)

## About the data

| Item | Value |
|---|---|
| Name | Cornell Car Rental Dataset (Version 2), by Kushlesh Kumar |
| Source | https://www.kaggle.com/datasets/kushleshkumar/cornell-car-rental-dataset |
| Licence | CC BY 4.0 (free to use for education, with credit) |
| Collected | July 2020, from US car rental listings. Downloaded on 18 November 2026. |
| Format | CSV, comma separated, one header row, 15 columns |
| Size | 5,851 records |
| One record | **One car offered for rent**: its make, model, type, year, fuel, price per day, place, owner, rating, reviews and trips. |

**Anonymisation:** `owner.id` was replaced by a code (`OWNER_0001`, ...) and the coordinates were rounded to about 1 km. Everything else is exactly as downloaded.

**Not in the data:** customers, bookings and payments. These will be sample data in Phase IV.

## Columns

| Column | Meaning | Example |
|---|---|---|
| fuelType | Fuel | ELECTRIC |
| rating | Average rating (1 to 5) | 5 |
| renterTripsTaken | Times rented | 13 |
| reviewCount | Number of reviews | 12 |
| location.city | City | Seattle |
| location.country | Country | US |
| location.latitude / longitude | Where the car is parked | 47.45 / -122.31 |
| location.state | State | WA |
| owner.id | Owner code | OWNER_0001 |
| rate.daily | Price per day (USD) | 135 |
| vehicle.make / model / type / year | The car | Tesla / Model X / suv / 2019 |

## Quality report (not fixed yet, cleaning is in Phase IV)

| Problem | Count |
|---|---|
| Missing fuel type | 75 |
| Missing rating (cars with no reviews yet) | 501 |
| Duplicate rows | 0 |
| Column that could be a primary key | 0 (a new `car_id` is needed) |
| Makes spelled in two ways (`Mercedes-Benz` / `Mercedes-benz`) | 3 |
| Models spelled in two ways (`3 Series` / `3-Series`) | 12 |
| Cities spelled in two ways (`Denver` / `denver `) | 25 |
| City values with extra spaces | 15 |
| City names found in two states (`Arlington` in VA and TX) | 40 |
| Models with two body types (`Subaru Outback`: suv and car) | 6 |
| Rows with more reviews than trips | 2 |
| Cars made before 2000 | 16 |
| Prices of 500 USD or more | 47 |
| Prices in USD that must become RWF | 5,851 |
