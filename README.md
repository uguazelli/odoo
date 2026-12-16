# Odoo learning environment

Odoo Community 20, PostgreSQL, Nginx and a sample custom add-on. The sample adds a field to contacts, visible in developer tools. CRM, Sales, Purchase, Inventory and Invoicing are installed by a separate command. This does not include Enterprise modules.

## Local setup

The local .env contains the database credential. Keep it private and back up securely. For a new checkout copy .env.example to .env and replace the password with a long random value.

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

Clone the repository on the VPS. Create a fresh .env from .env.example and set a unique database password and TUNNEL_NETWORK to the existing connector's Docker network name. Ensure that network exists and the existing cloudflared container is attached. Use a separate database password on the VPS.

Initialize with `./scripts/init.sh clean` and run `./scripts/install-apps.sh`. Then start the optional tunnel proxy:

```sh
docker compose --profile tunnel up -d
```

Configure a Cloudflare published application hostname to use the HTTP origin `http://odoo-learning:80`. The alias is visible to cloudflared only when both share the specified Docker network. Configure Cloudflare Access to restrict the hostname to your identity, and enable WebSockets. Apply this policy before publishing the route. Choose your actual hostname and confirm Cloudflare DNS and tunnel routing in your account. The public URL needs HTTPS. Odoo's database manager is blocked by Nginx.

For later VPS operations use the tunnel profile when starting or stopping the complete stack, for example `docker compose --profile tunnel down`. The local proxy remains bound to VPS loopback. The tunnel profile starts a second proxy on the shared network and does not publish a host port.

This configuration uses Odoo's threaded server, which handles WebSockets on port 8069. For a heavier deployment, use workers and configure a proxy route to Odoo's gevent port. Secure the VPS and arrange separate monitoring and offsite backups before storing valuable data.

## Backups and restore

`./scripts/backup.sh` saves a PostgreSQL custom dump and Odoo filestore under backups/. Keep both together and copy them to encrypted offsite storage. The script is manual and does not schedule backups. For strict consistency stop application writes during backup.

To restore, stop Odoo, restore the dump to an empty database called odoo with PostgreSQL `pg_restore`, and restore the matching filestore archive into the Odoo data volume. A restore replaces existing data. Test this process on an isolated copy before relying on it.

## Add-ons

Place compatible Odoo 20 Community add-ons in addons/. Review third-party module licenses and compatibility before installing them. Restart Odoo and update the apps list in developer mode. Odoo and PostgreSQL images are pinned to a major version or release; review upgrades and backups before changing them.
