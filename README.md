# Task 6 – Production Database Migration & Backup Strategy Capstone

## Overview

This project demonstrates a structured MySQL 8 database administration workflow for the `saas_management` database. It includes version-controlled schema migrations, reporting views, stored procedures, audit triggers, precomputed analytical summaries, and logical backup and restore scripts.

> This is an educational capstone implementation. Test it in a development or recovery database before using it in a production environment.

## Technology

- MySQL 8.0 (use MySQL 8.0.18+ for the related Task 5 `EXPLAIN ANALYZE` work)
- InnoDB
- SQL
- PowerShell (Windows backup/restore)
- Bash (Linux/macOS/Git Bash backup/restore)
- `mysqldump` and `mysql` command-line clients

## Folder structure

```text
Task-6-Production-Database-Capstone/
├── migrations/
│   ├── 000_create_migration_history_up.sql
│   ├── 000_create_migration_history_down.sql
│   ├── 001_create_audit_logs_up.sql
│   ├── 001_create_audit_logs_down.sql
│   ├── 002_create_analytics_up.sql
│   └── 002_create_analytics_down.sql
├── views/
│   ├── database_views.sql
│   └── refresh_analytics.sql
├── procedures/
│   └── stored_procedures.sql
├── triggers/
│   └── audit_triggers.sql
├── backup/
│   ├── backup.sh
│   ├── restore.sh
│   ├── backup.ps1
│   ├── restore.ps1
│   └── .my.cnf.example
├── verify_installation.sql
├── .gitignore
└── README.md
```

## Database objects

### Migrations

UP scripts apply changes and record applied versions in `schema_migrations`. DOWN scripts reverse the corresponding changes. Apply migrations in numeric order. Do not run DOWN scripts during normal installation.

### Views

- `vw_tenant_order_summary`: tenant-level order counts and values.
- `vw_completed_orders`: completed orders.
- `vw_recent_orders`: orders from the last 30 days.

### Stored procedures

- `sp_create_order`: validates and inserts an order in a transaction.
- `sp_refresh_daily_sales_summary`: rebuilds the analytical summary table in a transaction.
- `sp_get_tenant_sales_summary`: returns sales metrics for a tenant.

`sp_create_order` manages its own transaction. Call it as a standalone operation, not inside a transaction started by the caller.

### Audit triggers

The three AFTER triggers record INSERT, UPDATE, and DELETE activity on `capstone_orders` in `audit_logs`. Audit rows are written in the same transaction as the source change; if the source transaction rolls back, its audit row rolls back too.

### Materialized-view equivalent

MySQL 8 does not provide native materialized views. This project uses `daily_sales_summary` as a precomputed summary table. Run `CALL sp_refresh_daily_sales_summary();` to refresh it. It is refreshed on demand; schedule the procedure separately if periodic refresh is required.

## Installation and execution order

Select the database first:

```sql
CREATE DATABASE IF NOT EXISTS saas_management;
USE saas_management;
```

Run the following SQL files in order using MySQL Workbench or the MySQL command-line client:

1. `migrations/000_create_migration_history_up.sql`
2. `migrations/001_create_audit_logs_up.sql`
3. `migrations/002_create_analytics_up.sql`
4. `views/database_views.sql`
5. `procedures/stored_procedures.sql`
6. `triggers/audit_triggers.sql`
7. `views/refresh_analytics.sql`
8. `verify_installation.sql`

Example command-line usage (adjust the path):

```sql
SOURCE C:/path/to/Task-6-Production-Database-Capstone/migrations/000_create_migration_history_up.sql;
```

Run each `SOURCE` command separately. The `DELIMITER` statements in procedure and trigger files are intended for MySQL clients such as the MySQL CLI and Workbench.

The migration files use `IF NOT EXISTS` for tables and an upsert for migration history, but they are not a general-purpose migration framework. Review schema changes and the migration history before reapplying migrations to an existing database.

## Testing

Run `verify_installation.sql`. It checks migration history, tables, views, procedures, summary refresh, and audit events. The audit test inserts, updates, and deletes one dedicated test order and then queries its audit records.

Expected audit test: three rows for the test order (INSERT, UPDATE, DELETE).

## Backup configuration

The scripts use a MySQL option file instead of putting passwords on the command line.

1. Copy `backup/.my.cnf.example` to your home directory as `.my.cnf`.
2. Replace the username and password placeholders.
3. Restrict access to the credentials file.

On Linux/macOS:

```bash
chmod 600 ~/.my.cnf
```

On Windows, store the file at `%USERPROFILE%\.my.cnf` and restrict access to your Windows account. Do not commit the real credentials file.

## Backup on Windows

Ensure `mysqldump` is in PATH, then run PowerShell from the project directory:

```powershell
.\backup\backup.ps1
```

Backups are written to `backup/backups/` with timestamps. Files older than 30 days are removed by the script.

## Backup on Linux/macOS/Git Bash

Ensure `mysqldump` is installed and `~/.my.cnf` is configured:

```bash
chmod +x backup/backup.sh backup/restore.sh
./backup/backup.sh
```

## Restore and disaster recovery

**Important:** A backup made with `mysqldump --databases saas_management` contains database creation/use statements. Restoring it can replace objects with matching names. Prefer restoring into a separate recovery server or an isolated test environment first.

Windows PowerShell:

```powershell
.\backup\restore.ps1 -BackupFile ".\backup\backups\saas_management_YYYYMMDD_HHMMSS.sql"
```

Linux/macOS/Git Bash:

```bash
./backup/restore.sh ./backup/backups/saas_management_YYYYMMDD_HHMMSS.sql
```

The restore scripts ask for explicit confirmation. After restoration, run the verification queries and check application connectivity. A successful import message alone is not proof that recovery is complete.

## Scheduling

- Windows: use Task Scheduler to run `backup.ps1` daily.
- Linux: use cron to run `backup.sh`, for example `0 2 * * * /absolute/path/backup/backup.sh`.

Monitor scheduled job results and periodically perform a restore test. Keep at least one encrypted backup copy outside the machine hosting MySQL. Define retention and recovery-point/recovery-time objectives appropriate to the system.

## Security and repository hygiene

- Do not commit `.my.cnf`, passwords, or production data.
- `backup/backups/` is excluded by `.gitignore`.
- Store backups securely, encrypt them where appropriate, and limit access.
- Use a least-privilege MySQL account for routine operations.
- Audit logs may contain customer information; protect access and define a retention policy.

## Rollback

To roll back, reverse dependencies in this order:

1. Run `migrations/002_create_analytics_down.sql`.
2. Run `migrations/001_create_audit_logs_down.sql`.
3. Run `migrations/000_create_migration_history_down.sql` last.

Rollback scripts drop tables and objects and therefore delete their data. Back up first and only run them when intentionally removing this capstone schema.

## Expected outcome

- Versioned UP/DOWN migration scripts.
- Reusable SQL views and stored procedures.
- Automatic INSERT/UPDATE/DELETE audit logging.
- A refreshable precomputed analytical summary.
- Windows and Bash backup/restore scripts.
- Documented recovery, retention, and security practices.
