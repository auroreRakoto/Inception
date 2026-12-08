*This project has been created as part of the 42 curriculum by aurrakot.*

# Inception

## Description

Inception is a system administration project that builds a small WordPress
infrastructure with Docker Compose. Its purpose is to run each application
component in its own container, connect them over a private Docker network,
and keep the database and website files persistent across container restarts.

The mandatory stack consists of:

- **NGINX**: the only public entry point; serves HTTPS on port 443 using a
  self-signed certificate and TLS 1.2/1.3.
- **WordPress and PHP-FPM**: downloads and installs WordPress on first startup,
  configures the site, and creates an administrator and a second author account.
- **MariaDB**: initializes the WordPress database and database user.

The images are built from project Dockerfiles based on Debian Bookworm; no
pre-built application images are used. The services communicate on the
`inception` Docker network. Docker named volumes `db_data` and `wp_data` keep
the MariaDB data and WordPress files under `/home/aurrakot/data/` on the host.
The Compose file backs these volumes with the corresponding host directories.

Project sources are organized as follows:

| Path | Purpose |
| --- | --- |
| `Makefile` | Checks local configuration and manages the Compose stack. |
| `srcs/docker-compose.yml` | Declares services, network, secrets, and persistent volumes. |
| `srcs/requirements/mariadb/` | MariaDB image, configuration, and initialization script. |
| `srcs/requirements/wordpress/` | WordPress/PHP-FPM image, pool configuration, and setup script. |
| `srcs/requirements/nginx/` | NGINX image, HTTPS site template, and certificate setup. |
| `.env.example` | Non-secret environment configuration template. |
| `secrets/` | Local-only password files consumed as Docker secrets; not committed. |

## Design choices

### Virtual machines and Docker

A virtual machine runs a complete guest operating system with its own kernel,
whereas a Docker container isolates a process while sharing the host kernel.
Containers are generally lighter and quicker to start; this project is still
run inside a virtual machine as required by the subject.

### Secrets and environment variables

Environment variables configure non-sensitive values such as the domain,
database name, and WordPress usernames. Passwords are stored in local files
under `secrets/` and mounted into the relevant containers as Docker secrets,
rather than being written into Dockerfiles or the committed environment
template.

### Docker network and host networking

The `inception` bridge network gives the three services private service-name
DNS (for example, WordPress connects to `mariadb`). Only NGINX publishes a host
port. Host networking would remove this isolation and is not used.

### Docker volumes and bind mounts

Docker volumes provide persistent storage independently of container
lifecycles. This project declares `db_data` and `wp_data` as named volumes and
configures their host data directories under `/home/aurrakot/data/`. The
Compose local-volume driver uses those directories as the backing storage.
This keeps the data in the required host location while retaining named volume
resources in Docker.

## Instructions

Run the project on a Linux virtual machine with Docker Engine, the Docker
Compose plugin, and GNU Make installed. Configure the local domain to point to
the VM's IP address by adding the following to the machine used to access the
site (replace `<VM_IP>` with the VM's address):

```text
<VM_IP> aurrakot.42.fr
```

From the repository root, prepare the environment and local secrets as
described in [DEV_DOC.md](DEV_DOC.md). Then start the stack:

```sh
make
```

The site is available at `https://aurrakot.42.fr`; because the certificate is
self-signed, the browser will display a certificate warning. The WordPress
administration page is at `https://aurrakot.42.fr/wp-admin/`.

Useful Make targets:

```sh
make ps       # Show service status
make logs     # Follow service logs
make stop     # Stop running containers
make start    # Start stopped containers
make down     # Stop and remove containers and network
make clean    # Remove containers, network, and project images
make fclean   # Also remove volumes and all project data
```

`make fclean` and `make re` erase persistent website and database data. Read
the [developer guide](DEV_DOC.md#data-and-persistence) before using them.

## Resources

- [Inception documentation](https://profile-v3.intra.42.fr/users/vilibert)
- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [Docker Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [WordPress documentation](https://wordpress.org/documentation/)
- [WP-CLI documentation](https://make.wordpress.org/cli/handbook/)
- [PHP-FPM documentation](https://www.php.net/manual/en/install.fpm.php)

AI assistance was used to interpret the assignment's documentation
requirements and draft this README, the user guide, and the developer guide.
The project configuration and scripts remain the source of truth for the
implemented behavior and should be reviewed and tested by the project author.

## Documentation

- [User guide](USER_DOC.md)
- [Developer guide](DEV_DOC.md)
