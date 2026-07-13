--Query 1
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

--Query 2
SELECT c.customer_state,
       c.customer_city,
       SUM(f.payment_value) AS revenue
FROM FACT_ORDERS f
JOIN DIM_CUSTOMER c
ON f.customer_key = c.customer_key
WHERE c.customer_state = 'SP'
GROUP BY c.customer_state, c.customer_city;

--Query 3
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

--Query 4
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

