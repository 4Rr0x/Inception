# DEV_DOC

## Environment Setup From Scratch
Prerequisites:
- Linux VM
- Docker Engine installed and running
- Docker Compose available (`docker-compose` or `docker compose`)

Repository structure to keep:
- `Makefile` at project root
- `srcs/docker-compose.yml`
- `srcs/.env`
- `srcs/requirements/*` (Dockerfiles, conf, tools)
- `secrets/*.txt` (local secrets only)

Required local configuration:
1. Fill secret files in `secrets/`
2. Validate `srcs/.env` values (`DOMAIN_NAME`, DB/WP vars, data paths)
3. Ensure `/etc/hosts` resolves `jopedro-.42.fr` to local/VM IP

## Build and Launch With Makefile and Docker Compose
Initialize host data paths:
```bash
make init
```

Build and start:
```bash
make up
```

Stop:
```bash
make down
```

Restart:
```bash
make restart
```

Follow logs:
```bash
make logs
```

## Manage Containers and Volumes
List project containers:
```bash
make ps
```

Remove stack and project volumes:
```bash
make clean
```

Remove unused Docker objects:
```bash
make fclean
```

Inspect volume mapping:
```bash
docker volume inspect mariadb_data wordpress_data
```

## Data Storage and Persistence
Persistent data locations:
- MariaDB data: `/home/jopedro-/data/mariadb`
- WordPress files: `/home/jopedro-/data/wordpress`

How persistence works:
- Compose defines named volumes (`mariadb_data`, `wordpress_data`)
- Volumes point to host paths via driver options
- Data survives container recreation (`make down` followed by `make up`)

Persistence validation:
1. Create content in WordPress
2. Run `make down`
3. Run `make up`
4. Confirm content still exists
