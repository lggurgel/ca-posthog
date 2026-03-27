FROM docker.redpanda.com/redpandadata/redpanda:v24.3.1

EXPOSE 9092 9644

ENTRYPOINT []

CMD ["rpk", "redpanda", "start", \
     "--overprovisioned", \
     "--smp", "1", \
     "--memory", "512M", \
     "--reserve-memory", "0M", \
     "--node-id", "0", \
     "--check=false", \
     "--kafka-addr", "0.0.0.0:9092", \
     "--advertise-kafka-addr", "kafka.railway.internal:9092", \
     "--pandaproxy-addr", "0.0.0.0:8082", \
     "--advertise-pandaproxy-addr", "kafka.railway.internal:8082", \
     "--set", "redpanda.auto_create_topics_enabled=true", \
     "--set", "redpanda.enable_idempotence=true"]
