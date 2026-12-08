COMPOSE = docker compose -f srcs/docker-compose.yml
LOGIN   = $(shell grep '^LOGIN=' srcs/.env 2>/dev/null | cut -d= -f2)
DATA    = /home/$(LOGIN)/data

all: up

check:
	@test -n "$(LOGIN)" || { echo "Missing srcs/.env or LOGIN"; exit 1; }
	@for f in db_password db_root_password wp_admin_password wp_user_password; do \
		test -s secrets/$$f.txt || { echo "Missing secrets/$$f.txt"; exit 1; }; \
	done

up: check
	@mkdir -p $(DATA)/mariadb $(DATA)/wordpress
	$(COMPOSE) up -d --build

down: check
	$(COMPOSE) down

stop: check
	$(COMPOSE) stop

start: check
	$(COMPOSE) start

ps: check
	$(COMPOSE) ps

logs: check
	$(COMPOSE) logs -f

clean: check
	$(COMPOSE) down --rmi all

fclean: check
	$(COMPOSE) down --rmi all --volumes
	sudo rm -rf $(DATA)

re: fclean
	$(MAKE) up

.PHONY: all check up down stop start ps logs clean fclean re
