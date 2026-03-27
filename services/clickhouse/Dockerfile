FROM clickhouse/clickhouse-server:24.8-alpine

COPY config.d/posthog.xml /etc/clickhouse-server/config.d/posthog.xml
COPY users.d/posthog.xml /etc/clickhouse-server/users.d/posthog.xml
COPY entrypoint.sh /usr/local/bin/custom-entrypoint.sh
RUN chmod +x /usr/local/bin/custom-entrypoint.sh

EXPOSE 8123 9000

HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=5 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8123/ping || exit 1

ENTRYPOINT ["/usr/local/bin/custom-entrypoint.sh"]
CMD ["clickhouse-server"]
