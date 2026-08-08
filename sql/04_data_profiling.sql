SELECT COUNT(*) AS total_rows
FROM staging.customers;

SELECT *
FROM staging.customers
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(customer_id) AS customer_id,
    COUNT(customer_unique_id) AS customer_unique_id,
    COUNT(customer_zip_code_prefix) AS zip_prefix,
    COUNT(customer_city) AS customer_city,
    COUNT(customer_state) AS customer_state
FROM staging.customers;

SELECT
    customer_id,
    COUNT(*)
FROM staging.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT
    customer_unique_id,
    COUNT(*)
FROM staging.customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
LIMIT 20;

SELECT DISTINCT customer_state
FROM staging.customers
ORDER BY customer_state;

-- Finding:
-- No duplicate customer_id values were found.
-- customer_id is a valid primary key for the customers table.

-- Finding:
-- customer_unique_id contains duplicate values by design.
-- It represents the actual customer, while customer_id represents
-- an individual customer record.
-- Duplicate customer_unique_id values indicate repeat purchases
-- and are expected behavior, not a data quality issue.

-- Finding:
-- The customer_state column contains all 27 valid Brazilian
-- state abbreviations (26 states + Federal District).
-- No invalid or missing state codes were found.

-- ============================================
-- ORDERS TABLE PROFILING
-- ============================================

SELECT COUNT(*) AS total_rows
FROM staging.orders;

SELECT *
FROM staging.orders
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(order_id) AS order_id,
    COUNT(customer_id) AS customer_id,
    COUNT(order_status) AS order_status,
    COUNT(order_purchase_timestamp) AS purchase_date,
    COUNT(order_approved_at) AS approved_at,
    COUNT(order_delivered_carrier_date) AS carrier_date,
    COUNT(order_delivered_customer_date) AS delivered_date,
    COUNT(order_estimated_delivery_date) AS estimated_delivery
FROM staging.orders;

SELECT
    order_id,
    COUNT(*)
FROM staging.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Finding:
-- The orders table contains all 99,441 expected records.
-- Data import completed successfully.

SELECT
    order_status,
    COUNT(*) AS number_of_orders
FROM staging.orders
GROUP BY order_status
ORDER BY number_of_orders DESC;

SELECT COUNT(*) AS invalid_orders
FROM staging.orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Finding:
-- Missing values occur only in process-dependent timestamps.
-- These are consistent with cancelled, unavailable,
-- or in-progress orders and are not data quality issues.

-- ==========================================================
-- ORDERS TABLE - SUMMARY
-- ==========================================================
-- Data Quality Assessment: PASSED
--
-- Findings:
-- - Row count matches expected total (99,441).
-- - No duplicate order_id values.
-- - No missing values in critical identifiers.
-- - Missing timestamps are expected for cancelled,
--   unavailable, or in-progress orders.
-- - Order statuses are valid and consistent.
-- - No orders were delivered before being purchased.
--
-- Conclusion:
-- The orders table is reliable and suitable for analysis.

-- Finding:
-- No NULL values were found in any critical columns of the
-- order_items table.
-- All transaction records are complete.

SELECT COUNT(*) AS total_rows
FROM staging.order_items;

SELECT *
FROM staging.order_items
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(order_id) AS order_id,
    COUNT(order_item_id) AS order_item_id,
    COUNT(product_id) AS product_id,
    COUNT(seller_id) AS seller_id,
    COUNT(shipping_limit_date) AS shipping_limit_date,
    COUNT(price) AS price,
    COUNT(freight_value) AS freight_value
FROM staging.order_items;

SELECT
    order_id,
    order_item_id,
    COUNT(*)
FROM staging.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- ==========================================================
-- ORDER_ITEMS TABLE - SUMMARY
-- ==========================================================
-- Data Quality Assessment: PASSED
--
-- Findings:
-- - Row count matches expected total (112,650).
-- - No missing values in critical columns.
-- - Composite primary key (order_id, order_item_id) is valid.
-- - No negative prices.
-- - No zero-priced products.
-- - No negative freight values.
--
-- Conclusion:
-- The order_items table is complete, financially consistent,
-- and suitable for business analysis.

-- ==========================================================
-- PRODUCTS TABLE - SUMMARY
-- ==========================================================
-- Data Quality Assessment: PASSED WITH MINOR ISSUES
--
-- Findings:
-- - Row count matches expected total (32,951).
-- - No duplicate product_id values.
-- - 610 products have missing catalog metadata
--   (category, description, photos).
-- - Only 2 products are missing physical dimensions.
--
-- Business Impact:
-- - Revenue analysis is unaffected.
-- - Category-level reporting should account for NULL categories.
-- - Shipping analysis may exclude 2 products with missing dimensions.
--
-- Conclusion:
-- The products table is suitable for analysis, with minor
-- metadata quality issues that should be documented.

-- ============================================
-- PAYMENTS TABLE PROFILING
-- ============================================

SELECT COUNT(*) AS total_rows
FROM staging.payments;

SELECT *
FROM staging.payments
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(order_id) AS order_id,
    COUNT(payment_sequential) AS payment_sequential,
    COUNT(payment_type) AS payment_type,
    COUNT(payment_installments) AS payment_installments,
    COUNT(payment_value) AS payment_value
FROM staging.payments;

SELECT
    order_id,
    payment_sequential,
    COUNT(*)
FROM staging.payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT
    payment_type,
    COUNT(*) AS number_of_payments
FROM staging.payments
GROUP BY payment_type
ORDER BY number_of_payments DESC;

SELECT COUNT(*) AS negative_payments
FROM staging.payments
WHERE payment_value < 0;

SELECT COUNT(*) AS zero_payments
FROM staging.payments
WHERE payment_value = 0;

SELECT COUNT(*) AS invalid_installments
FROM staging.payments
WHERE payment_installments <= 0;

-- Finding:
-- Payment data is largely complete and consistent.
--
-- Observations:
-- - Credit cards are the dominant payment method.
-- - Three records have payment_type = 'not_defined'.
-- - Nine payment records have a payment value of zero.
-- - Two records have zero or negative installments.
--
-- Action:
-- Investigate these records before determining whether they
-- represent data quality issues or valid business scenarios.

Reviews Table Findings

- Total Rows: 99,224
- No missing values in key columns.
- review_comment_title and review_comment_message contain many NULL values because comments are optional.
- review_score values fall within the valid range (1–5).   <-- after we confirm this
- review_id is NOT unique.
- 789 review IDs are associated with multiple orders.
- Therefore, review_id should not be used as the primary key.

SELECT COUNT(*) AS total_rows
FROM staging.sellers;

SELECT *
FROM staging.sellers
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(seller_id) AS seller_id,
    COUNT(seller_zip_code_prefix) AS zip_prefix,
    COUNT(seller_city) AS seller_city,
    COUNT(seller_state) AS seller_state
FROM staging.sellers;

SELECT
    seller_id,
    COUNT(*) AS occurrences
FROM staging.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

SELECT
    seller_state,
    COUNT(*) AS sellers
FROM staging.sellers
GROUP BY seller_state
ORDER BY seller_state;