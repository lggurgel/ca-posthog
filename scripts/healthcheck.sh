#!/usr/bin/env bash
# =============================================================================
# Validate all PostHog services are healthy
# Run locally with docker-compose or adapt for Railway CLI
# =============================================================================
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

check() {
  local name="$1"
  local cmd="$2"
  if eval "$cmd" > /dev/null 2>&1; then
    echo -e "  ${GREEN}✓${NC} $name"
  else
    echo -e "  ${RED}✗${NC} $name"
    FAILED=1
  fi
}

FAILED=0

echo ""
echo "PostHog Health Check"
echo "===================="
echo ""

# When running locally (docker-compose)
if command -v docker &>/dev/null && docker compose ps --quiet 2>/dev/null; then
  echo "Mode: docker-compose (local)"
  echo ""
  check "PostgreSQL"  "docker compose exec -T db pg_isready -U posthog"
  check "Redis"       "docker compose exec -T redis redis-cli ping"
  check "ClickHouse"  "curl -sf http://localhost:8123/ping"
  check "Kafka"       "curl -sf http://localhost:9644/v1/cluster/health_overview"
  check "MinIO"       "curl -sf http://localhost:19000/minio/health/live"
  check "PostHog Web" "curl -sf http://localhost:8000/_health"
else
  echo "Mode: remote (provide SITE_URL)"
  SITE_URL="${SITE_URL:-http://localhost:8000}"
  echo "Target: $SITE_URL"
  echo ""
  check "PostHog Web" "curl -sf ${SITE_URL}/_health"
  check "PostHog API" "curl -sf ${SITE_URL}/api/projects/"
fi

echo ""
if [ "$FAILED" -eq 0 ]; then
  echo -e "${GREEN}All checks passed!${NC}"
else
  echo -e "${RED}Some checks failed. Check service logs.${NC}"
  exit 1
fi
