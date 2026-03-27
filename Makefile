.PHONY: help up down restart logs status health secrets backup

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

up: ## Start all services locally
	docker compose up -d

down: ## Stop all services locally
	docker compose down

restart: ## Restart all services
	docker compose restart

logs: ## Tail logs for all services
	docker compose logs -f --tail=50

status: ## Show service status
	docker compose ps

health: ## Run health checks
	@bash scripts/healthcheck.sh

secrets: ## Generate new secrets
	@bash scripts/generate-secrets.sh

backup: ## Backup PostgreSQL and ClickHouse
	@bash scripts/backup.sh

setup: ## Run the Railway setup wizard
	@bash scripts/railway-setup.sh

ch-password: ## Generate ClickHouse password hash (usage: make ch-password P=your_password)
	@bash scripts/clickhouse-password-hash.sh $(P)

web-logs: ## Tail PostHog web logs
	docker compose logs -f posthog-web

worker-logs: ## Tail PostHog worker logs
	docker compose logs -f posthog-worker

clickhouse-logs: ## Tail ClickHouse logs
	docker compose logs -f clickhouse

kafka-logs: ## Tail Kafka logs
	docker compose logs -f kafka
