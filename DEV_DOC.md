# Developer documentation

This guide describes how to configure and run the `aurrakot` Inception stack.
Run all Docker and Make commands on the Linux virtual machine, from the
repository root.

## Prerequisites

- A Linux virtual machine with Docker Engine and the Docker Compose plugin.
- GNU Make.
- The ability to create and write to `/home/aurrakot/data/`.
- A local DNS or hosts-file entry mapping `aurrakot.42.fr` to the VM's IP
  address.

The site uses port 443 on the VM. Do not expose the database or PHP-FPM
services directly.

## Initial setup

1. Copy the example environment file into the location read by Compose:

   ```sh
   cp .env.example srcs/.env
   ```

2. Set `UID` in `srcs/.env` to the numeric user ID that owns the project data
   directories (for example, the output of `id -u`). The example value is
   `1000`; use the correct ID for the VM.

3. Review the non-secret values in `srcs/.env`. `LOGIN` must remain
   `aurrakot`; `DOMAIN_NAME` should be `aurrakot.42.fr`. `DB_HOST` should be
   `mariadb`, the Compose service name. The file also defines the database
   name and user, site title, WordPress administrator name/email, and second
   user's name/email. Keep the administrator username free of `admin` and
   `administrator`, as required by the subject.

4. Create four local password files. Use unique, strong passwords and don't
   put them into `.env` or any Dockerfile. For example, on the VM:

   ```sh
   mkdir -p secrets
   chmod 700 secrets
   umask 077
   openssl rand -base64 32 > secrets/db_password.txt
   openssl rand -base64 32 > secrets/db_root_password.txt
   openssl rand -base64 32 > secrets/wp_admin_password.txt
   openssl rand -base64 32 > secrets/wp_user_password.txt
   ```

   `.gitignore` excludes environment files and `secrets/`. Check before
   committing that no credentials have been added to tracked files.

5. Ensure the host data directories exist and are writable by the configured
   `UID`:

   ```sh
   sudo mkdir -p /home/aurrakot/data/mariadb /home/aurrakot/data/wordpress
   sudo chown -R "$(id -u):$(id -u)" /home/aurrakot/data
   ```

6. Map the domain to the VM IP on the machine where the browser runs. For a
   client outside the VM, add this line to that client's hosts file, replacing
   `<VM_IP>`:

   ```text
   <VM_IP> aurrakot.42.fr
   ```

## Build and run

The Makefile builds all three images through `srcs/docker-compose.yml` and
starts the stack in the background:

```sh
make check   # Validate LOGIN and required secret files
make up      # Create host data directories, build, and start containers
make ps      # Show service status
make logs    # Follow logs
```

`make` is an alias for `make up`. Compose loads `srcs/.env`; the Makefile also
reads `LOGIN` there to construct the host data path. The services are
`mariadb`, `wordpress`, and `nginx`; they use the private `inception` network.
Only NGINX publishes port 443.

The first WordPress startup downloads WordPress, creates `wp-config.php`,
installs the site if it has not already been installed, and creates the
configured second user. MariaDB initializes its database and user on its
first start. Initialization markers and the persistent volumes prevent
reinitialization on ordinary restarts.

## Container management

| Command | Effect |
| --- | --- |
| `make up` | Build and start the services. |
| `make ps` | Show Compose service status. |
| `make logs` | Follow logs from all services. |
| `make stop` / `make start` | Stop or restart existing containers. |
| `make down` | Remove containers and the Compose network; keep data. |
| `make clean` | Remove containers, network, and project images; keep data. |
| `make fclean` | Remove containers, images, volumes, and `/home/aurrakot/data/`. |
| `make re` | Run `fclean` and then rebuild; **destroys persistent data**. |

The Makefile's `check` prerequisite requires `srcs/.env` with a non-empty
`LOGIN` and all four secret files, including for management targets.

## Data and persistence

Compose declares two named Docker volumes:

- `db_data` stores MariaDB's `/var/lib/mysql` directory and uses
  `/home/aurrakot/data/mariadb` on the host.
- `wp_data` stores `/var/www/html` and uses
  `/home/aurrakot/data/wordpress` on the host.

The Compose file configures these named volumes with the local driver and
host directories as their backing devices. Container recreation and `make
down` preserve the data. `make fclean` removes Docker volumes and then
recursively deletes `/home/aurrakot/data/`; make a backup before using it.

To inspect volume names and mount points:

```sh
docker volume ls
docker volume inspect <volume-name>
```

## Configuration and source map

| Path | Role |
| --- | --- |
| `Makefile` | Validation and lifecycle commands. |
| `srcs/.env` | Local non-secret Compose and application settings. |
| `secrets/*.txt` | Password values made available to containers as Docker secrets. |
| `srcs/docker-compose.yml` | Service, network, volume, and secret definitions. |
| `srcs/requirements/mariadb/` | MariaDB image and first-run database initialization. |
| `srcs/requirements/wordpress/` | PHP-FPM image and WordPress setup. |
| `srcs/requirements/nginx/` | NGINX image, TLS certificate generation, and virtual host. |

Use `.env.example` as the starting point for `srcs/.env`. Never commit
`srcs/.env` or password files.
