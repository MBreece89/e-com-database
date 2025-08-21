DELIMITER //
CREATE PROCEDURE GenerateSalesReport(
    IN start_date DATE,
    IN end_date DATE
)
BEGIN
    SELECT 
        DATE(o.order_date) as sale_date,
        COUNT(DISTINCT o.order_id) as total_orders,
        COUNT(DISTINCT o.customer_id) as unique_customers,
        SUM(o.total_amount) as total_revenue,
        AVG(o.total_amount) as avg_order_value,
        SUM(oi.quantity) as total_items_sold,
        SUM(o.total_amount - o.tax_amount - o.shipping_cost) as net_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE DATE(o.order_date) BETWEEN start_date AND end_date
        AND o.order_status != 'cancelled'
    GROUP BY DATE(o.order_date)
    ORDER BY sale_date DESC;
END //
DELIMITER ;