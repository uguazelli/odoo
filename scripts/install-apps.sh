#!/bin/sh
set -eu
docker compose run --rm --no-deps --entrypoint /bin/bash odoo -c 'exec odoo -d odoo --db_host "$HOST" --db_user "$USER" --db_password "$PASSWORD" -i crm,sale_management,purchase,stock,account,learning_example --stop-after-init'
docker compose restart odoo
