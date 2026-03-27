#!/usr/bin/env bash
# Generate SHA256 hash of ClickHouse password for users.d/posthog.xml
# Usage: bash scripts/clickhouse-password-hash.sh <password>
set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "Usage: $0 <clickhouse_password>"
  exit 1
fi

HASH=$(echo -n "$1" | sha256sum | awk '{print $1}')
echo ""
echo "SHA256 hash: $HASH"
echo ""
echo "Update services/clickhouse/users.d/posthog.xml:"
echo "  <password_sha256_hex replace=\"true\">$HASH</password_sha256_hex>"
echo ""
