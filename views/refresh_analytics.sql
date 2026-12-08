-- Task 6 | Refresh the materialized-view equivalent
-- MySQL has no native materialized views. This summary table stores
-- precomputed results and is refreshed by a stored procedure.
USE saas_management;

CALL sp_refresh_daily_sales_summary();

SELECT summary_date, order_status, total_orders, total_revenue, refreshed_at
FROM daily_sales_summary
ORDER BY summary_date DESC, order_status;

-- Compare stored summary with a live aggregation.
SELECT
    DATE(created_at) AS summary_date,
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_amount) AS total_revenue
FROM capstone_orders
GROUP BY DATE(created_at), order_status
ORDER BY summary_date DESC, order_status;
