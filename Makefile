# Makefile — SearXNG Sovereign Deployment
.DEFAULT_GOAL := help
SHELL         := /bin/zsh
PROJECT       := searxng
COMPOSE       := docker compose --project-name $(PROJECT)
DEPLOY_DIR    := .
UV            := uv

.PHONY: help up down restart logs ps prune health prepare images tor-image recover onion-up onion-down live check format uninstall purge push

help:  ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?##' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

prepare:  ## Prepare private local IPC directory (not a TCP port)
	@$(UV) run --no-project health_check.py --prepare

images: ## Build the non-root SearXNG image only when absent
	@docker image inspect web-searxng:local >/dev/null 2>&1 || $(COMPOSE) build searxng

tor-image: ## Build optional Tor only when absent
	@docker image inspect web-tor:local >/dev/null 2>&1 || $(COMPOSE) build tor

rebuild: prepare ## Explicitly rebuild owned images after Dockerfile/base updates
	@$(COMPOSE) build searxng
	@$(COMPOSE) --profile onion build tor

up: prepare check images  ## Start surface services; optional Tor cannot block startup
	@$(COMPOSE) up -d --no-build --wait --wait-timeout 180
	@$(MAKE) health

down:  ## Stop all owned profiles, retaining named volumes
	@$(COMPOSE) --profile '*' down

restart: recover  ## Scoped recovery; preserve named volumes and unrelated services

recover: prepare check images  ## Recreate surface endpoints only; never delete volumes
	@$(COMPOSE) up -d --no-build --force-recreate --wait --wait-timeout 180
	@$(MAKE) health

onion-up: up tor-image ## Explicitly start optional Tor + isolated onion worker after surface readiness
	@$(COMPOSE) --profile onion up -d --no-build --wait --wait-timeout 180 tor searxng-onion

onion-down: ## Stop only the optional onion profile
	@$(COMPOSE) --profile onion stop searxng-onion tor

logs:  ## Tail logs of all containers
	@$(COMPOSE) logs -f

ps:  ## List containers
	@$(COMPOSE) ps

health:  ## Check host-to-container AND frontend JSON API, failing loudly
	@$(UV) run --no-project health_check.py

live: health  ## Explicit external search canary (makes upstream engine requests)
	@$(UV) run --no-project health_check.py --live

check: prepare  ## Validate Compose and Caddy before touching running containers
	@$(COMPOSE) config --quiet
	@docker run --rm --network none -v "$(CURDIR)/caddy/Caddyfile:/etc/caddy/Caddyfile:ro" caddy:2-alpine caddy validate --config /etc/caddy/Caddyfile

format:  ## Apply Caddy's own whitespace formatter as the current user
	@docker run --rm --network none --user "$$(id -u):$$(id -g)" -v "$(CURDIR)/caddy:/etc/caddy" caddy:2-alpine caddy fmt --overwrite /etc/caddy/Caddyfile

prune:  ## Clean dangling images
	@printf '%s\n' 'Shared images are retained. Use purge CONFIRM=searxng for backed-up owned volume removal; no global Docker prune is performed.'

uninstall: down ## Stop this backend; retain configuration, evidence and volumes

purge: ## Back up then remove ONLY owned stack volumes; requires explicit confirmation
	@test "$(CONFIRM)" = "$(PROJECT)" || { printf '%s\n' 'Refused: CONFIRM must match PROJECT (default searxng). Backups are retained under /tmp.'; exit 1; }
	@umask 077; backup=$$(mktemp -d /tmp/web-backend-backup-XXXXXXXX); \
	for volume in $$(docker volume ls -q --filter label=com.docker.compose.project=$(PROJECT)); do \
	 docker run --rm --pull=never -v "$$volume:/data:ro" -v "$$backup:/backup" alpine sh -c 'tar -czf "/backup/$$1.bak" -C /data . && chown "$$2:$$3" "/backup/$$1.bak"' sh "$$volume" "$$(id -u)" "$$(id -g)" || exit; done; \
	printf 'Backups retained: %s\n' "$$backup"; \
	$(COMPOSE) --profile '*' down --volumes

push: ## Push current branch to both required SSH remotes
	@for remote in github gitlab; do git push $$remote "$$(git branch --show-current)" || exit; done
