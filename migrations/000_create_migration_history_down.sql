-- Task 6 | Migration 000 DOWN
-- Run only after rolling back all later migrations.
USE saas_management;

DROP TABLE IF EXISTS schema_migrations;
