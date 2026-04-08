#!/bin/sh
set -eu

: "${DOMAIN_NAME:?Missing DOMAIN_NAME}"
: "${MYSQL_DATABASE:?Missing MYSQL_DATABASE}"
: "${MYSQL_USER:?Missing MYSQL_USER}"
: "${WP_TITLE:?Missing WP_TITLE}"
: "${WP_ADMIN_USER:?Missing WP_ADMIN_USER}"
: "${WP_ADMIN_EMAIL:?Missing WP_ADMIN_EMAIL}"
: "${WP_USER:?Missing WP_USER}"
: "${WP_USER_EMAIL:?Missing WP_USER_EMAIL}"
: "${MYSQL_PASSWORD_FILE:?Missing MYSQL_PASSWORD_FILE}"
: "${WP_ADMIN_PASSWORD_FILE:?Missing WP_ADMIN_PASSWORD_FILE}"
: "${WP_USER_PASSWORD_FILE:?Missing WP_USER_PASSWORD_FILE}"

if echo "$WP_ADMIN_USER" | tr '[:upper:]' '[:lower:]' | grep -Eq 'admin|administrator'; then
	echo "Invalid WP_ADMIN_USER: must not contain admin/administrator"
	exit 1
fi

MYSQL_PASSWORD="$(cat "$MYSQL_PASSWORD_FILE")"
WP_ADMIN_PASSWORD="$(cat "$WP_ADMIN_PASSWORD_FILE")"
WP_USER_PASSWORD="$(cat "$WP_USER_PASSWORD_FILE")"

WP_PATH="/var/www/html"

mkdir -p "$WP_PATH"
cd "$WP_PATH"

if [ ! -f wp-load.php ]; then
	wp core download --allow-root
fi

if [ ! -f wp-config.php ]; then
	wp config create --allow-root \
		--dbname="$MYSQL_DATABASE" \
		--dbuser="$MYSQL_USER" \
		--dbpass="$MYSQL_PASSWORD" \
		--dbhost="mariadb:3306"
fi

i=0
until mariadb-admin --host=mariadb --port=3306 --user="$MYSQL_USER" --password="$MYSQL_PASSWORD" ping >/dev/null 2>&1; do
	i=$((i + 1))
	if [ "$i" -gt 60 ]; then
		echo "WordPress DB wait timeout"
		exit 1
	fi
	sleep 1
done

if ! wp core is-installed --allow-root >/dev/null 2>&1; then
	wp core install --allow-root \
		--url="https://$DOMAIN_NAME" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL"
fi

if ! wp user get "$WP_USER" --field=ID --allow-root >/dev/null 2>&1; then
	if wp user list --field=user_email --allow-root | grep -Fx "$WP_USER_EMAIL" >/dev/null 2>&1; then
		echo "Skipping user creation: email '$WP_USER_EMAIL' is already in use."
	else
		wp user create --allow-root \
			"$WP_USER" "$WP_USER_EMAIL" \
			--role=author \
			--user_pass="$WP_USER_PASSWORD"
	fi
fi

chown -R www-data:www-data "$WP_PATH"

exec php-fpm8.2 -F
