# Q1 Question:
# Build DataFrame 6 products, columns name, category, price.
# At least two categories, at least two prices over 20.
# a) Show only products over 20.
# b) Average price per category.
# c) Sort price high to low, top 2.

import pandas as pd

products = pd.DataFrame({
    'name': ['product1', 'product2', 'product3', 'product4', 'product5', 'product6'],
    'category': ['category1', 'category1', 'category2', 'category2', 'category3', 'category3'],
    'price': [10, 25, 15, 40, 30, 5]
})

# First attempt A, wrong:
# products.where((products['price'] > 20) & (products['price'].notnull()))
# .where() keeps all rows, failing rows become NaN.

# Q1 Answer A:
print(products[products['price'] > 20])
# product2 category1 25
# product4 category2 40
# product5 category3 30

# Q1 Answer B:
print(products.groupby('category')['price'].agg(['mean']))
# category1 17.5
# category2 27.5
# category3 17.5

# Q1 Answer C:
print(products.sort_values('price', ascending=False).take([0, 1]))
# product4 category2 40
# product5 category3 30

# Q2 Question:
# Exactly 2 lines, pandas filter vs groupby difference.
#
# Q2 Answer:
# Line 1: Filter keeps matching original rows based on condition,
#         one output row per matching record.
# Line 2: Groupby combines rows by selected column value,
#         one output row per group, then sum, mean, count etc.
