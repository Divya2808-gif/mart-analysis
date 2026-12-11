/*
ABC MART – BUSINESS & SUPPLY CHAIN ANALYSIS
Database: PostgreSQL
Analysis period: March 2022 – August 2022

Note:
- These queries are organised from the SQL and findings supplied for the project.
- Analysis 02 below is the supplied LAG query; it returns the previous month's
  orders but does not itself calculate the percentage growth stated in the notes.
- Analysis 04 repeats the monthly order trend query from Analysis 01.
*/

-- =========================================================
-- ANALYSIS 01 – MONTHLY ORDER TREND
-- Business question: How does the number of customer orders
-- change from month to month?
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM fact_order_aggregate
GROUP BY 1
ORDER BY 1;


-- =========================================================
-- ANALYSIS 02 – MONTH-OVER-MONTH ORDER GROWTH
-- Business question: Are monthly orders increasing or decreasing?
-- Supplied query returns previous-month count using LAG().
-- =========================================================
WITH monthly_orders AS (
    SELECT
        DATE_TRUNC('month', order_placement_date) AS month,
        COUNT(DISTINCT order_id) AS total_orders
    FROM fact_order_aggregate
    GROUP BY 1
)
SELECT
    month,
    total_orders,
    LAG(total_orders) OVER (ORDER BY month) AS previous_month
FROM monthly_orders
ORDER BY month;


-- =========================================================
-- ANALYSIS 03 – CUSTOMER-WISE ORDER AND DELIVERY QUANTITY
-- =========================================================
SELECT
    customer_id,
    SUM(order_qty) AS total_ordered_qty,
    SUM(delivery_qty) AS total_delivered_qty
FROM fact_order_lines
GROUP BY customer_id
ORDER BY total_ordered_qty DESC;


-- =========================================================
-- ANALYSIS 04 – MONTH-ON-MONTH ORDER PERFORMANCE
-- This query duplicates the monthly order trend in Analysis 01.
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM fact_order_aggregate
GROUP BY 1
ORDER BY 1;


-- =========================================================
-- ANALYSIS 05 – MONTHLY DELIVERY PERFORMANCE
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS delivery_month,
    SUM(delivery_qty) AS total_delivery_quantity
FROM fact_order_lines
GROUP BY 1
ORDER BY 1;


-- =========================================================
-- ANALYSIS 06 – PRODUCT-WISE DEMAND ANALYSIS
-- =========================================================
SELECT
    p.product_id,
    p.product_name,
    SUM(f.order_qty) AS total_order_quantity
FROM fact_order_lines f
INNER JOIN dim_products p
    ON f.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_order_quantity DESC;


-- =========================================================
-- ANALYSIS 07 – PRODUCT-WISE DELIVERY PERFORMANCE
-- =========================================================
SELECT
    p.product_id,
    p.product_name,
    SUM(f.order_qty) AS total_order_quantity,
    SUM(f.delivery_qty) AS total_delivery_quantity,
    SUM(f.order_qty) - SUM(f.delivery_qty) AS delivery_gap,
    ROUND(
        SUM(f.delivery_qty) * 100.0 /
        NULLIF(SUM(f.order_qty), 0), 2
    ) AS delivery_fulfilment_percentage
FROM fact_order_lines f
INNER JOIN dim_products p
    ON f.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY delivery_fulfilment_percentage ASC;


-- =========================================================
-- ANALYSIS 08 – MONTHLY DELIVERY FULFILMENT PERFORMANCE
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    SUM(order_qty) AS total_ordered_quantity,
    SUM(delivery_qty) AS total_delivered_quantity,
    ROUND(
        SUM(delivery_qty) * 100.0 / SUM(order_qty), 2
    ) AS delivery_fulfilment_percentage
FROM fact_order_lines
GROUP BY DATE_TRUNC('month', order_placement_date)
ORDER BY order_month;


-- =========================================================
-- ANALYSIS 09 – MONTHLY DELIVERY GAP ANALYSIS
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    SUM(order_qty) AS total_ordered_quantity,
    SUM(delivery_qty) AS total_delivered_quantity,
    SUM(order_qty - delivery_qty) AS undelivered_quantity,
    ROUND(
        SUM(order_qty - delivery_qty) * 100.0 /
        SUM(order_qty), 2
    ) AS undelivered_percentage
FROM fact_order_lines
GROUP BY DATE_TRUNC('month', order_placement_date)
ORDER BY order_month;


-- =========================================================
-- ANALYSIS 10 – MONTHLY ON-TIME DELIVERY PERFORMANCE
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    COUNT(*) AS total_order_lines,
    SUM(CASE WHEN "On Time" = 1 THEN 1 ELSE 0 END) AS on_time_lines,
    SUM(CASE WHEN "On Time" = 0 THEN 1 ELSE 0 END) AS late_lines,
    ROUND(
        SUM(CASE WHEN "On Time" = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS on_time_delivery_percentage
FROM fact_order_lines
GROUP BY DATE_TRUNC('month', order_placement_date)
ORDER BY order_month;


-- =========================================================
-- ANALYSIS 11 – MONTHLY IN-FULL DELIVERY PERFORMANCE
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    COUNT(*) AS total_order_lines,
    SUM(CASE WHEN "In Full" = 1 THEN 1 ELSE 0 END) AS in_full_lines,
    SUM(CASE WHEN "In Full" = 0 THEN 1 ELSE 0 END) AS not_in_full_lines,
    ROUND(
        SUM(CASE WHEN "In Full" = 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS in_full_delivery_percentage
FROM fact_order_lines
GROUP BY DATE_TRUNC('month', order_placement_date)
ORDER BY order_month;


-- =========================================================
-- ANALYSIS 12 – MONTHLY OTIF PERFORMANCE
-- =========================================================
SELECT
    DATE_TRUNC('month', order_placement_date) AS order_month,
    COUNT(*) AS total_order_lines,
    SUM(CASE
        WHEN "On Time In Full" = 1 THEN 1
        ELSE 0
    END) AS otif_lines,
    SUM(CASE
        WHEN "On Time In Full" = 0 THEN 1
        ELSE 0
    END) AS non_otif_lines,
    ROUND(
        SUM(CASE
            WHEN "On Time In Full" = 1 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS otif_percentage
FROM fact_order_lines
GROUP BY DATE_TRUNC('month', order_placement_date)
ORDER BY order_month;
