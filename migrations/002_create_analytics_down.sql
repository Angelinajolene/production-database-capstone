-- Task 6 | Migration 002 DOWN
-- Drop dependent objects before dropping their underlying tables.
USE saas_management;

DROP VIEW IF EXISTS vw_tenant_order_summary;
DROP VIEW IF EXISTS vw_completed_orders;
DROP VIEW IF EXISTS vw_recent_orders;

DROP PROCEDURE IF EXISTS sp_create_order;
DROP PROCEDURE IF EXISTS sp_refresh_daily_sales_summary;
DROP PROCEDURE IF EXISTS sp_get_tenant_sales_summary;

DROP TRIGGER IF EXISTS trg_orders_after_insert;
DROP TRIGGER IF EXISTS trg_orders_after_update;
DROP TRIGGER IF EXISTS trg_orders_after_delete;

DROP TABLE IF EXISTS daily_sales_summary;
DROP TABLE IF EXISTS capstone_orders;

DELETE FROM schema_migrations WHERE version = '002';
