import pandas as pd
import pyarrow

print(pd.__version__)
print(pyarrow.__version__)

orders = pd.DataFrame({
    'order_id': [1, 2, 3, 4, 5],
    'customer': ['ALFKI', 'ANATR', 'ALFKI', 'ANTON', 'ANATR'],
    'amount': [120.5, 80.0, 45.25, 300.0, 60.75]
})
print(orders.head())
print(orders.describe())
print(orders[orders['amount'] > 100])
print(orders.groupby('customer')['amount'].sum())

# Laptop load
df = pd.read_parquet(r'C:\Users\Admin\Downloads\plan-data\taxi\yellow_tripdata_2025-01.parquet')
zones = pd.read_csv(r'C:\Users\Admin\Downloads\plan-data\taxi\taxi_zone_lookup.csv')

# Online Colab load alternative:
# df = pd.read_parquet('yellow_tripdata_2025-01.parquet')
# zones = pd.read_csv('taxi_zone_lookup.csv')

print(df.shape)
print(zones.shape)
print(df.columns.tolist())
print(df.head())
print(df.dtypes)
print(df.describe())

# Deliberate error cell in notebook:
# df['driver_name']  # KeyError

print('before', df.shape)
df = df[df['fare_amount'] > 0]
print('after', df.shape)

print(df.groupby('payment_type')['fare_amount'].agg(['count', 'mean', 'sum']))
print(zones.head())
print(zones['LocationID'].is_unique)

df = df.merge(zones, left_on='PULocationID', right_on='LocationID', how='left')
print(df.shape)
print(df['Borough'].isna().sum())
print(df.groupby('Borough')['fare_amount'].agg(['count', 'mean']).sort_values('count', ascending=False))
