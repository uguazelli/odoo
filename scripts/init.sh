#!/bin/sh
set -eu
mode="${1:-demo}"
case "$mode" in
  demo) demo_flag=--with-demo ;;
  clean) demo_flag= ;;
  *) echo "Usage: scripts/init.sh [demo|clean]" >&2; exit 1 ;;
esac
printf 'Odoo administrator email: '
read -r admin_user
printf 'Odoo administrator password: '
stty -echo
read -r admin_password
stty echo
printf '\n'
[ -n "$admin_user" ] && [ -n "$admin_password" ] || { echo "Credentials required" >&2; exit 1; }
docker compose up -d db
docker compose run --rm --no-deps -e ADMIN_USER="$admin_user" -e ADMIN_PASSWORD="$admin_password" --entrypoint /bin/bash odoo -c '
  until pg_isready -h "$HOST" -U "$USER" -d postgres; do sleep 2; done
  exec odoo db --db_host "$HOST" --db_user "$USER" --db_password "$PASSWORD" init odoo --username "$ADMIN_USER" --password "$ADMIN_PASSWORD" '"$demo_flag"'
'
unset admin_password
docker compose up -d
