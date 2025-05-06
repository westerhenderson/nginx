#!/bin/sh
set -e

: "${PHP_FPM_HOST:?need PHP_FPM_HOST}"
: "${PHP_FPM_PORT:?need PHP_FPM_PORT}"

envsubst '${PHP_FPM_HOST} ${PHP_FPM_PORT}' \
  < /etc/nginx/nginx.conf.tpl \
  > /etc/nginx/nginx.conf

exec "$@"
