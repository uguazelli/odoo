#!/bin/sh
set -eu
case "${ODOO_MASTER_PASSWORD:-}" in
  *[!a-zA-Z0-9_-]*|'') echo "Set ODOO_MASTER_PASSWORD to a long alphanumeric secret in .env" >&2; exit 1 ;;
esac
umask 077
cp /etc/odoo/odoo.conf /tmp/odoo-runtime.conf
printf '\nadmin_passwd = %s\n' "$ODOO_MASTER_PASSWORD" >> /tmp/odoo-runtime.conf
export ODOO_RC=/tmp/odoo-runtime.conf
exec /entrypoint.sh odoo
