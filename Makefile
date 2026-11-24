DOCKER ?= docker
COMPOSE = $(DOCKER) compose --env-file srcs/.env -f srcs/docker-compose.yml

.DEFAULT_GOAL := all
.PHONY: all secrets tls config build up stop start restart down logs status db-check wp-check wp-users https-check audit-secrets

all: up

secrets:
	sh srcs/tools/setup-secrets.sh

tls:
	sh srcs/tools/setup-tls.sh

config:
	$(COMPOSE) config --quiet

build: config
	$(COMPOSE) build

up: config
	$(COMPOSE) up --build --wait --wait-timeout 120

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

restart:
	$(COMPOSE) restart

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs --tail=60

status:
	$(COMPOSE) ps

db-check:
	$(COMPOSE) exec -T mariadb /usr/local/bin/db-healthcheck
	@echo 'MariaDB authenticated query succeeded.'

wp-check:
	$(COMPOSE) exec -T wordpress /usr/local/bin/wordpress-healthcheck
	@echo 'WordPress FastCGI and database query succeeded.'

wp-users:
	$(COMPOSE) exec -T wordpress /usr/local/bin/wpctl user list --fields=user_login,roles --format=table

https-check:
	sh srcs/tools/check-https.sh

audit-secrets:
	sh srcs/tools/audit-git.sh
