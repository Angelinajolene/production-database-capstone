-- Task 6 | Stored procedures
USE saas_management;

DROP PROCEDURE IF EXISTS sp_create_order;
DROP PROCEDURE IF EXISTS sp_refresh_daily_sales_summary;
DROP PROCEDURE IF EXISTS sp_get_tenant_sales_summary;

DELIMITER $$

CREATE PROCEDURE sp_create_order(
    IN p_tenant_id INT,
    IN p_customer_name VARCHAR(100),
    IN p_order_amount DECIMAL(12,2),
    IN p_order_status VARCHAR(20),
    OUT p_order_id BIGINT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_tenant_id IS NULL OR p_tenant_id <= 0
       OR p_customer_name IS NULL OR TRIM(p_customer_name) = ''
       OR p_order_amount IS NULL OR p_order_amount < 0
       OR p_order_status NOT IN ('PENDING', 'COMPLETED', 'CANCELLED') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid order input';
    END IF;

    START TRANSACTION;

    INSERT INTO capstone_orders
        (tenant_id, customer_name, order_amount, order_status)
    VALUES
        (p_tenant_id, p_customer_name, p_order_amount, p_order_status);

    SET p_order_id = LAST_INSERT_ID();

    COMMIT;
END$$

CREATE PROCEDURE sp_refresh_daily_sales_summary()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    DELETE FROM daily_sales_summary;

    INSERT INTO daily_sales_summary
        (summary_date, order_status, total_orders, total_revenue)
    SELECT
        DATE(created_at),
        order_status,
        COUNT(*),
        COALESCE(SUM(order_amount), 0.00)
    FROM capstone_orders
    GROUP BY DATE(created_at), order_status;

    COMMIT;
END$$

CREATE PROCEDURE sp_get_tenant_sales_summary(IN p_tenant_id INT)
BEGIN
    SELECT
        tenant_id,
        COUNT(*) AS total_orders,
        COALESCE(SUM(order_amount), 0.00) AS total_revenue,
        COALESCE(AVG(order_amount), 0.00) AS average_order_value
    FROM capstone_orders
    WHERE tenant_id = p_tenant_id
    GROUP BY tenant_id;
END$$

DELIMITER ;

-- Test calls (create order procedure manages its own transaction).
CALL sp_get_tenant_sales_summary(1);
