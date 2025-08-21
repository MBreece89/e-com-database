-- Identify customers who haven't ordered in the last 90 days
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    MAX(o.order_date) as last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) as days_since_last_order,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    CASE 
        WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) > 180 THEN 'High Risk'
        WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) > 90 THEN 'At Risk'
        ELSE 'Active'
    END as churn_risk
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
HAVING days_since_last_order > 90
ORDER BY total_spent DESC, days_since_last_order DESC;