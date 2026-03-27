FROM posthog/posthog:latest

ENV PYTHONUNBUFFERED=1
ENV PLUGIN_SERVER_MODE=recordings-ingestion

EXPOSE 3000

CMD ["./bin/plugin-server", "--no-restart-loop"]
