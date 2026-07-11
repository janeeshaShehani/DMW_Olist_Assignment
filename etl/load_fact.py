import pandas as pd
from database import engine
from transform import transform_fact


def load_fact():

    fact = transform_fact()

    # Read dimension tables
    dim_customer = pd.read_sql(
        "SELECT customer_key, customer_id FROM dim_customer",
        engine
    )

    dim_product = pd.read_sql(
        "SELECT product_key, product_id FROM dim_product",
        engine
    )

    dim_seller = pd.read_sql(
        "SELECT seller_key, seller_id FROM dim_seller",
        engine
    )

    dim_time = pd.read_sql(
        "SELECT time_key, date FROM dim_time",
        engine
    )

    dim_time["date"] = pd.to_datetime(dim_time["date"])

    # Lookup surrogate keys
    fact = fact.merge(dim_customer, on="customer_id", how="left")
    fact = fact.merge(dim_product, on="product_id", how="left")
    fact = fact.merge(dim_seller, on="seller_id", how="left")
    fact = fact.merge(dim_time, on="date", how="left")

    # Keep only fact table columns
    fact = fact[
        [
            "order_id",
            "customer_key",
            "product_key",
            "seller_key",
            "time_key",
            "price",
            "freight_value",
            "payment_value",
            "quantity",
        ]
    ]

    # Load into PostgreSQL
    fact.to_sql(
        "fact_orders",
        engine,
        if_exists="append",
        index=False,
        method="multi"
    )

    print(f"Loaded {len(fact)} fact records")


if __name__ == "__main__":
    load_fact()

