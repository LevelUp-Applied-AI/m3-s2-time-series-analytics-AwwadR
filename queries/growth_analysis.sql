WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        COUNT(DISTINCT o.order_id) AS order_count,
        COUNT(DISTINCT o.customer_id) AS active_customers
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY 1
),
order_totals AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::date AS month,
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY 1, o.order_id
),
monthly_aov AS (
    SELECT
        month,
        ROUND(AVG(order_value), 2) AS avg_order_value
    FROM order_totals
    GROUP BY month
)
SELECT
    mr.month,
    mr.revenue,
    LAG(mr.revenue) OVER (ORDER BY mr.month) AS previous_month_revenue,
    ROUND(
        100.0 * (mr.revenue - LAG(mr.revenue) OVER (ORDER BY mr.month))
        / NULLIF(LAG(mr.revenue) OVER (ORDER BY mr.month), 0),
        2
    ) AS mom_revenue_growth_pct,
    mr.order_count,
    LAG(mr.order_count) OVER (ORDER BY mr.month) AS previous_month_order_count,
    ROUND(
        100.0 * (mr.order_count - LAG(mr.order_count) OVER (ORDER BY mr.month))
        / NULLIF(LAG(mr.order_count) OVER (ORDER BY mr.month), 0),
        2
    ) AS mom_order_growth_pct,
    mr.active_customers,
    ma.avg_order_value
FROM monthly_revenue mr
JOIN monthly_aov ma
    ON mr.month = ma.month
ORDER BY mr.month;

WITH quarterly_revenue AS (
    SELECT
        DATE_TRUNC('quarter', o.order_date)::date AS quarter,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY 1
)
SELECT
    quarter,
    revenue,
    LAG(revenue) OVER (ORDER BY quarter) AS previous_quarter_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY quarter))
        / NULLIF(LAG(revenue) OVER (ORDER BY quarter), 0),
        2
    ) AS qoq_revenue_growth_pct
FROM quarterly_revenue
ORDER BY quarter;