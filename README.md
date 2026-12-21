<div align="center">

# Inception

### A containerized WordPress infrastructure built from custom Docker images

**NGINX · WordPress · PHP-FPM · MariaDB · Docker Compose**

[Architecture](#architecture) · [Services](#services) · [Getting started](#getting-started) · [Documentation](#documentation)

</div>

---

## Overview

Inception is a system-administration project that deploys a small, persistent WordPress infrastructure using Docker Compose. Each core service runs in its own container, with custom images built from Debian Bookworm rather than relying on pre-built application images.

The architecture separates the public HTTPS entry point from the application and database layers. The services communicate over a private Docker bridge network, while named volumes backed by host directories preserve the website and database data across container recreation.

## Architecture

```mermaid
flowchart TB
    Client["Browser / HTTPS client"]
    subgraph Docker["Docker Compose · inception network"]
        NGINX["NGINX\nTLS termination · reverse proxy"]
        WP["WordPress\nPHP-FPM · WP-CLI"]
        DB[("MariaDB")]
        NGINX -->|"FastCGI · :9000"| WP
        WP -->|"SQL · service DNS"| DB
    end
    Client -->|"HTTPS · host port 443"| NGINX
    DB --- DBV[("db_data volume")]
    WP --- WPV[("wp_data volume")]
```

Only NGINX publishes a port on the host. WordPress/PHP-FPM and MariaDB remain reachable through the internal Docker network.

## Services

| Service | Responsibility | Exposure |
| --- | --- | --- |
| **NGINX** | HTTPS entry point, TLS configuration and reverse proxy to PHP-FPM | Host port **443** |
| **WordPress / PHP-FPM** | Serves the WordPress application and handles PHP requests | Internal port **9000** |
| **MariaDB** | Stores WordPress application data | Internal port **3306** |

### Infrastructure features

- **Custom images:** each service has its own Dockerfile, based on Debian Bookworm.
- **Private networking:** services communicate over the dedicated `inception` bridge network using Compose service names.
- **TLS:** NGINX serves HTTPS with a locally generated, self-signed certificate and TLS 1.2/1.3.
- **Persistent storage:** MariaDB and WordPress use named volumes backed by host directories under `/home/aurrakot/data/`.
- **Secrets:** database and WordPress passwords are supplied through local files mounted as Docker secrets, not embedded in the committed environment template.
- **Initialization:** MariaDB initializes its database and user on first setup; WordPress is downloaded and configured through WP-CLI when its persistent files are not already installed.
- **Lifecycle management:** a Makefile wraps configuration checks and common Docker Compose operations.

## Technology stack

| Area | Technologies |
| --- | --- |
| Containers and orchestration | Docker, Docker Compose |
| Operating system | Debian Bookworm |
| Web server / reverse proxy | NGINX |
| Application | WordPress, PHP 8.2, PHP-FPM, WP-CLI |
| Database | MariaDB |
| Transport security | HTTPS, OpenSSL, TLS 1.2 / 1.3 |
| Automation | GNU Make, shell scripts |

## Getting started

### Prerequisites

- A Linux virtual machine
- Docker Engine and the Docker Compose plugin
- GNU Make
- Permission to create and write to `/home/aurrakot/data/`

### 1. Configure the environment

Copy the example file to the location used by Compose:

```sh
cp .env.example srcs/.env
```

Review `srcs/.env` and set `UID` to the numeric user ID that owns the project data directories. Keep the configured domain consistent with the local DNS/hosts entry.

### 2. Create local secrets

Create the four password files expected by the Compose configuration:

```sh
mkdir -p secrets
chmod 700 secrets
umask 077
openssl rand -base64 32 > secrets/db_password.txt
openssl rand -base64 32 > secrets/db_root_password.txt
openssl rand -base64 32 > secrets/wp_admin_password.txt
openssl rand -base64 32 > secrets/wp_user_password.txt
```

Do not commit these files or place their contents in `.env`.

### 3. Configure the domain

Map the configured domain to the virtual machine's IP address on the machine used to access the website. With the example configuration:

```text
<VM_IP> aurrakot.42.fr
```

### 4. Build and start

From the repository root, on the Linux VM:

```sh
make
```

The Makefile checks the required environment and secret files, creates the host data directories, then builds and starts the services in the background.

Open:

- Website: [https://aurrakot.42.fr](https://aurrakot.42.fr)
- WordPress administration: [https://aurrakot.42.fr/wp-admin/](https://aurrakot.42.fr/wp-admin/)

The certificate is self-signed, so the browser will display a certificate warning. This is expected for the local development setup.

## Useful commands

| Command | Description |
| --- | --- |
| `make` / `make up` | Build and start the stack |
| `make ps` | Show service status |
| `make logs` | Follow service logs |
| `make stop` | Stop running containers |
| `make start` | Start stopped containers |
| `make down` | Remove containers and network, preserving data |
| `make clean` | Remove containers, network and project images |
| `make fclean` | Also remove volumes and project data |
| `make re` | Clean everything, then rebuild |

> **Warning:** `make fclean` and `make re` delete the persistent database and WordPress data under `/home/aurrakot/data/`. Back up anything important before running them.

## Repository layout

```text
.
├── .env.example
├── Makefile
├── README.md
├── DEV_DOC.md
├── USER_DOC.md
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/
        │   └── tools/
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/
        │   └── tools/
        └── wordpress/
            ├── Dockerfile
            ├── conf/
            └── tools/
```

## What this project demonstrates

- Designing a multi-container application architecture.
- Building service-specific Docker images.
- Configuring internal service networking and controlled port exposure.
- Managing persistent application and database storage.
- Handling credentials with Docker secrets and local configuration.
- Automating service setup and lifecycle tasks with shell scripts and Make.

## Scope and implementation notes

This repository contains the infrastructure configuration and service setup scripts. It is not a custom WordPress application: WordPress is installed and configured inside the application container using WP-CLI.

The TLS certificate is self-signed and intended for this project environment; it is not a production certificate authority setup. The local secret files must be created by the operator and are intentionally excluded from version control.

The documentation describes the repository configuration. A fresh deployment, security review and runtime validation should be performed in the target Linux VM before treating the stack as production-ready.

## Documentation

- [User guide](USER_DOC.md) — accessing the site, accounts, service health and persistent data.
- [Developer guide](DEV_DOC.md) — prerequisites, initial setup, secrets, volumes and container management.

## References

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [Docker Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [WordPress documentation](https://wordpress.org/documentation/)
- [WP-CLI handbook](https://make.wordpress.org/cli/handbook/)

---

<div align="center">
  <sub>42 school project · System administration · Docker infrastructure</sub>
</div>
