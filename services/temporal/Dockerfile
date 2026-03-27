FROM temporalio/auto-setup:latest

# Temporal auto-setup reads these env vars to configure the DB backend
ENV DB=postgresql
ENV DB_PORT=5432
ENV POSTGRES_SEEDS=db.railway.internal
ENV POSTGRES_USER=posthog
# POSTGRES_PWD is set via Railway env vars
ENV TEMPORAL_ADDRESS=0.0.0.0:7233
ENV DYNAMIC_CONFIG_FILE_PATH=/etc/temporal/config/dynamicconfig/production.yaml

COPY dynamicconfig.yaml /etc/temporal/config/dynamicconfig/production.yaml

EXPOSE 7233

CMD ["autosetup"]
