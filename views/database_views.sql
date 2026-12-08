-- Task 6 | Reporting views
USE saas_management;

CREATE OR REPLACE VIEW vw_tenant_order_summary AS
SELECT
    tenant_id,
    COUNT(*) AS total_orders,
    COALESCE(SUM(order_amount), 0.00) AS total_order_value,
    COALESCE(SUM(CASE WHEN order_status = 'COMPLETED'
                      THEN order_amount ELSE 0 END), 0.00) AS completed_revenue,
    SUM(CASE WHEN order_status = 'PENDING' THEN 1 ELSE 0 END) AS pending_orders
FROM capstone_orders
GROUP BY tenant_id;

CREATE OR REPLACE VIEW vw_completed_orders AS
SELECT order_id, tenant_id, customer_name, order_amount, created_at
FROM capstone_orders
WHERE order_status = 'COMPLETED';

CREATE OR REPLACE VIEW vw_recent_orders AS
SELECT order_id, tenant_id, customer_name, order_amount, order_status, created_at
FROM capstone_orders
WHERE created_at >= NOW() - INTERVAL 30 DAY;

-- Verification
SELECT * FROM vw_tenant_order_summary ORDER BY tenant_id;
SELECT * FROM vw_completed_orders ORDER BY order_id;
SELECT * FROM vw_recent_orders ORDER BY created_at DESC;
