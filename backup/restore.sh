#!/usr/bin/env bash
# Task 6 | Restore a MySQL logical backup.
# WARNING: The dump uses --databases and may replace objects in saas_management.
set -Eeuo pipefail

DEFAULTS_FILE="${HOME}/.my.cnf"

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /path/to/saas_management_YYYYMMDD_HHMMSS.sql" >&2
  exit 2
fi

BACKUP_FILE="$1"

if [[ ! -f "$BACKUP_FILE" ]]; then
  echo "ERROR: Backup file not found: $BACKUP_FILE" >&2
  exit 1
fi

if ! command -v mysql >/dev/null 2>&1; then
  echo "ERROR: mysql client was not found in PATH." >&2
  exit 1
fi

if [[ ! -f "$DEFAULTS_FILE" ]]; then
  echo "ERROR: MySQL credentials file not found: $DEFAULTS_FILE" >&2
  exit 1
fi

echo "WARNING: This restore imports the database contained in the SQL dump."
echo "Test restoration in a separate recovery environment first."
read -r -p "Type RESTORE to continue: " CONFIRM
if [[ "$CONFIRM" != "RESTORE" ]]; then
  echo "Restore cancelled."
  exit 0
fi

mysql --defaults-extra-file="$DEFAULTS_FILE" < "$BACKUP_FILE"
echo "Restore command completed. Verify tables, routines, views and data."
