-- Task 6 | Migration 000 UP
-- Create a table to track applied schema migrations.
USE saas_management;

CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(20) PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO schema_migrations (version, description)
VALUES ('000', 'Create migration history table')
ON DUPLICATE KEY UPDATE description = VALUES(description);
