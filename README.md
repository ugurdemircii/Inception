*This project has been created as part of the 42 curriculum by udemirci.*

# Inception

## Description

**Inception** is a system administration project focused on containerizing and orchestrating a multi-service web infrastructure using **Docker** and **Docker Compose** inside a Virtual Machine.

The goal of the project is to build a secure, modular, and persistent WordPress stack from scratch — writing custom `Dockerfile`s based on the penultimate stable version of Debian (`debian:bookworm`), configuring each service manually, isolating inter-container communication on a dedicated Docker network, and exposing only HTTPS (port `443` with TLSv1.2/TLSv1.3) to the outside world.

---

## Project Description

### Architecture & Included Sources

The infrastructure consists of three dedicated containers managed through `srcs/docker-compose.yml` and launched via the root `Makefile`:

- **NGINX (`srcs/requirements/nginx/`)**: Acts as the sole entry point (reverse proxy) into the infrastructure on port `443` using a self-signed SSL/TLS certificate (TLSv1.2 and TLSv1.3 only). Serves static assets directly from `/var/www/html` and forwards `.php` requests over FastCGI to `wordpress:9000`.
- **WordPress + PHP-FPM (`srcs/requirements/wordpress/`)**: Runs PHP 8.2 FPM (without NGINX) listening on TCP port `9000`. On first launch, `tools/init.sh` waits for MariaDB to be ready, downloads and configures WordPress via WP-CLI, creates the administrator and author accounts, and starts `php-fpm8.2 -F` as PID 1.
- **MariaDB (`srcs/requirements/mariadb/`)**: Runs the MariaDB relational database server listening on `0.0.0.0:3306` within the private Docker network. On first launch, `tools/init.sh` initializes the database directory if empty, creates the WordPress database and user, secures the database root account, and starts `mariadbd` as PID 1.

### Main Design Choices

- **Base image (`debian:bookworm`)**: Uses Debian's penultimate stable release rather than `:latest` to ensure reproducible builds and avoid unexpected upstream breaking changes.
- **Proper PID 1 handling (`exec`)**: Each container's `init.sh` performs idempotent initialization and finishes with `exec` (`exec mariadbd`, `exec php-fpm8.2 -F`, `exec nginx -g "daemon off;"`) so the main service runs in the foreground as PID 1, receives `SIGTERM` cleanly, and triggers `restart: always` on crashes.
- **PHP-FPM `ondemand` process manager**: Configured in `www.conf` to spawn PHP workers only when requests arrive and terminate idle workers after `10s`, reducing memory usage in a VM environment.
- **Zero hardcoded credentials**: Non-sensitive settings live in `srcs/.env`, while all passwords are stored locally in `secrets/` and mounted read-only at `/run/secrets/` via Docker secrets. Both `srcs/.env` and `secrets/` are excluded from Git via `.gitignore`.
- **Strict `.dockerignore` whitelist**: Each service ignores all files by default (`*`) and only includes `conf/` and `tools/`, preventing stray files from leaking into the build context or invalidating build cache.

### Key Comparisons

#### Virtual Machines vs Docker
- **Virtual Machines** virtualize hardware through a hypervisor and run a complete guest operating system with its own kernel. They provide strong hardware-level isolation but consume significant RAM, CPU, and disk space, and take longer to boot.
- **Docker containers** share the host's Linux kernel and isolate processes, filesystems, and networks using Linux **namespaces** and **cgroups**. They are lightweight, start in seconds, and make service packaging and reproducibility much easier.

#### Secrets vs Environment Variables
- **Environment variables (`.env`)** are convenient for non-sensitive configuration (domain names, database names, ports, usernames), but they can be inspected via `docker inspect`, process environments, or crash logs.
- **Docker Secrets (`secrets/`)** mount sensitive data (passwords, credentials) as read-only files under `/run/secrets/` inside only the containers that explicitly require them, reducing the risk of accidental exposure in image layers, shell history, or `docker inspect` output.

