FROM minio/mc:latest AS mc-stage
FROM minio/minio:latest

COPY --from=mc-stage /usr/bin/mc /usr/local/bin/mc

ENV MINIO_ROOT_USER=posthog

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 9000 9001

HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=5 \
  CMD curl -f http://localhost:9000/minio/health/live || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
