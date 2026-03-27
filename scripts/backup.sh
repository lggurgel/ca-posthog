#!/usr/bin/env bash
# =============================================================================
# PostHog Backup Script
# Backs up PostgreSQL and ClickHouse data
# =============================================================================
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"

echo "Starting PostHog backup at $TIMESTAMP"

# PostgreSQL backup
echo "Backing up PostgreSQL..."
if command -v railway &>/dev/null; then
  # Railway mode
  railway run -s db -- pg_dump -U posthog posthog | gzip > "$BACKUP_DIR/postgres_${TIMESTAMP}.sql.gz"
else
  # Docker-compose mode
  docker compose exec -T db pg_dump -U posthog posthog | gzip > "$BACKUP_DIR/postgres_${TIMESTAMP}.sql.gz"
fi

echo "PostgreSQL backup: $BACKUP_DIR/postgres_${TIMESTAMP}.sql.gz"

# ClickHouse backup (metadata only — data is reproducible from Kafka)
echo "Backing up ClickHouse schema..."
if command -v railway &>/dev/null; then
  railway run -s clickhouse -- clickhouse-client --query "SHOW CREATE TABLE posthog.events" > "$BACKUP_DIR/clickhouse_schema_${TIMESTAMP}.sql" 2>/dev/null || true
else
  docker compose exec -T clickhouse clickhouse-client --query "SHOW CREATE TABLE posthog.events" > "$BACKUP_DIR/clickhouse_schema_${TIMESTAMP}.sql" 2>/dev/null || true
fi

echo ""
echo "Backup complete!"
ls -lh "$BACKUP_DIR"/*${TIMESTAMP}*
