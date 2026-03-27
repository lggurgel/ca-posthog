FROM posthog/posthog:latest

ENV PYTHONUNBUFFERED=1

CMD ["./bin/docker-worker-celery", "--with-scheduler"]
