import pandas as pd
from sqlalchemy import text
from database import engine
from etl.transform import (
    transform_customer,
    transform_product,
    transform_seller,
    transform_time,
    transform_fact
    )
import config

def load_customer():
    customer = transform_customer()

    customer.to_sql(
        "dim_customer",
        engine,
        if_exists="append",
        index=False,
        method="multi"
    )
    print(f"Loaded {len(customer)} customers")

def load_product():
    product = transform_product()

    # Keep only the columns that exist in DIM_PRODUCT
    product = product[
        [
            "product_id",
            "product_category_name",
            "product_category_name_english",
            "product_weight_g",
            "product_length_cm",
            "product_height_cm",
            "product_width_cm",
        ]
    ]

    product.to_sql(
        "dim_product",
        engine,
        if_exists="append",
        index=False,
        method="multi"
    )

    print(f"Loaded {len(product)} products")


def load_seller():
    seller = transform_seller()

    seller.to_sql(
        "dim_seller",
        engine,
        if_exists = "append",
        index=False,
    )

    print(f"Loaded {len(seller)} sellers")

def load_time():
    try:
        time = transform_time()

        print(time.columns)
        print(time.dtypes)
        print(time.head())

        time.to_sql(
            "dim_time",
            engine,
            if_exists="append",
            index=False
        )

        print(f"Loaded {len(time)} dates")

    except Exception as e:
        import traceback
        traceback.print_exc()

def truncate_dimensions():
    with engine.begin() as conn:
        conn.execute(text("""
            TRUNCATE TABLE
                fact_orders,
                dim_customer,
                dim_product,
                dim_seller,
                dim_time
            RESTART IDENTITY CASCADE;
        """))

def load_fact():

    fact = transform_fact()

    # Load dimensions from PostgreSQL
    customer = pd.read_sql(
        "SELECT customer_key, customer_id FROM dim_customer",
        engine
    )

    product = pd.read_sql(
        "SELECT product_key, product_id FROM dim_product",
        engine
    )

    seller = pd.read_sql(
        "SELECT seller_key, seller_id FROM dim_seller",
        engine
    )

    time = pd.read_sql(
        "SELECT time_key, date FROM dim_time",
        engine
    )

    time["date"] = pd.to_datetime(time["date"])

    # Lookup surrogate keys

    fact = fact.merge(
        customer,
        on="customer_id",
        how="left"
    )

    fact = fact.merge(
        product,
        on="product_id",
        how="left"
    )

    fact = fact.merge(
        seller,
        on="seller_id",
        how="left"
    )

    fact = fact.merge(
        time,
        on="date",
        how="left"
    )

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
            "quantity"
        ]
    ]

    fact.to_sql(
        "fact_orders",
        engine,
        if_exists="append",
        index=False,
        method="multi"
    )

    print(f"Loaded {len(fact)} fact records")

if __name__ == "__main__":

    print("Cleaning existing data...")
    truncate_dimensions()

    print("Loading Dimensions...\n")

    load_customer()
    load_product()
    load_seller()
    load_time()
    load_fact()

    print("\nDimension loading completed.")