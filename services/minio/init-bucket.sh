#!/bin/sh
set -e

# Wait for MinIO to be ready
until curl -sf http://minio.railway.internal:9000/minio/health/live; do
  echo "Waiting for MinIO..."
  sleep 2
done

# Configure mc client
mc alias set local http://minio.railway.internal:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"

# Create bucket if it doesn't exist
mc mb --ignore-existing local/posthog
mc anonymous set download local/posthog

echo "MinIO bucket 'posthog' ready."
