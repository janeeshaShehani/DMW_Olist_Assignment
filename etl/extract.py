import pandas as pd
from pathlib import Path

#path to the raw data folder
DATA_PATH = Path("data/raw")

def load_data():


#load all datasets
    data ={
        "customers": pd.read_csv(DATA_PATH / "olist_customers_dataset.csv"),
        "orders": pd.read_csv(DATA_PATH / "olist_orders_dataset.csv"),
        "order_items": pd.read_csv(DATA_PATH / "olist_order_items_dataset.csv"),
        "payments": pd.read_csv(DATA_PATH / "olist_order_payments_dataset.csv"),
        "products": pd.read_csv(DATA_PATH / "olist_products_dataset.csv"),
        "sellers": pd.read_csv(DATA_PATH / "olist_sellers_dataset.csv"),
        "reviews": pd.read_csv(DATA_PATH / "olist_order_reviews_dataset.csv"),
        "geolocation": pd.read_csv(DATA_PATH / "olist_geolocation_dataset.csv"),
        "translation": pd.read_csv(DATA_PATH / "product_category_name_translation.csv")
    }
    

    return data
