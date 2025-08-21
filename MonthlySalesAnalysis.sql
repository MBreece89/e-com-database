-- Monthly sales trends with year-over-year growth
WITH monthly_sales AS (
    SELECT 
        YEAR(order_date) as year,
        MONTH(order_date) as month,
        COUNT(DISTINCT order_id) as total_orders,
        SUM(total_amount) as total_revenue,
        AVG(total_amount) as avg_order_value,
        COUNT(DISTINCT customer_id) as unique_customers
    FROM orders 
    WHERE order_status != 'cancelled'
    GROUP BY YEAR(order_date), MONTH(order_date)
),
sales_with_growth AS (
    SELECT *,
        LAG(total_revenue, 1) OVER (ORDER BY year, month) as prev_month_revenue,
        LAG(total_revenue, 12) OVER (ORDER BY year, month) as same_month_prev_year,
        (total_revenue - LAG(total_revenue, 1) OVER (ORDER BY year, month)) / 
            LAG(total_revenue, 1) OVER (ORDER BY year, month) * 100 as month_over_month_growth,
        (total_revenue - LAG(total_revenue, 12) OVER (ORDER BY year, month)) / 
            LAG(total_revenue, 12) OVER (ORDER BY year, month) * 100 as year_over_year_growth
    FROM monthly_sales
)
SELECT 
    year,
    month,
    MONTHNAME(STR_TO_DATE(month, '%m')) as month_name,
    total_orders,
    ROUND(total_revenue, 2) as total_revenue,
    ROUND(avg_order_value, 2) as avg_order_value,
    unique_customers,
    ROUND(month_over_month_growth, 2) as mom_growth_percent,
    ROUND(year_over_year_growth, 2) as yoy_growth_percent
FROM sales_with_growth
ORDER BY year DESC, month DESC;