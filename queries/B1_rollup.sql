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