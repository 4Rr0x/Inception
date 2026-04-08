COMPOSE_FILE = srcs/docker-compose.yml
ENV_FILE = srcs/.env

ifeq ($(shell docker-compose version >/dev/null 2>&1; echo $$?), 0)
DC = docker-compose
else ifeq ($(shell docker compose version >/dev/null 2>&1; echo $$?), 0)
DC = docker compose
else
$(error Docker Compose not found)
endif

DATA_ROOT = /home/$(USER)/data
WP_DATA = $(DATA_ROOT)/wordpress
DB_DATA = $(DATA_ROOT)/mariadb

all: up

init:
	mkdir -p $(WP_DATA) $(DB_DATA)

up: init
	$(DC) --env-file $(ENV_FILE) -f $(COMPOSE_FILE) up -d --build

down:
	$(DC) --env-file $(ENV_FILE) -f $(COMPOSE_FILE) down

restart: down up

logs:
	$(DC) --env-file $(ENV_FILE) -f $(COMPOSE_FILE) logs -f

ps:
	$(DC) --env-file $(ENV_FILE) -f $(COMPOSE_FILE) ps

clean:
	$(DC) --env-file $(ENV_FILE) -f $(COMPOSE_FILE) down -v

fclean: clean
	docker system prune -af

re: restart
