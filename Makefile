COMPOSE_FILE = srcs/docker-compose.yml
DATA_DIR = /home/udemirci/data

all: up

up:
	mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	docker compose -f $(COMPOSE_FILE) up -d --build

down:
	docker compose -f $(COMPOSE_FILE) down

re: down up

.PHONY: all up down re
