#!/bin/sh
set -eu
mkdir -p backups
stamp=$(date +%Y%m%d-%H%M%S)
target="backups/$stamp"
mkdir -m 700 "$target"
docker compose exec -T db sh -c 'exec pg_dump -U "$POSTGRES_USER" -Fc odoo' > "$target/database.dump"
docker compose exec -T odoo tar -C /var/lib/odoo -cf - filestore > "$target/filestore.tar"
chmod 600 "$target/database.dump" "$target/filestore.tar"
echo "Backup saved to $target"
