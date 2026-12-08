-- Task 6 | Verification queries
USE saas_management;

-- Migration history
SELECT * FROM schema_migrations ORDER BY version;

-- Core tables and sample data
SHOW TABLES;
SELECT COUNT(*) AS order_count FROM capstone_orders;
SELECT * FROM daily_sales_summary ORDER BY summary_date DESC;

-- Views
SELECT * FROM vw_tenant_order_summary;
SELECT * FROM vw_completed_orders;
SELECT * FROM vw_recent_orders;

-- Stored procedures
CALL sp_get_tenant_sales_summary(1);

-- Test INSERT / UPDATE / DELETE audit triggers using a unique test customer.
INSERT INTO capstone_orders
    (tenant_id, customer_name, order_amount, order_status)
VALUES
    (1, 'Task6 Audit Verification', 123.45, 'PENDING');

SET @task6_test_order_id = LAST_INSERT_ID();

UPDATE capstone_orders
SET order_status = 'COMPLETED'
WHERE order_id = @task6_test_order_id;

DELETE FROM capstone_orders
WHERE order_id = @task6_test_order_id;

SELECT *
FROM audit_logs
WHERE record_id = @task6_test_order_id
  AND table_name = 'capstone_orders'
ORDER BY audit_id;

-- Refresh and verify the summary table.
CALL sp_refresh_daily_sales_summary();
SELECT * FROM daily_sales_summary ORDER BY summary_date DESC;
