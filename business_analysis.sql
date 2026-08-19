SELECT
    ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS order_total
    FROM analytics.payments_clean
    GROUP BY order_id
) AS orders;

SELECT
pr.product_category_name,
SUM(p.payment_value) AS revenue_per_category
FROM analytics.products_clean pr
JOIN analytics.order_items_clean io
ON pr.product_id = io.product_id
JOIN analytics.payments_clean p
ON p.order_id = io.order_id
GROUP BY pr.product_category_name;

SELECT
    c.customer_unique_id,
    SUM(p.payment_value) AS money_spent
FROM analytics.customers_clean AS c
JOIN analytics.orders_clean AS o
    ON o.customer_id = c.customer_id
JOIN analytics.payments_clean AS p
    ON p.order_id = o.order_id
GROUP BY c.customer_unique_id
ORDER BY money_spent DESC;

