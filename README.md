# PostHog Self-Hosted on Railway

Production-ready self-hosted PostHog deployment on [Railway](https://railway.app), using private networking (IPv4) for secure inter-service communication.

## Architecture

```
Internet
  │
  ▼
┌─────────┐
│  Caddy   │  ← Reverse proxy + TLS (public-facing)
└────┬─────┘
     │ private network
     ▼
┌──────────────────────────────────────────────────────┐
│                  Railway Private Network              │
│                                                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────────────┐   │
│  │ PostHog  │  │ PostHog  │  │ PostHog Plugins  │   │
│  │   Web    │  │  Worker  │  │     Server       │   │
│  └────┬─────┘  └────┬─────┘  └───────┬──────────┘   │
│       │              │                │              │
│  ┌────┴──────────────┴────────────────┴──────────┐   │
│  │              Shared Dependencies               │   │
│  │                                               │   │
│  │  ┌────────┐ ┌───────┐ ┌──────────┐ ┌───────┐ │   │
│  │  │Postgres│ │ Redis │ │ClickHouse│ │ Kafka │ │   │
│  │  └────────┘ └───────┘ └──────────┘ └───────┘ │   │
│  │  ┌──────────┐ ┌──────────┐                    │   │
│  │  │  MinIO   │ │ Temporal │                    │   │
│  │  └──────────┘ └──────────┘                    │   │
│  └───────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────┘
```

## Services

| Service             | Image                                       | Purpose                      | RAM (min) |
|---------------------|---------------------------------------------|------------------------------|-----------|
| `posthog-web`       | `posthog/posthog:latest`                    | Main Django web app          | 1 GB      |
| `posthog-worker`    | `posthog/posthog:latest`                    | Celery background worker     | 1 GB      |
| `posthog-plugins`   | `posthog/posthog:latest`                    | Plugin / CDP server          | 512 MB    |
| `posthog-events`    | `posthog/posthog:latest`                    | Events ingestion pipeline    | 512 MB    |
| `db`                | `postgres:15-alpine`                        | Primary database             | 512 MB    |
| `redis`             | `redis:7-alpine`                            | Cache + queue broker         | 256 MB    |
| `clickhouse`        | `clickhouse/clickhouse-server:24.8-alpine`  | Analytics OLAP database      | 2 GB      |
| `kafka`             | `redpandadata/redpanda:v24.3.1`             | Event streaming (Kafka API)  | 1 GB      |
| `minio`             | `minio/minio:latest`                        | S3-compatible object storage | 256 MB    |
| `temporal`          | `temporalio/auto-setup:latest`              | Workflow orchestration       | 512 MB    |
| `temporal-worker`   | `posthog/posthog:latest`                    | Temporal Django worker       | 512 MB    |
| `caddy`             | Custom (see Dockerfile)                     | Reverse proxy + TLS          | 128 MB    |

**Minimum total RAM: ~8 GB** (recommended: 16 GB for production)

## Prerequisites

- Railway account (Pro plan recommended for production workloads)
- A custom domain with DNS access (for A/CNAME record)
- Railway CLI installed: `npm install -g @railway/cli`

## Deployment Guide

### 1. Fork / Clone this Repository

```bash
git clone https://github.com/YOUR_ORG/posthog-railway.git
cd posthog-railway
```

### 2. Create Railway Project

```bash
railway login
railway init  # Creates a new project
```

### 3. Generate Secrets

Run the helper script to generate secure random values:

```bash
bash scripts/generate-secrets.sh
```

This outputs the values you'll need to set as shared variables in Railway.

### 4. Create Services in Railway

Create each service from the Railway dashboard or CLI. Each service points to a subdirectory in this repo:

```bash
# For each service, create it in Railway and set the root directory
# Example using the dashboard:
#   1. Click "New Service" → "GitHub Repo"
#   2. Select this repo
#   3. Set "Root Directory" to the service path (e.g., services/posthog-web)
#   4. Set environment variables per the table below
```

**Service creation order** (dependencies first):

1. `db` (PostgreSQL) — use Railway's built-in PostgreSQL plugin OR the custom Dockerfile
2. `redis` — use Railway's built-in Redis plugin OR the custom Dockerfile
3. `clickhouse` → root: `services/clickhouse`
4. `kafka` → root: `services/kafka`
5. `minio` → root: `services/minio`
6. `temporal` → root: `services/temporal`
7. `posthog-web` → root: `services/posthog-web`
8. `posthog-worker` → root: `services/posthog-worker`
9. `posthog-plugins` → root: `services/posthog-plugins`
10. `posthog-events` → root: `services/posthog-events`
11. `temporal-worker` → root: `services/temporal-worker`
12. `caddy` → root: `services/caddy`

### 5. Configure Environment Variables

#### Shared Variables (set at project level)

```env
POSTHOG_SECRET=<generated-secret-key>
ENCRYPTION_SALT_KEYS=<generated-salt>

# Domain
SITE_URL=https://posthog.yourdomain.com

# Database (use Railway reference vars if using plugins)
DATABASE_URL=postgres://posthog:${POSTGRES_PASSWORD}@db.railway.internal:5432/posthog
PGHOST=db.railway.internal
PGPORT=5432
PGUSER=posthog
PGPASSWORD=<your-postgres-password>
PGDATABASE=posthog

# Redis
REDIS_URL=redis://redis.railway.internal:6379

# ClickHouse
CLICKHOUSE_HOST=clickhouse.railway.internal
CLICKHOUSE_DATABASE=posthog
CLICKHOUSE_USER=posthog
CLICKHOUSE_PASSWORD=<your-clickhouse-password>
CLICKHOUSE_SECURE=false
CLICKHOUSE_VERIFY=false

# Kafka (Redpanda)
KAFKA_HOSTS=kafka.railway.internal:9092

# Object Storage (MinIO)
OBJECT_STORAGE_ENDPOINT=http://minio.railway.internal:9000
OBJECT_STORAGE_ACCESS_KEY_ID=posthog
OBJECT_STORAGE_SECRET_ACCESS_KEY=<your-minio-password>
OBJECT_STORAGE_BUCKET=posthog

# Temporal
TEMPORAL_HOST=temporal.railway.internal
TEMPORAL_PORT=7233
```

See `env.example` for the full list with defaults.

### 6. Attach Volumes

In Railway, attach persistent volumes to these services:

| Service      | Mount Path                        | Recommended Size |
|--------------|-----------------------------------|-----------------|
| `db`         | `/var/lib/postgresql/data`        | 10 GB           |
| `redis`      | `/data`                           | 1 GB            |
| `clickhouse` | `/var/lib/clickhouse`             | 20 GB           |
| `kafka`      | `/var/lib/redpanda`               | 10 GB           |
| `minio`      | `/data`                           | 10 GB           |
| `caddy`      | `/data`                           | 1 GB            |

### 7. Configure Custom Domain

1. In Railway, go to the `caddy` service → Settings → Public Networking
2. Add your custom domain (e.g., `posthog.yourdomain.com`)
3. Create a CNAME record in your DNS pointing to the Railway-provided domain
4. Update `SITE_URL` to match

### 8. Initial Setup

After all services are deployed and healthy:

1. Navigate to `https://posthog.yourdomain.com`
2. Complete the PostHog setup wizard
3. Create your admin account
4. Configure your first project

## Health Checks

Each service includes health check configurations. Monitor via Railway's dashboard:

- **posthog-web**: `GET /_health` → 200
- **posthog-worker**: Process-based (Celery heartbeat)
- **clickhouse**: `GET /ping` → 200
- **kafka**: Redpanda admin API on port 9644
- **minio**: `GET /minio/health/live` → 200

## Upgrading

To upgrade PostHog:

1. Update the `POSTHOG_TAG` variable to the desired version
2. Redeploy `posthog-web`, `posthog-worker`, `posthog-plugins`, `posthog-events`, and `temporal-worker`
3. The web service will auto-run migrations on startup

## Backup Strategy

- **PostgreSQL**: Use `pg_dump` via Railway's CLI or set up automated backups
- **ClickHouse**: Use ClickHouse's built-in backup system
- **MinIO**: Sync to external S3 using `mc mirror`

```bash
# Example: backup PostgreSQL
railway run -s db -- pg_dump -U posthog posthog > backup.sql
```

## Troubleshooting

- **Services can't connect**: Ensure all services are in the same Railway project/environment. New environments (post Oct 2025) support IPv4 private networking.
- **ClickHouse OOM**: Increase memory allocation in Railway service settings (minimum 2 GB).
- **Slow queries**: Check ClickHouse system.query_log and increase resources.
- **Redis connection issues**: Verify `REDIS_URL` uses `redis.railway.internal` hostname.

## Cost Estimate

With Railway Pro plan (~$20/month base), expect approximately:

- Compute: $50–150/month depending on traffic
- Storage: $5–20/month for volumes
- Bandwidth: Usage-based

For low-traffic instances (~10k events/month), total cost is roughly **$70–100/month**.

## License

This deployment configuration is MIT licensed. PostHog itself is MIT licensed (open-source features) with proprietary enterprise features under a separate license.
