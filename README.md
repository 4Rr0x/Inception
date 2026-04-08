*This project has been created as part of the 42 curriculum by jopedro-*

# Inception

## Description
Inception is a system administration project where a small web infrastructure is built with Docker Compose inside a virtual machine.

The stack contains three services, each in its own container:
- NGINX (TLS termination on port 443)
- WordPress + PHP-FPM
- MariaDB

The project uses:
- Custom Dockerfiles for each service in `srcs/requirements/`
- Docker named volumes for persistent WordPress and MariaDB data
- Docker secrets for passwords
- A custom bridge network for inter-container communication

### Project Description, Docker Usage, and Included Sources
Docker is used to isolate each service and keep reproducible builds through Dockerfiles and Compose orchestration.

Main included sources in this repository:
- `srcs/docker-compose.yml`
- `srcs/.env`
- `srcs/requirements/mariadb/*`
- `srcs/requirements/wordpress/*`
- `srcs/requirements/nginx/*`
- `secrets/*.txt` (local-only credentials)
- `Makefile`

Main design choices:
- Dedicated container per service (NGINX, WordPress, MariaDB)
- TLS handled only at the reverse proxy layer (NGINX)
- Persistent data outside container filesystem (`/home/jopedro-/data/...`)
- Credentials provided through Docker secrets and environment variable references

### Comparisons
#### Virtual Machines vs Docker
- VM: virtualizes full OS, heavier, slower to start
- Docker: process-level isolation, lighter, faster, simpler service composition

#### Secrets vs Environment Variables
- Secrets: better for sensitive values, mounted as files, not hardcoded in images
- Environment variables: useful for non-secret configuration and references

#### Docker Network vs Host Network
- Docker bridge network: isolated service communication with DNS service names
- Host network: less isolation; forbidden by project rules

#### Docker Volumes vs Bind Mounts
- Docker named volumes: managed lifecycle, stable persistence abstraction
- Bind mounts: direct host path mapping; not allowed for mandatory storage volumes in this project ruleset

## Instructions
### Prerequisites
- Linux VM
- Docker Engine
- Docker Compose (`docker-compose` or `docker compose`)
- Domain resolution entry in `/etc/hosts`:
  - `127.0.0.1 jopedro-.42.fr` (or your VM/local IP)

### Configuration
1. Fill `secrets/db_root_password.txt`
2. Fill `secrets/db_password.txt`
3. Fill `secrets/wp_admin_password.txt`
4. Fill `secrets/wp_user_password.txt`
5. Review `srcs/.env`

### Build and Run
```bash
make up
```

### Useful Commands
```bash
make ps
make logs
make down
make clean
make restart
```

### Access
- Website: `https://jopedro-.42.fr`
- WordPress admin panel: `https://jopedro-.42.fr/wp-admin`

## Resources
Classic references:
- Docker docs: https://docs.docker.com/
- Docker Compose docs: https://docs.docker.com/compose/
- NGINX docs: https://nginx.org/en/docs/
- MariaDB docs: https://mariadb.com/kb/en/documentation/
- WordPress docs: https://wordpress.org/documentation/
- WP-CLI docs: https://developer.wordpress.org/cli/commands/

AI usage in this project:
- Used for troubleshooting typo/syntax/runtime issues in Dockerfiles, shell scripts, and service configs
- Used to speed up log analysis and identify failing startup paths
- Used to draft and structure project documentation

All AI-generated suggestions were manually reviewed, adjusted, and validated by running the stack and checking container behavior.
