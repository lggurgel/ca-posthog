#!/bin/sh
set -e

if [ -n "${CLICKHOUSE_PASSWORD:-}" ]; then
  HASH=$(echo -n "$CLICKHOUSE_PASSWORD" | sha256sum | awk '{print $1}')
  sed -i "s|<password_sha256_hex replace=\"true\">.*</password_sha256_hex>|<password_sha256_hex replace=\"true\">$HASH</password_sha256_hex>|" \
    /etc/clickhouse-server/users.d/posthog.xml
fi

exec /entrypoint.sh "$@"
