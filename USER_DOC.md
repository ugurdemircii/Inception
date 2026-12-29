# User Documentation

## Services Provided

This stack runs three containerized services working together to host a WordPress website over HTTPS:

- **NGINX**: Web server and HTTPS reverse proxy (port `443`, TLSv1.2/TLSv1.3).
- **WordPress (PHP-FPM)**: Runs the WordPress application and processes PHP requests.
- **MariaDB**: Stores all WordPress content, users, posts, and comments.

## Starting and Stopping the Project

Run all commands from the root of the repository:

- **Start (build and launch):**
  ```bash
  make
  ```
- **Stop (keeps all website and database data):**
  ```bash
  make down
  ```
- **Restart after configuration changes:**
  ```bash
  make re
  ```

## Accessing the Website and Administration Panel

1. Ensure `127.0.0.1 udemirci.42.fr` is present in `/etc/hosts`.
2. Open the website in your browser:
   - **Website:** `https://udemirci.42.fr`
   - **Admin Dashboard:** `https://udemirci.42.fr/wp-admin`
3. Accept the browser warning for the self-signed SSL certificate (*Advanced → Proceed*).

## Locating and Managing Credentials

Credentials are stored locally and excluded from Git:

- **Passwords (`secrets/`):**
  - `secrets/db_password.txt` — MariaDB WordPress user password
  - `secrets/db_root_password.txt` — MariaDB root password
  - `secrets/credentials.txt` — WordPress administrator (`WP_ADMIN_PASSWORD`) and author (`WP_USER_PASSWORD`) passwords
- **Usernames and general settings (`srcs/.env`):**
  - Contains `DOMAIN_NAME`, `MYSQL_DATABASE`, `MYSQL_USER`, `WP_ADMIN_USER`, and `WP_USER`.

To update credentials for a fresh installation, edit the corresponding files in `secrets/` or `srcs/.env`, then reset and rebuild with `make fclean && make`.

## Checking That Services Are Running Correctly

- **Check container status** (all three should be `Up`):
  ```bash
  docker compose -f srcs/docker-compose.yml ps
  ```
- **Inspect service logs:**
  ```bash
  docker compose -f srcs/docker-compose.yml logs
  ```
- **Verify HTTPS and TLS connection:**
  ```bash
  curl -vkI https://udemirci.42.fr
  ```
