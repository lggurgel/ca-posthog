FROM posthog/posthog:latest

ENV PYTHONUNBUFFERED=1

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -f http://localhost:8000/_health || exit 1

CMD ["./bin/docker-server-start"]
