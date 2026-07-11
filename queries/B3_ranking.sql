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