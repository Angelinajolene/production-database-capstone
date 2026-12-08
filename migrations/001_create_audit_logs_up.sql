-- Task 6 | Migration 001 UP
USE saas_management;

CREATE TABLE IF NOT EXISTS audit_logs (
    audit_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    operation_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    record_id BIGINT NOT NULL,
    old_data JSON NULL,
    new_data JSON NULL,
    changed_by VARCHAR(288) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_table_changed (table_name, changed_at),
    INDEX idx_audit_record (table_name, record_id)
) ENGINE=InnoDB;

INSERT INTO schema_migrations (version, description)
VALUES ('001', 'Create audit logs table')
ON DUPLICATE KEY UPDATE description = VALUES(description);
