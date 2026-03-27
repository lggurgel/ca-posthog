#!/usr/bin/env bash
# =============================================================================
# PostHog Railway Setup Script
# Creates all services in the correct dependency order
# =============================================================================
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Check prerequisites
command -v railway >/dev/null 2>&1 || error "Railway CLI not installed. Run: npm install -g @railway/cli"

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   PostHog on Railway — Setup Script      ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Step 1: Generate secrets
info "Generating secrets..."
POSTHOG_SECRET=$(openssl rand -hex 32)
ENCRYPTION_SALT=$(openssl rand -hex 32)
PG_PASSWORD=$(openssl rand -base64 24 | tr -d '=/+' | head -c 32)
CH_PASSWORD=$(openssl rand -base64 24 | tr -d '=/+' | head -c 32)
MINIO_PASSWORD=$(openssl rand -base64 24 | tr -d '=/+' | head -c 32)

# Step 2: Prompt for domain
read -p "Enter your PostHog domain (e.g., posthog.yourdomain.com): " DOMAIN
[ -z "$DOMAIN" ] && error "Domain is required"

echo ""
info "Configuration summary:"
echo "  Domain: $DOMAIN"
echo "  POSTHOG_SECRET: ${POSTHOG_SECRET:0:8}..."
echo "  POSTGRES_PASSWORD: ${PG_PASSWORD:0:8}..."
echo "  CLICKHOUSE_PASSWORD: ${CH_PASSWORD:0:8}..."
echo ""

read -p "Proceed with Railway setup? (y/N) " -n 1 -r
echo ""
[[ ! $REPLY =~ ^[Yy]$ ]] && exit 0

# Step 3: Output env vars for Railway
info "Save these shared environment variables to your Railway project:"
echo ""
cat << ENVEOF
# ─── Copy these to Railway Shared Variables ───
POSTHOG_SECRET=$POSTHOG_SECRET
ENCRYPTION_SALT_KEYS=$ENCRYPTION_SALT
SECRET_KEY=$POSTHOG_SECRET
SITE_URL=https://$DOMAIN
IS_BEHIND_PROXY=true
DISABLE_SIGNUPS=false

# PostgreSQL
POSTGRES_USER=posthog
POSTGRES_PASSWORD=$PG_PASSWORD
POSTGRES_DB=posthog
DATABASE_URL=postgres://posthog:${PG_PASSWORD}@db.railway.internal:5432/posthog

# Redis
REDIS_URL=redis://redis.railway.internal:6379

# ClickHouse
CLICKHOUSE_HOST=clickhouse.railway.internal
CLICKHOUSE_HTTP_PORT=8123
CLICKHOUSE_TCP_PORT=9000
CLICKHOUSE_DATABASE=posthog
CLICKHOUSE_USER=posthog
CLICKHOUSE_PASSWORD=$CH_PASSWORD
CLICKHOUSE_SECURE=false
CLICKHOUSE_VERIFY=false

# Kafka
KAFKA_HOSTS=kafka.railway.internal:9092
KAFKA_SECURITY_PROTOCOL=PLAINTEXT

# Object Storage
OBJECT_STORAGE_ENDPOINT=http://minio.railway.internal:9000
OBJECT_STORAGE_ACCESS_KEY_ID=posthog
OBJECT_STORAGE_SECRET_ACCESS_KEY=$MINIO_PASSWORD
OBJECT_STORAGE_BUCKET=posthog
OBJECT_STORAGE_ENABLED=true
MINIO_ROOT_USER=posthog
MINIO_ROOT_PASSWORD=$MINIO_PASSWORD

# Temporal
TEMPORAL_HOST=temporal.railway.internal
TEMPORAL_PORT=7233
ENVEOF

echo ""
warn "IMPORTANT: Save the output above securely before continuing!"
echo ""

info "Set these as SERVICE-LEVEL variables on the 'temporal' service only:"
echo ""
cat << TEMPORALEOF
DB=postgresql
DB_PORT=5432
POSTGRES_SEEDS=db.railway.internal
POSTGRES_PWD=$PG_PASSWORD
TEMPORALEOF

echo ""
info "Set these as SERVICE-LEVEL variables on the 'posthog-web' service only:"
echo ""
echo "PORT=8000"

echo ""
info "Next steps:"
echo "  1. Create a new Railway project"
echo "  2. Add the shared variables above"
echo "  3. Create 12 services pointing to each subdirectory in services/"
echo "     CRITICAL: service names must match exactly: db, redis, clickhouse,"
echo "     kafka, minio, temporal, posthog-web, posthog-worker, posthog-plugins,"
echo "     posthog-events, temporal-worker, caddy"
echo "  4. Add service-level variables for temporal and posthog-web (shown above)"
echo "  5. Attach volumes per README.md"
echo "  6. Set up custom domain on the caddy service"
echo "  7. Deploy and wait for all services to become healthy"
echo ""
info "Done! Follow the README.md for detailed instructions."
