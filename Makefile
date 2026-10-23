# Makefile — SearXNG Sovereign Deployment
.DEFAULT_GOAL := help
SHELL         := /bin/zsh
PROJECT       := searxng
COMPOSE       := docker compose
DEPLOY_DIR    := .

.PHONY: help up down restart logs ps prune health

help:  ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?##' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

up:  ## Start SearXNG stack in background
	@$(COMPOSE) up -d

down:  ## Stop SearXNG stack
	@$(COMPOSE) down

restart: down up  ## Restart SearXNG stack

logs:  ## Tail logs of all containers
	@$(COMPOSE) logs -f

ps:  ## List containers
	@$(COMPOSE) ps

health:  ## Smoke check JSON API
	@curl -sf "http://127.0.0.1:8081/search?q=ping&format=json" >/dev/null && echo "✅ SearXNG API healthy (port 8081)" || echo "❌ SearXNG API unreachable"

prune:  ## Clean dangling images
	@docker image prune -f
