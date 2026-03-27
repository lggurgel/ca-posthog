#!/bin/sh
set -e

minio server /data --address :9000 --console-address :9001 &
MINIO_PID=$!

until curl -sf http://localhost:9000/minio/health/live; do
  sleep 1
done

mc alias set local http://localhost:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"
mc mb --ignore-existing local/${OBJECT_STORAGE_BUCKET:-posthog}
mc anonymous set download local/${OBJECT_STORAGE_BUCKET:-posthog}
echo "MinIO bucket '${OBJECT_STORAGE_BUCKET:-posthog}' ready."

wait $MINIO_PID
