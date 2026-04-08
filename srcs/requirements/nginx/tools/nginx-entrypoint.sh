#!/bin/sh
set -eu

: "${DOMAIN_NAME:?Missing DOMAIN_NAME}"

mkdir -p /etc/ssl/private /etc/ssl/certs

if [ ! -f /etc/ssl/private/inception.key ] || [ ! -f /etc/ssl/certs/inception.crt ]; then
	openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
		-keyout /etc/ssl/private/inception.key \
		-out /etc/ssl/certs/inception.crt \
		-subj "/C=PT/ST=Porto/L=Porto/O=42/OU=student/CN=${DOMAIN_NAME}"
fi

envsubst '${DOMAIN_NAME}' < /etc/nginx/http.d/default.conf.template > /etc/nginx/http.d/default.conf

exec nginx -g 'daemon off;'
