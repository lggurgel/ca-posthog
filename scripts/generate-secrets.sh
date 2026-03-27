#!/usr/bin/env bash
# =============================================================================
# Generate secure random secrets for PostHog on Railway
# =============================================================================
set -euo pipefail

generate_secret() {
  openssl rand -hex 32
}

generate_password() {
  openssl rand -base64 24 | tr -d '=/+' | head -c 32
}

cat <<EOF
# =============================================================================
# Generated Secrets — Copy these to Railway shared variables
# Generated at: $(date -u +"%Y-%m-%dT%H:%M:%SZ")
# =============================================================================

POSTHOG_SECRET=$(generate_secret)
ENCRYPTION_SALT_KEYS=$(generate_secret)
POSTGRES_PASSWORD=$(generate_password)
CLICKHOUSE_PASSWORD=$(generate_password)
OBJECT_STORAGE_SECRET_ACCESS_KEY=$(generate_password)

# =============================================================================
# IMPORTANT: Store these securely. Do NOT commit to version control.
# =============================================================================
EOF
