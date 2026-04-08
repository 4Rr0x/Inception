FROM alpine:3.22

RUN apk add --no-cache nginx openssl gettext

COPY conf/default.conf /etc/nginx/http.d/default.conf.template
COPY tools/nginx-entrypoint.sh /usr/local/bin/nginx-entrypoint.sh

RUN chmod +x /usr/local/bin/nginx-entrypoint.sh \
	&& mkdir -p /run/nginx /var/www/html

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/nginx-entrypoint.sh"]
