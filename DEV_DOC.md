# Developer Documentation

## Setting Up the Environment from Scratch

### Prerequisites
- Linux VM with `docker`, `docker compose` (v2), `make`, and `git`.
- Add the local domain to `/etc/hosts`:
  ```bash
  echo "127.0.0.1 udemirci.42.fr" | sudo tee -a /etc/hosts
  ```

### Configuration Files and Secrets
Because `.env` and `secrets/` are gitignored, create them locally before building:

1. Create `secrets/db_password.txt`, `secrets/db_root_password.txt`, and `secrets/credentials.txt` (`WP_ADMIN_PASSWORD=...`, `WP_USER_PASSWORD=...`).
2. Create `srcs/.env` with `DOMAIN_NAME`, `LOGIN`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_HOST`, `MYSQL_PORT`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, `WP_USER_EMAIL`, and `WP_USER_ROLE`.

## Building and Launching the Project

The root `Makefile` wraps Docker Compose (`srcs/docker-compose.yml`):

```bash
make        # Creates $(HOME)/data/{mariadb,wordpress} and runs docker compose up -d --build
make down   # Stops and removes containers and the Docker network
make re     # Rebuilds images and restarts containers without deleting data
make clean  # Runs docker compose down -v --rmi all
make fclean # Runs clean, docker system prune -af, and removes $(HOME)/data/{mariadb,wordpress}
```

## Managing Containers and Volumes

- **List running containers:**
  ```bash
  docker compose -f srcs/docker-compose.yml ps
  ```
- **View logs (all or per service):**
  ```bash
  docker compose -f srcs/docker-compose.yml logs -f
  docker logs mariadb
  ```
- **Open a shell or run commands inside a container:**
  ```bash
  docker exec -it mariadb mariadb -u wpuser -p
  docker exec -it wordpress bash
  docker exec -it nginx bash
  ```
- **Inspect volumes and network:**
  ```bash
  docker volume ls
  docker volume inspect srcs_mariadb_data srcs_wordpress_data
  docker network ls
  ```

## Data Storage and Persistence

Persistent data is managed by two Docker named volumes (`mariadb_data` and `wordpress_data`) configured in `srcs/docker-compose.yml` using the `local` driver with `o: bind`:

- **MariaDB data:** stored on the host at `/home/udemirci/data/mariadb` and mounted to `/var/lib/mysql`.
- **WordPress files:** stored on the host at `/home/udemirci/data/wordpress` and mounted to `/var/www/html` in both `wordpress` and `nginx`.

Because data resides on the host filesystem and each service's `init.sh` skips re-initialization when existing data is detected (`/var/lib/mysql/$MYSQL_DATABASE` and `/var/www/html/wp-config.php`), all database records and site files persist across `make down`/`make up`, container restarts, and VM reboots.
