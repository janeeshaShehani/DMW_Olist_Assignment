from extract import load_data
import pandas as pd

data = load_data()

def transform_customer():
    customer = data["customers"].copy()
    customer = customer.drop_duplicates()
    customer = customer.reset_index(drop=True)
    return customer

def transform_seller():
    seller = data["sellers"].copy()
    seller = seller.drop_duplicates()
    seller = seller.reset_index(drop=True)
    return seller

def transform_product():
    product = data["products"].copy()
    translation = data["translation"].copy()
    product = product.merge(
        translation,
        on="product_category_name",
        how="left"
    )
    product["product_category_name_english"] = (
        product["product_category_name_english"]
        .fillna("Unknown Category")
    )
    return product


def transform_time():
    orders = data["orders"].copy()

    # Convert to datetime
    orders["order_purchase_timestamp"] = pd.to_datetime(
        orders["order_purchase_timestamp"]
    )

    # Create a DataFrame with unique dates
    time_df = pd.DataFrame({
        "date": orders["order_purchase_timestamp"].dt.date
    }).drop_duplicates()

    # Convert back to datetime for extracting attributes
    time_df["date"] = pd.to_datetime(time_df["date"])

    # Generate time attributes
    time_df["day"] = time_df["date"].dt.day
    time_df["month"] = time_df["date"].dt.month
    time_df["quarter"] = "Q" + time_df["date"].dt.quarter.astype(str)
    time_df["year"] = time_df["date"].dt.year
    time_df["week"] = time_df["date"].dt.isocalendar().week.astype(int)
    time_df["weekday"] = time_df["date"].dt.weekday + 1
    time_df["month_name"] = time_df["date"].dt.month_name()
    time_df["is_weekend"] = time_df["date"].dt.weekday >= 5

    return time_df

def transform_fact():
    orders = data["orders"].copy()
    order_items = data["order_items"].copy()
    payments = data["payments"].copy()

    # Convert purchase timestamp
    orders["order_purchase_timestamp"] = pd.to_datetime(
        orders["order_purchase_timestamp"]
    )

    # Merge Orders + Order Items
    fact = orders.merge(
        order_items,
        on="order_id",
        how="inner"
    )

    # Merge Payments
    fact = fact.merge(
        payments[["order_id", "payment_value"]],
        on="order_id",
        how="left"
    )

    # Quantity
    fact["quantity"] = 1

    # Date only (for joining with DIM_TIME)
    fact["date"] = fact["order_purchase_timestamp"].dt.normalize()

    return fact

if __name__ == "__main__":
    customer = transform_customer()
    print("Customer Dimension")
    print(customer.head())

    seller = transform_seller()
    print("\nSeller Dimension")
    print(seller.head())

    product = transform_product()
    print("\nProduct Dimension")
    print(product.head())

    time = transform_time()
    print("\nTime Dimension")
    print(time.head())

    fact = transform_fact()

    print("\nFact Table Preview")
    print(fact.head())

    print(f"\nRows: {len(fact)}")