#### Docker Network vs Host Network
- **Host Network (`network_mode: host`)** removes network isolation and binds container ports directly to the host's network interfaces, exposing internal services like MariaDB (`3306`) and PHP-FPM (`9000`) to the host.
- **Docker Bridge Network (`inception`)** places containers on an isolated virtual network with Docker's embedded DNS server. Containers resolve each other by service name (`mariadb`, `wordpress`) while only the explicitly published NGINX port (`443`) is reachable from the host.

#### Docker Volumes vs Bind Mounts
- **Bind mounts** directly map an arbitrary host path into a container without Docker managing the lifecycle or metadata of the storage unit.
- **Docker Named Volumes** are first-class objects managed by Docker (`docker volume ls`, `docker volume inspect`), making storage sharing and lifecycle management explicit. In this project, two named volumes (`mariadb_data` and `wordpress_data`) use the `local` driver with `o: bind` to store persistent data cleanly under `/home/udemirci/data/` on the host.

---

## Instructions

### 1. Prerequisites
- A Linux Virtual Machine with `docker`, `docker compose` (v2), and `make` installed.
- Configure local domain resolution in `/etc/hosts`:
  ```bash
  echo "127.0.0.1 udemirci.42.fr" | sudo tee -a /etc/hosts
  ```

### 2. Local Configuration (`.env` and `secrets/`)
Create `srcs/.env` and the `secrets/` files locally (these are ignored by Git):

```bash
mkdir -p secrets
printf "<your_db_password>" > secrets/db_password.txt
printf "<your_db_root_password>" > secrets/db_root_password.txt
cat << 'EOF' > secrets/credentials.txt
WP_ADMIN_PASSWORD=<your_wp_admin_password>
WP_USER_PASSWORD=<your_wp_user_password>
EOF
```

Example `srcs/.env`:
```env
DOMAIN_NAME=udemirci.42.fr
LOGIN=udemirci
NGINX_PORT=443

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_HOST=mariadb
MYSQL_PORT=3306

WP_TITLE=Inception
WP_ADMIN_USER=udemirci
WP_ADMIN_EMAIL=udemirci@student.42.fr
WP_USER=wp_author
WP_USER_EMAIL=author@udemirci.42.fr
WP_USER_ROLE=author
```

### 3. Build and Run
From the repository root:
```bash
make        # Create data directories, build images, and start all services
make down   # Stop and remove containers and network (preserves data)
make re     # Rebuild and restart services without deleting data
make clean  # Stop containers and remove project images and Docker volume entries
make fclean # Full cleanup including Docker system prune and host data directories
```

Once started, access the site at `https://udemirci.42.fr` and the admin dashboard at `https://udemirci.42.fr/wp-admin`.

---

## Resources

### Technical References
- [Docker Documentation](https://docs.docker.com/) — Dockerfiles, networking, volumes, and best practices
- [Docker Compose Specification](https://docs.docker.com/compose/) — Services, secrets, networks, and named volumes
- [NGINX Documentation](https://nginx.org/en/docs/) — TLS configuration and FastCGI reverse proxying
- [MariaDB Documentation](https://mariadb.com/kb/en/) — Server configuration (`50-server.cnf`) and database initialization
- [PHP-FPM Configuration](https://www.php.net/manual/en/install.fpm.configuration.php) — Pool directives and `ondemand` process management
- [WP-CLI Handbook](https://make.wordpress.org/cli/handbook/) — Automated WordPress installation and configuration
- [OpenSSL Documentation](https://www.openssl.org/docs/) — Generating self-signed X.509 SSL certificates

### Use of AI
AI tools were used as a learning and troubleshooting assistant throughout the project, specifically for:
- Explaining Docker, Linux permissions, namespaces, FastCGI, and reverse proxy concepts.
- Reviewing configuration files (`nginx.conf`, `www.conf`, `50-server.cnf`, `docker-compose.yml`, `Makefile`) against 42 subject requirements.
- Debugging runtime issues encountered during clean builds (such as MariaDB's `MYSQL_HOST` client override and adding `php8.2-zip` for WP-CLI archive extraction).
- Structuring and drafting the project documentation (`README.md`, `USER_DOC.md`, `DEV_DOC.md`).

All configurations, scripts, port-change scenarios, and persistence behaviors were manually tested, verified, and understood in both local and VM environments.
