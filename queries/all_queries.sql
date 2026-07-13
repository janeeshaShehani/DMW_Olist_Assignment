-- --------------------------------------------------------------------------------
-- create DIM_CUSTOMER table
-- --------------------------------------------------------------------------------

CREATE TABLE DIM_CUSTOMER (
    customer_key SERIAL PRIMARY KEY,

    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),

    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);


------------------------------------------------------------------------------------
-- create DIM_PRODUCT table
-- ---------------------------------------------------------------------------------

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


-- ----------------------------------------------------------------------------------
-- create DIM_SELLER table
-- ---------------------------------------------------------------------------------

CREATE TABLE DIM_SELLER (
    seller_key SERIAL PRIMARY KEY,

    seller_id VARCHAR(50),

    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);


-- -------------------------------------------------------------------------------------
-- create DIM_TIME table
-- --------------------------------------------------------------------------------------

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


-- -----------------------------------------------------------------------------------------
-- create FACT_ORDERS table
-- -------------------------------------------------------------------------------------------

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


-- -------------------------------------------------------------------------
-- B1 rollup
-- -------------------------------------------------------------------------

SELECT
    CASE
        WHEN GROUPING(dp.product_category_name_english) = 1
        THEN 'All Categories'
        ELSE dp.product_category_name_english
    END AS product_category,

    CASE
        WHEN GROUPING(ds.seller_state) = 1
        THEN 'All States'
        ELSE ds.seller_state
    END AS seller_state,

    SUM(f.payment_value) AS total_revenue

FROM fact_orders f

JOIN dim_product dp
ON f.product_key = dp.product_key

JOIN dim_seller ds
ON f.seller_key = ds.seller_key

GROUP BY ROLLUP
(
    dp.product_category_name_english,
    ds.seller_state
)

ORDER BY
product_category,
seller_state;


-- -------------------------------------------------------------------------
-- B2 lag
-- -------------------------------------------------------------------------

WITH quarterly_revenue AS (
    SELECT
        dp.product_category_name_english AS product_category,
        dt.year,
        dt.quarter,
        SUM(f.payment_value) AS total_revenue

    FROM fact_orders f

    JOIN dim_product dp
        ON f.product_key = dp.product_key

    JOIN dim_time dt
        ON f.time_key = dt.time_key

    WHERE dt.year IN (2017, 2018)

    GROUP BY
        dp.product_category_name_english,
        dt.year,
        dt.quarter
)

SELECT
    product_category,
    year,
    quarter,
    total_revenue,

    LAG(total_revenue) OVER (
        PARTITION BY product_category, quarter
        ORDER BY year
    ) AS previous_year_revenue,

    ROUND(
        (
            total_revenue
            -
            LAG(total_revenue) OVER (
                PARTITION BY product_category, quarter
                ORDER BY year
            )
        )
        * 100.0
        /
        NULLIF(

            LAG(total_revenue) OVER (
                PARTITION BY product_category, quarter
                ORDER BY year
            ),
            0
        ),
        2
    ) AS yoy_percentage_change

FROM quarterly_revenue

ORDER BY
product_category,
quarter,
year;

-- -------------------------------------------------------------------------
-- B3 ranking
-- -------------------------------------------------------------------------

WITH seller_revenue AS (

    SELECT
        dp.product_category_name_english AS product_category,
        ds.seller_id,
        ds.seller_state,
        SUM(f.payment_value) AS total_revenue,

        RANK() OVER (
            PARTITION BY dp.product_category_name_english
            ORDER BY SUM(f.payment_value) DESC
        ) AS seller_rank

    FROM fact_orders f

    JOIN dim_product dp
        ON f.product_key = dp.product_key

    JOIN dim_seller ds
        ON f.seller_key = ds.seller_key

    JOIN dim_time dt
        ON f.time_key = dt.time_key

    WHERE dt.year = 2018

    GROUP BY
        dp.product_category_name_english,
        ds.seller_id,
        ds.seller_state
)

SELECT
    product_category,
    seller_id,
    seller_state,
    total_revenue,
    seller_rank

FROM seller_revenue

WHERE seller_rank <= 5

ORDER BY
    product_category,
    seller_rank,
    total_revenue DESC;

-- -------------------------------------------------------------------------
-- B4 olap
-- -------------------------------------------------------------------------

--Query 1 --------------------------------------------------------------------

SELECT
    t.year,
    t.quarter,
    p.product_category_name_english,
    SUM(f.payment_value) AS revenue

FROM fact_orders f

JOIN dim_time t
ON f.time_key = t.time_key

JOIN dim_product p
ON f.product_key = p.product_key

WHERE t.year = 2018
AND t.quarter = 'Q1'

GROUP BY
t.year,
t.quarter,
p.product_category_name_english;

--Query 2 ------------------------------------------------------------

SELECT c.customer_state,
       c.customer_city,
       SUM(f.payment_value) AS revenue
FROM FACT_ORDERS f
JOIN DIM_CUSTOMER c
ON f.customer_key = c.customer_key
WHERE c.customer_state = 'SP'
GROUP BY c.customer_state, c.customer_city;

--Query 3 ------------------------------------------------------------

SELECT
    c.customer_state,
    p.product_category_name_english,
    SUM(f.payment_value) AS revenue

FROM fact_orders f

JOIN dim_customer c
ON f.customer_key = c.customer_key

JOIN dim_product p
ON f.product_key = p.product_key

JOIN dim_time t
ON f.time_key = t.time_key

WHERE c.customer_state IN ('SP','RJ','MG')
AND p.product_category_name_english IN
('electronics','computers_accessories')
AND t.year = 2018

GROUP BY
c.customer_state,
p.product_category_name_english;

--Query 4 -------------------------------------------------------------

SELECT
    p.product_category_name_english,

    SUM(CASE
            WHEN c.customer_state='SP'
            THEN f.payment_value
            ELSE 0
        END) AS SP,

    SUM(CASE
            WHEN c.customer_state='RJ'
            THEN f.payment_value
            ELSE 0
        END) AS RJ,

    SUM(CASE
            WHEN c.customer_state='MG'
            THEN f.payment_value
            ELSE 0
        END) AS MG

FROM fact_orders f

JOIN dim_customer c
ON f.customer_key = c.customer_key

JOIN dim_product p
ON f.product_key = p.product_key

GROUP BY
p.product_category_name_english;

