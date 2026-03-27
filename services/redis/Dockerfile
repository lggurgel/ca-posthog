FROM redis:7-alpine

EXPOSE 6379

HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
  CMD redis-cli ping | grep -q PONG || exit 1

CMD ["redis-server", \
     "--maxmemory", "512mb", \
     "--maxmemory-policy", "allkeys-lru", \
     "--appendonly", "yes", \
     "--appendfsync", "everysec", \
     "--save", "60", "1000", \
     "--save", "300", "10"]
