# Odoo learning environment

Odoo Community 20, PostgreSQL and a sample custom add-on. The sample adds a field to contacts, visible in developer tools. CRM, Sales, Purchase, Inventory and Invoicing are installed by a separate command. This does not include Enterprise modules.

## Local setup

The local .env contains the database credential. Keep it private and back up securely. For a new checkout copy .env.example to .env and replace both passwords with different long random alphanumeric values.

Run these commands from this directory:

```sh
./scripts/init.sh demo
./scripts/install-apps.sh
```

Enter an administrator email and password when prompted. Open http://localhost:8069 and sign in. The demo option installs sample data. Initialization creates a database named odoo and will fail if it already exists.

```sh
docker compose logs -f odoo
docker compose down
docker compose up -d
```

Stopping containers preserves the database and filestore in Docker volumes. Do not use `down -v` unless you intend to delete both.

## VPS and Cloudflare Tunnel

Clone the repository on the VPS. Create a fresh .env from .env.example and set a unique database password.

Initialize with `./scripts/init.sh clean` and run `./scripts/install-apps.sh`. Docker Compose creates the `odoo-learning-tunnel` network. Attach the existing cloudflared container to that network on the VPS, substituting its actual container name:

```sh
docker network connect odoo-learning-tunnel CLOUDFLARED_CONTAINER
```

Configure the published application `oddo.veridatapro.com` with origin `http://odoo-learning:8069`. Odoo is directly accessible to the connector on that network, and PostgreSQL stays on the separate internal network. If the connector is recreated, reconnect it to this network or add the network to its own Compose configuration. Odoo's host port binds to loopback.

Odoo disables database listing and database management operations with `list_db = False`. The manager page itself remains reachable. A separate master password protects the password change endpoint. Use Cloudflare Access to restrict the hostname to your identity, and enable WebSockets. The configuration uses Odoo's threaded server, which handles WebSockets on port 8069. Odoo's production multiprocess mode requires a reverse proxy for WebSocket routing. Arrange separate monitoring and offsite backups before storing valuable data.

## Backups and restore

`./scripts/backup.sh` saves a PostgreSQL custom dump and Odoo filestore under backups/. Keep both together and copy them to encrypted offsite storage. The script is manual and does not schedule backups. For strict consistency stop application writes during backup.

To restore, stop Odoo, restore the dump to an empty database called odoo with PostgreSQL `pg_restore`, and restore the matching filestore archive into the Odoo data volume. A restore replaces existing data. Test this process on an isolated copy before relying on it.

## Add-ons

Place compatible Odoo 20 Community add-ons in addons/. Review third-party module licenses and compatibility before installing them. Restart Odoo and update the apps list in developer mode. Odoo and PostgreSQL images are pinned to a major version or release; review upgrades and backups before changing them.

Odoo Mates add-ons are pinned in the addons/odoomates Git submodule. After cloning or pulling, run git submodule update --init --recursive before restarting Odoo. Install Accounting Community and Dynamic Accounting Reports through Apps.
