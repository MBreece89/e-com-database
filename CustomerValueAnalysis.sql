-- Calculate Customer Lifetime Value (CLV)
CREATE VIEW customer_lifetime_value AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    COUNT(DISTINCT o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    AVG(o.total_amount) as avg_order_value,
    MIN(o.order_date) as first_order_date,
    MAX(o.order_date) as last_order_date,
    DATEDIFF(MAX(o.order_date), MIN(o.order_date)) as customer_lifespan_days,
    SUM(o.total_amount) / NULLIF(COUNT(DISTINCT o.order_id), 0) as clv_per_order,
    CASE 
        WHEN COUNT(DISTINCT o.order_id) >= 5 AND SUM(o.total_amount) >= 1000 THEN 'VIP'
        WHEN COUNT(DISTINCT o.order_id) >= 3 AND SUM(o.total_amount) >= 500 THEN 'Loyal'
        WHEN COUNT(DISTINCT o.order_id) >= 2 THEN 'Regular'
        ELSE 'New'
    END as customer_segment
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;