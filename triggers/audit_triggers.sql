-- Task 6 | Audit triggers for capstone_orders
USE saas_management;

DROP TRIGGER IF EXISTS trg_orders_after_insert;
DROP TRIGGER IF EXISTS trg_orders_after_update;
DROP TRIGGER IF EXISTS trg_orders_after_delete;

DELIMITER $$

CREATE TRIGGER trg_orders_after_insert
AFTER INSERT ON capstone_orders
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (table_name, operation_type, record_id, old_data, new_data, changed_by)
    VALUES
        ('capstone_orders', 'INSERT', NEW.order_id, NULL,
         JSON_OBJECT(
             'tenant_id', NEW.tenant_id,
             'customer_name', NEW.customer_name,
             'order_amount', NEW.order_amount,
             'order_status', NEW.order_status
         ),
         CURRENT_USER());
END$$

CREATE TRIGGER trg_orders_after_update
AFTER UPDATE ON capstone_orders
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (table_name, operation_type, record_id, old_data, new_data, changed_by)
    VALUES
        ('capstone_orders', 'UPDATE', NEW.order_id,
         JSON_OBJECT(
             'tenant_id', OLD.tenant_id,
             'customer_name', OLD.customer_name,
             'order_amount', OLD.order_amount,
             'order_status', OLD.order_status
         ),
         JSON_OBJECT(
             'tenant_id', NEW.tenant_id,
             'customer_name', NEW.customer_name,
             'order_amount', NEW.order_amount,
             'order_status', NEW.order_status
         ),
         CURRENT_USER());
END$$

CREATE TRIGGER trg_orders_after_delete
AFTER DELETE ON capstone_orders
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (table_name, operation_type, record_id, old_data, new_data, changed_by)
    VALUES
        ('capstone_orders', 'DELETE', OLD.order_id,
         JSON_OBJECT(
             'tenant_id', OLD.tenant_id,
             'customer_name', OLD.customer_name,
             'order_amount', OLD.order_amount,
             'order_status', OLD.order_status
         ),
         NULL,
         CURRENT_USER());
END$$

DELIMITER ;

SHOW TRIGGERS;
