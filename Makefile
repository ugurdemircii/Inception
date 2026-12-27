COMPOSE_FILE = srcs/docker-compose.yml
DATA_DIR = $(HOME)/data

all: up

up:
	mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	docker compose -f $(COMPOSE_FILE) up -d --build

down:
	docker compose -f $(COMPOSE_FILE) down

clean:
	docker compose -f $(COMPOSE_FILE) down -v --rmi all

fclean: clean
	docker system prune -af
	sudo rm -rf $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress

re: down up

.PHONY: all up down clean fclean re
