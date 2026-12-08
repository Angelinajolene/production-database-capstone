-- Task 6 | Migration 001 DOWN
USE saas_management;

DROP TABLE IF EXISTS audit_logs;
DELETE FROM schema_migrations WHERE version = '001';
