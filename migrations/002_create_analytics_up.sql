-- Task 6 | Migration 002 UP
USE saas_management;

CREATE TABLE IF NOT EXISTS capstone_orders (
    order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    tenant_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    order_amount DECIMAL(12,2) NOT NULL,
    order_status ENUM('PENDING', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_capstone_order_amount CHECK (order_amount >= 0),
    INDEX idx_capstone_tenant_date (tenant_id, created_at),
    INDEX idx_capstone_status_date (order_status, created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS daily_sales_summary (
    summary_date DATE NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    total_orders BIGINT UNSIGNED NOT NULL DEFAULT 0,
    total_revenue DECIMAL(16,2) NOT NULL DEFAULT 0.00,
    refreshed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (summary_date, order_status)
) ENGINE=InnoDB;

-- Small reproducible demonstration dataset. Explicit IDs + INSERT IGNORE
-- prevent duplicate sample rows if this migration is re-run.
INSERT IGNORE INTO capstone_orders
    (order_id, tenant_id, customer_name, order_amount, order_status, created_at)
VALUES
    (1, 1, 'Customer A', 2500.00, 'COMPLETED', '2026-12-01 10:00:00'),
    (2, 1, 'Customer B', 1500.00, 'PENDING',   '2026-12-02 11:00:00'),
    (3, 2, 'Customer C', 3500.00, 'COMPLETED', '2026-12-02 12:00:00'),
    (4, 2, 'Customer D', 2000.00, 'CANCELLED', '2026-12-03 13:00:00'),
    (5, 3, 'Customer E', 4500.00, 'COMPLETED', '2026-12-04 14:00:00');

INSERT INTO schema_migrations (version, description)
VALUES ('002', 'Create analytics orders and summary tables')
ON DUPLICATE KEY UPDATE description = VALUES(description);
