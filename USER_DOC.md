# User documentation

This guide covers the Inception WordPress site for the login `aurrakot`.
Administrative setup is described in [DEV_DOC.md](DEV_DOC.md).

## Services

The stack runs three dedicated containers:

- **NGINX** accepts HTTPS connections on port 443 and serves the WordPress
  site.
- **WordPress/PHP-FPM** runs the website and its administration interface.
- **MariaDB** stores the WordPress database.

Only NGINX publishes a port to the host. The services communicate over the
private `inception` Docker network.

## Start and stop

Run these commands from the repository root on the Linux VM:

```sh
make          # Build images if needed and start the stack
make stop     # Stop containers without removing them
make start    # Start stopped containers
make down     # Stop and remove containers and network
```

Starting the project requires `srcs/.env` and all four local secret files to
exist. See [DEV_DOC.md](DEV_DOC.md#initial-setup) if they have not been set up.
Removing containers with `make down` does not remove the persistent site or
database data.

## Open the site

Make sure `aurrakot.42.fr` resolves to the VM's IP address on the device used
to browse the site. Open:

- Website: <https://aurrakot.42.fr>
- WordPress administration: <https://aurrakot.42.fr/wp-admin/>

NGINX generates a self-signed TLS certificate on first startup. A browser
certificate warning is expected; the connection is still served over HTTPS.

## Accounts and credentials

The WordPress administrator username is configured by `WP_ADMIN_USER` in
`srcs/.env` (the example uses `aurrakot`). Its password is held locally in
`secrets/wp_admin_password.txt`. The second WordPress account is configured
by `WP_USER` and its password is in `secrets/wp_user_password.txt`.

Database credentials are stored in `secrets/db_password.txt` and
`secrets/db_root_password.txt`. These files are local inputs to Docker secrets;
they are not intended to be published or committed. Do not paste their
contents into support requests or documentation.

To change an account password, use the WordPress administration interface or
the MariaDB tools as appropriate. Changing a secret file after the first
initialization does not automatically update an existing WordPress or
database account.

## Check service health

From the repository root:

```sh
make ps
make logs
```

`make ps` should show the `mariadb`, `wordpress`, and `nginx` services running.
MariaDB has a Compose health check; WordPress waits for MariaDB to become
healthy before starting. Use `Ctrl+C` to stop following `make logs`; this does
not stop the containers.

## Persistent data

The database is stored under `/home/aurrakot/data/mariadb` and the WordPress
files under `/home/aurrakot/data/wordpress` on the VM. These paths survive a
normal container stop or removal. **Do not run `make fclean` or `make re`
unless you intend to delete the site's persistent data.**
