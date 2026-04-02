WITH daily_metrics AS (
    SELECT
        o.order_date::date AS day,
        SUM(oi.quantity * oi.unit_price) AS daily_revenue,
        COUNT(DISTINCT o.order_id) AS daily_order_count
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY 1
)
SELECT
    day,
    daily_revenue,
    ROUND(
        AVG(daily_revenue) OVER (
            ORDER BY day
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS revenue_ma_7d,
    ROUND(
        AVG(daily_revenue) OVER (
            ORDER BY day
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS revenue_ma_30d,
    daily_order_count,
    ROUND(
        AVG(daily_order_count) OVER (
            ORDER BY day
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS order_count_ma_7d
FROM daily_metrics
ORDER BY day;