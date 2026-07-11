-- create DIM_CUSTOMER table
CREATE TABLE DIM_CUSTOMER (
    customer_key SERIAL PRIMARY KEY,

    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),

    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

-- create DIM_PRODUCT table
CREATE TABLE DIM_PRODUCT (
    product_key SERIAL PRIMARY KEY,

    product_id VARCHAR(50),

    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100),

    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm NUMERIC
);

-- create DIM_SELLER table
CREATE TABLE DIM_SELLER (
    seller_key SERIAL PRIMARY KEY,

    seller_id VARCHAR(50),

    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

-- create DIM_TIME table
CREATE TABLE DIM_TIME (
    time_key SERIAL PRIMARY KEY,
    date DATE UNIQUE,
    day INT,
    month INT,
    quarter VARCHAR(10),
    year INT,
    week INT,
    weekday INT,
    month_name VARCHAR(20)
);

-- create FACT_ORDERS table
CREATE TABLE FACT_ORDERS (

    order_key SERIAL PRIMARY KEY,
    order_id VARCHAR(50),
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    seller_key INT NOT NULL,
    time_key INT NOT NULL,
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2),
    payment_value NUMERIC(10,2),
    quantity INT DEFAULT 1,

    CONSTRAINT fk_customer
        FOREIGN KEY(customer_key)
        REFERENCES DIM_CUSTOMER(customer_key),

    CONSTRAINT fk_product
        FOREIGN KEY(product_key)
        REFERENCES DIM_PRODUCT(product_key),

    CONSTRAINT fk_seller
        FOREIGN KEY(seller_key)
        REFERENCES DIM_SELLER(seller_key),

    CONSTRAINT fk_time
        FOREIGN KEY(time_key)
        REFERENCES DIM_TIME(time_key)
);