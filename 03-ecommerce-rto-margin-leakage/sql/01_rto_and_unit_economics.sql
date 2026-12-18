-- ============================================================================
-- Project 3: E-Commerce COD Return-to-Origin (RTO) & Margin Leakage Analytics
-- Author: Nidhi Patidar
-- ============================================================================

-- 1. Gross GMV -> Net Realized Revenue -> Contribution Margin Bridge
SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(gross_amount_inr) / 10000000.0, 2) AS gross_gmv_cr,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN gross_amount_inr - discount_inr ELSE 0 END) / 10000000.0, 2) AS net_realized_rev_cr,
    SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) AS rto_orders,
    ROUND(SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS rto_rate_pct,
    ROUND(SUM(CASE WHEN order_status = 'RTO' THEN shipping_cost_inr + rto_reverse_cost_inr ELSE 0 END) / 100000.0, 2) AS direct_rto_logistics_loss_lakhs,
    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered' THEN (gross_amount_inr - discount_inr - cogs_inr - shipping_cost_inr)
                ELSE -(shipping_cost_inr + rto_reverse_cost_inr)
            END
        ) / 10000000.0,
        2
    ) AS net_contribution_margin_cr
FROM ecommerce_orders;


-- 2. COD vs Prepaid Failure Gap Across City Tiers
SELECT
    city_tier,
    CASE WHEN payment_mode = 'COD' THEN 'COD' ELSE 'Prepaid (UPI/Card)' END AS payment_bucket,
    COUNT(*) AS orders,
    SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) AS rto_orders,
    ROUND(SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS rto_rate_pct,
    ROUND(SUM(CASE WHEN order_status = 'RTO' THEN shipping_cost_inr + rto_reverse_cost_inr ELSE 0 END) / 100000.0, 2) AS rto_loss_lakhs
FROM ecommerce_orders
GROUP BY 1, 2
ORDER BY city_tier, rto_rate_pct DESC;


-- 3. Category Unit Economics & Margin Leakage Ranking
SELECT
    category,
    COUNT(*) AS total_orders,
    ROUND(SUM(CASE WHEN order_status = 'RTO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS rto_pct,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN gross_amount_inr - discount_inr ELSE 0 END) / 100000.0, 2) AS net_rev_lakhs,
    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Delivered' THEN (gross_amount_inr - discount_inr - cogs_inr - shipping_cost_inr)
                ELSE -(shipping_cost_inr + rto_reverse_cost_inr)
            END
        ) * 100.0
        / NULLIF(SUM(CASE WHEN order_status = 'Delivered' THEN gross_amount_inr - discount_inr ELSE 0 END), 0),
        1
    ) AS net_margin_pct
FROM ecommerce_orders
GROUP BY category
ORDER BY net_rev_lakhs DESC;


-- 4. Monthly Customer Cohort Repeat Purchase & LTV Retention (Delivered Orders)
WITH cust_first AS (
    SELECT
        customer_id,
        MIN(DATE_TRUNC('month', CAST(order_date AS DATE))) AS first_month
    FROM ecommerce_orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
),
cohort_activity AS (
    SELECT
        o.customer_id,
        cf.first_month,
        DATE_TRUNC('month', CAST(o.order_date AS DATE)) AS order_month,
        (
            (EXTRACT(YEAR FROM DATE_TRUNC('month', CAST(o.order_date AS DATE))) - EXTRACT(YEAR FROM cf.first_month)) * 12
            + (EXTRACT(MONTH FROM DATE_TRUNC('month', CAST(o.order_date AS DATE))) - EXTRACT(MONTH FROM cf.first_month))
        ) AS month_number
    FROM ecommerce_orders o
    JOIN cust_first cf ON o.customer_id = cf.customer_id
    WHERE o.order_status = 'Delivered'
)
SELECT
    TO_CHAR(first_month, 'YYYY-MM') AS cohort_month,
    COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END) AS m0_customers,
    COUNT(DISTINCT CASE WHEN month_number = 1 THEN customer_id END) AS m1_retained,
    COUNT(DISTINCT CASE WHEN month_number = 3 THEN customer_id END) AS m3_retained,
    COUNT(DISTINCT CASE WHEN month_number = 6 THEN customer_id END) AS m6_retained
FROM cohort_activity
GROUP BY first_month
ORDER BY first_month;
