# USER_DOC

## Overview of Provided Services
This stack provides:
- NGINX: HTTPS reverse proxy and only public entrypoint (port 443)
- WordPress: PHP application service (internal)
- MariaDB: relational database for WordPress (internal)

## Start and Stop the Project
Start:
```bash
make up
```

Stop containers:
```bash
make down
```

Stop and remove containers + volumes:
```bash
make clean
```

Restart:
```bash
make restart
```

## Access Website and Administration Panel
Before accessing, ensure host resolution exists for `jopedro-.42.fr`.

Website:
- `https://jopedro-.42.fr`

Admin panel:
- `https://jopedro-.42.fr/wp-admin`

## Locate and Manage Credentials
Credentials are stored in local secret files:
- `secrets/db_root_password.txt`
- `secrets/db_password.txt`
- `secrets/wp_admin_password.txt`
- `secrets/wp_user_password.txt`

Management notes:
- Keep these files private and never publish values
- Update values locally, then restart with `make restart`
- Do not hardcode credentials inside Dockerfiles

## Check Services Are Running Correctly
Container state:
```bash
make ps
```

Logs:
```bash
make logs
```

Expected healthy state:
- `mariadb` is `Up`
- `wordpress` is `Up`
- `nginx` is `Up`
- only NGINX exposes host port `443`
