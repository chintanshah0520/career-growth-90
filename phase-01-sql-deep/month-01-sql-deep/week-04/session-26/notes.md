# Session 26 — Python first contact, pandas NYC taxi
Plan date: Sat 2 Jan 2027
Started: Fri 1 Jan 2027
Route used: Laptop VS Code mostly

## Data load
File load only, no database load.
yellow_tripdata_2025-01.parquet, 59,158,238 bytes
taxi_zone_lookup.csv, 12,331 bytes
Path: C:\Users\Admin\Downloads\plan-data\taxi

## Setup
Python 3.15.2
pandas 3.1.2
pyarrow 27.0.0
Install: %pip install pandas pyarrow, owner permission given.
Scripts PATH warning harmless for notebook imports.

## Practical invented orders
Filter amount > 100: order 1 ALFKI 120.5, order 4 ANTON 300.0.
Groupby customer sum: ALFKI 165.75, ANATR 140.75, ANTON 300.00.

## Taxi results
Loaded shape: 3,475,226 rows, 20 columns.
Extra columns: Airport_fee, cbd_congestion_fee.
Zones shape: 265 rows, 4 columns. LocationID unique True.
Deliberate error: KeyError driver_name, column does not exist.
fare_amount > 0: 3,475,226 -> 3,329,710, removed 145,516.
Payment type 1 most trips 2,444,292, mean fare 18.01.
Payment type 4 highest mean fare 43.65, 38,787 trips.
Merged shape: 3,329,710 rows, 24 columns.
Borough missing NaN: 1,285.
Manhattan most trips 2,968,233, mean fare 14.79.
EWR highest mean fare 85.27, 366 trips.

## Lessons
Pandas runs line by line immediately.
Filter returns new DataFrame; assign back df = df[...] to keep change.
.where() keeps all rows and puts NaN where condition false.
Boolean filter products[products['price'] > 20] removes failing rows.
Groupby drops NaN group keys by default.

## Shutdown note
Done: practical, self-study Q1/Q2.
Stuck: .where() vs boolean filter, corrected.
Next: save notebook/files, commit, push, Done.
