#!/bin/sh
set -eu

: "${MYSQL_DATABASE:?Missing MYSQL_DATABASE}"
: "${MYSQL_USER:?Missing MYSQL_USER}"
: "${MYSQL_ROOT_PASSWORD_FILE:?Missing MYSQL_ROOT_PASSWORD_FILE}"
: "${MYSQL_PASSWORD_FILE:?Missing MYSQL_PASSWORD_FILE}"

ROOT_PWD="$(cat "$MYSQL_ROOT_PASSWORD_FILE")"
USER_PWD="$(cat "$MYSQL_PASSWORD_FILE")"

sql_escape() {
    printf "%s" "$1" | sed "s/'/''/g"
}

ROOT_PWD_ESCAPED="$(sql_escape "$ROOT_PWD")"
USER_PWD_ESCAPED="$(sql_escape "$USER_PWD")"

DATA_DIR="/var/lib/mysql"
SOCKET="/run/mysqld/mysqld.sock"

install -d -o mysql -g mysql /run/mysqld

wait_for_socket() {
	i=0
	until mariadb-admin --socket="$SOCKET" ping >/dev/null 2>&1; do
		i=$((i + 1))
		if [ "$i" -gt 60 ]; then
			echo "MariaDB init timeout"
			exit 1
		fi
		sleep 1
	done
}

if [ ! -d "$DATA_DIR/mysql" ]; then
	mariadb-install-db --user=mysql --datadir="$DATA_DIR"

	mysqld --user=mysql --datadir="$DATA_DIR" --skip-networking --socket="$SOCKET" & PID="$!"
	wait_for_socket

	mariadb --socket="$SOCKET" <<-SQL
		ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PWD_ESCAPED}';
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${USER_PWD_ESCAPED}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
		FLUSH PRIVILEGES;
SQL

	mariadb-admin --socket="$SOCKET" -uroot -p"$ROOT_PWD" shutdown
	wait "$PID"
else
	mysqld --user=mysql --datadir="$DATA_DIR" --skip-networking --socket="$SOCKET" & PID="$!"
	wait_for_socket

	mariadb --socket="$SOCKET" -uroot -p"$ROOT_PWD" <<-SQL
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${USER_PWD_ESCAPED}';
		ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${USER_PWD_ESCAPED}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
		FLUSH PRIVILEGES;
SQL

	mariadb-admin --socket="$SOCKET" -uroot -p"$ROOT_PWD" shutdown
	wait "$PID"
fi

exec mysqld --user=mysql --datadir="$DATA_DIR"
