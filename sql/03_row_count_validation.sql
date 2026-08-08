CREATE TABLE analytics.payments_clean AS 
SELECT
    order_id,
    payment_sequential,
    LOWER(TRIM(payment_type)) AS payment_type,
    payment_installments,
    payment_value
FROM staging.payments;
