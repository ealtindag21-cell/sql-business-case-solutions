-- ============================================================================
-- 10 Business Analytics SQL Interview Case Solutions (Amazon / Stripe / Booking / Big 4 Style)
-- SQLite-compatible standard SQL using CTEs, Window Functions, Joins & Aggregations
-- ============================================================================

-- CASE 01 [Amazon]: Month-over-Month (MoM) Revenue Growth % using LAG()
WITH monthly_rev AS (
    SELECT
        SUBSTR(order_date, 1, 7) AS month,
        ROUND(SUM(amount_eur), 2) AS revenue_eur
    FROM orders
    WHERE status = 'completed'
    GROUP BY SUBSTR(order_date, 1, 7)
)
SELECT
    month,
    revenue_eur,
    LAG(revenue_eur) OVER (ORDER BY month) AS prev_month_eur,
    ROUND(
        100.0 * (revenue_eur - LAG(revenue_eur) OVER (ORDER BY month))
        / NULLIF(LAG(revenue_eur) OVER (ORDER BY month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_rev
ORDER BY month;

-- CASE 02 [Amazon]: Top 2 Highest-Spending Customers per Country using DENSE_RANK()
WITH customer_totals AS (
    SELECT
        c.country,
        c.customer_id,
        c.segment,
        ROUND(SUM(o.amount_eur), 2) AS total_spend_eur,
        DENSE_RANK() OVER (
            PARTITION BY c.country
            ORDER BY SUM(o.amount_eur) DESC
        ) AS country_rank
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.status = 'completed'
    GROUP BY c.country, c.customer_id, c.segment
)
SELECT country, customer_id, segment, total_spend_eur, country_rank
FROM customer_totals
WHERE country_rank <= 2
ORDER BY country, country_rank;

-- CASE 03 [Stripe]: Rolling 7-Day Moving Average of Daily Payment Volume
WITH daily_vol AS (
    SELECT
        order_date,
        ROUND(SUM(amount_eur), 2) AS daily_eur
    FROM orders
    WHERE status = 'completed'
    GROUP BY order_date
)
SELECT
    order_date,
    daily_eur,
    ROUND(
        AVG(daily_eur) OVER (
            ORDER BY order_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_7d_avg_eur
FROM daily_vol
ORDER BY order_date
LIMIT 15;

-- CASE 04 [Booking.com]: Repeat Purchase Rate & Average Order Value by Customer Segment
WITH cust_orders AS (
    SELECT
        c.segment,
        c.customer_id,
        COUNT(o.order_id) AS order_cnt,
        AVG(o.amount_eur) AS avg_order_eur
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.status = 'completed'
    GROUP BY c.segment, c.customer_id
)
SELECT
    segment,
    COUNT(*) AS active_customers,
    ROUND(100.0 * SUM(CASE WHEN order_cnt >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_buyer_pct,
    ROUND(AVG(avg_order_eur), 2) AS avg_order_value_eur
FROM cust_orders
GROUP BY segment
ORDER BY repeat_buyer_pct DESC;

-- CASE 05 [Stripe]: Payment Failure & Refund Loss Rate by Country
SELECT
    c.country,
    COUNT(*) AS total_attempts,
    ROUND(100.0 * SUM(CASE WHEN o.status = 'failed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS failure_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN o.status = 'refunded' THEN 1 ELSE 0 END) / COUNT(*), 2) AS refund_rate_pct,
    ROUND(SUM(CASE WHEN o.status = 'refunded' THEN o.amount_eur ELSE 0 END), 2) AS refunded_eur
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.country
ORDER BY failure_rate_pct DESC;

-- CASE 06 [Deloitte]: Cumulative Revenue Share (Pareto 80/20 Analysis) by Product Category
WITH cat_rev AS (
    SELECT
        category,
        ROUND(SUM(amount_eur), 2) AS revenue_eur
    FROM orders
    WHERE status = 'completed'
    GROUP BY category
)
SELECT
    category,
    revenue_eur,
    ROUND(100.0 * revenue_eur / SUM(revenue_eur) OVER (), 2) AS rev_share_pct,
    ROUND(
        100.0 * SUM(revenue_eur) OVER (ORDER BY revenue_eur DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        / SUM(revenue_eur) OVER (),
        2
    ) AS cumulative_share_pct
FROM cat_rev
ORDER BY revenue_eur DESC;

-- CASE 07 [Amazon]: Customer Acquisition Cohort Retention (Signup Month -> Order Month)
WITH first_order AS (
    SELECT
        customer_id,
        SUBSTR(MIN(order_date), 1, 7) AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT
    f.cohort_month,
    COUNT(DISTINCT f.customer_id) AS cohort_size,
    COUNT(DISTINCT CASE WHEN SUBSTR(o.order_date, 1, 7) > f.cohort_month THEN o.customer_id END) AS retained_later_months,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN SUBSTR(o.order_date, 1, 7) > f.cohort_month THEN o.customer_id END)
        / COUNT(DISTINCT f.customer_id),
        2
    ) AS multi_month_retention_pct
FROM first_order f
JOIN orders o ON f.customer_id = o.customer_id AND o.status = 'completed'
GROUP BY f.cohort_month
ORDER BY f.cohort_month;

-- CASE 08 [Meta / Google]: A/B Pricing Experiment Conversion & Revenue per Visitor Lift
SELECT
    experiment_group,
    COUNT(*) AS sessions,
    SUM(converted) AS conversions,
    ROUND(100.0 * SUM(converted) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(AVG(revenue_eur), 2) AS rev_per_session_eur
FROM ab_test_sessions
GROUP BY experiment_group
ORDER BY experiment_group;

-- CASE 09 [Amazon]: Days Between Consecutive Orders per Customer using LEAD()
WITH order_gaps AS (
    SELECT
        customer_id,
        order_date,
        LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date,
        CAST(
            JULIANDAY(LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date))
            - JULIANDAY(order_date)
            AS INTEGER
        ) AS days_to_next_order
    FROM orders
    WHERE status = 'completed'
)
SELECT
    COUNT(*) AS repeat_intervals,
    ROUND(AVG(days_to_next_order), 1) AS avg_days_between_orders,
    MIN(days_to_next_order) AS min_days,
    MAX(days_to_next_order) AS max_days
FROM order_gaps
WHERE days_to_next_order IS NOT NULL;

-- CASE 10 [FinTech]: High-Risk Velocity Burst Detection (3+ Orders by Same Customer in 1 Day)
SELECT
    customer_id,
    order_date,
    COUNT(*) AS same_day_orders,
    ROUND(SUM(amount_eur), 2) AS same_day_volume_eur
FROM orders
GROUP BY customer_id, order_date
HAVING COUNT(*) >= 3
ORDER BY same_day_volume_eur DESC
LIMIT 10;
