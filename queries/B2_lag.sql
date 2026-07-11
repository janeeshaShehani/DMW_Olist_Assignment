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