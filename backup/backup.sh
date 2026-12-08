#!/usr/bin/env bash
# Task 6 | MySQL logical backup (Linux / macOS / Git Bash with mysqldump)
set -Eeuo pipefail

DATABASE="saas_management"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${SCRIPT_DIR}/backups"
DEFAULTS_FILE="${HOME}/.my.cnf"
RETENTION_DAYS=30

if ! command -v mysqldump >/dev/null 2>&1; then
  echo "ERROR: mysqldump was not found in PATH." >&2
  exit 1
fi

if [[ ! -f "$DEFAULTS_FILE" ]]; then
  echo "ERROR: MySQL credentials file not found: $DEFAULTS_FILE" >&2
  echo "Create it using backup/.my.cnf.example and restrict its permissions." >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR" 2>/dev/null || true

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/${DATABASE}_${TIMESTAMP}.sql"
TEMP_FILE="${BACKUP_FILE}.tmp"

echo "Starting backup of ${DATABASE}..."
if mysqldump --defaults-extra-file="$DEFAULTS_FILE" \
    --single-transaction --quick --routines --triggers --events \
    --databases "$DATABASE" > "$TEMP_FILE"; then
  mv "$TEMP_FILE" "$BACKUP_FILE"
  echo "Backup completed: $BACKUP_FILE"
else
  rm -f "$TEMP_FILE"
  echo "ERROR: Backup failed." >&2
  exit 1
fi

# Retain recent backups and remove older SQL dumps.
find "$BACKUP_DIR" -maxdepth 1 -type f -name "${DATABASE}_*.sql" \
  -mtime "+${RETENTION_DAYS}" -print -delete

echo "Retention cleanup completed (${RETENTION_DAYS} days)."
