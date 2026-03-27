FROM postgres:15-alpine

ENV POSTGRES_USER=posthog
ENV POSTGRES_DB=posthog
# POSTGRES_PASSWORD must be set via Railway env var

# Tune for production
CMD ["postgres", \
     "-c", "max_connections=200", \
     "-c", "shared_buffers=256MB", \
     "-c", "effective_cache_size=768MB", \
     "-c", "work_mem=4MB", \
     "-c", "maintenance_work_mem=128MB", \
     "-c", "random_page_cost=1.1", \
     "-c", "effective_io_concurrency=200", \
     "-c", "wal_buffers=16MB", \
     "-c", "max_wal_size=1GB", \
     "-c", "idle_in_transaction_session_timeout=300000", \
     "-c", "max_prepared_transactions=10", \
     "-c", "log_min_duration_statement=1000"]
