# docker-vsftpd

[![license](https://badgen.net/static/license/MIT/blue?icon=spdx&cache=3600)](https://spdx.org/licenses/MIT.html)
[![docker pulls](https://badgen.net/docker/pulls/kamaranl/vsftpd?icon=docker&label=pulls&cache=3600)](https://hub.docker.com/r/kamaranl/vsftpd)

## Overview

Lightweight Docker image for running `vsftpd` on Alpine Linux.

**License**: [MIT](LICENSE)

## Features

* Small Alpine-based image
* Simple user provisioning via a flat file
* Automatic FTP user creation on container startup
* Persistent FTP storage using Docker volumes
* Passive mode support
* Configurable via mounted config/users files
* Healthcheck included
* Uses `tini` as PID 1

## Getting Started

### Quick Start

```bash
docker run -d \
  --name vsftpd \
  -p 21:21 \
  -p 30000-30010:30000-30010 \
  -v vsftpd-data:/var/ftp \
  kamaranl/vsftpd
```

### From Source

#### Build the Image

```bash
docker build -t docker-vsftpd .
```

#### Run the Container

```bash
docker run -d \
  --name vsftpd \
  -p 21:21 \
  -p 30000-30010:30000-30010 \
  -v vsftpd-data:/var/ftp \
  docker-vsftpd
```

### Docker Compose

```yaml
services:
  vsftpd:
    image: docker-vsftpd
    container_name: vsftpd
    restart: unless-stopped
    ports:
      - "21:21"
      - "30000-30010:30000-30010"
    environment:
      TZ: America/New_York
    volumes:
      - ./users.list:/etc/vsftpd/users.list:ro
      - vsftpd-data:/var/ftp
    configs:
      - source: users_list
        target: /etc/vsftpd/users.list

volumes:
  vsftpd-data:

configs:
  users_list:
    file: ./users.list
```

## User Management

Users are managed through a flat file.

Default location inside the container:

```text
/etc/vsftpd/users.list
```

Format:

```text
username:password
```

Example:

```text
alice:supersecret
bob:hunter2
```

The container will automatically create a default user if no users are defined:

```text
ftpadmin:ftpadmin
```

### Password Behavior

If a username and password are found to be identical, the password will automatically be changed to:

```text
changemenow
```

Example:

```text
alice:alice
```

Becomes:

```text
alice:changemenow
```

The `ftpadmin` user is excluded from this behavior.

### Mounting a Custom Users File

Create a local file:

```text
users.list
```

Contents:

```text
alice:password123
bob:password456
```

Run the container:

```bash
docker run -d \
  --name vsftpd \
  -p 21:21 \
  -p 30000-30010:30000-30010 \
  -v $(pwd)/users.list:/etc/vsftpd/users.list:ro \
  -v vsftpd-data:/var/ftp \
  docker-vsftpd
```

## FTP Directory Structure

Each user receives their own home directory automatically:

```text
/var/ftp/<username>
```

Example:

```text
/var/ftp/alice
/var/ftp/bob
```

Permissions are automatically corrected during container startup.

## Configuration

The default configuration is copied to:

```text
/etc/vsftpd/vsftpd.conf
```

You can mount your own configuration file:

```bash
docker run -d \
  --name vsftpd \
  -p 21:21 \
  -p 30000-30010:30000-30010 \
  -v $(pwd)/vsftpd.conf:/etc/vsftpd/vsftpd.conf:ro \
  -v vsftpd-data:/var/ftp \
  docker-vsftpd
```

---

### Default vsftpd Settings

```ini
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
pasv_min_port=30000
pasv_max_port=30010
xferlog_enable=YES
log_ftp_protocol=NO
seccomp_sandbox=NO
local_root=/var/ftp/
```

## Image Information

| Component    | Version    |
| ------------ | ---------- |
| Alpine Linux | `3.23`     |
| vsftpd       | `3.0.5-r3` |

### Environment Variables

| Variable     | Default                  | Description        |
| ------------ | ------------------------ | ------------------ |
| `TZ`         | `UTC`                    | Container timezone |
| `USERS_FILE` | `/etc/vsftpd/users.list` | Path to users file |

### Ports

| Port          | Description            |
| ------------- | ---------------------- |
| `21`          | FTP control connection |
| `30000-30010` | Passive FTP ports      |

### Volumes

| Path       | Description                           |
| ---------- | ------------------------------------- |
| `/var/ftp` | FTP user home directories and storage |

### Healthcheck

The image includes a built-in Docker healthcheck that validates the FTP service is responding on port `21`.

## Security Notes

* Anonymous FTP access is disabled by default
* Users are chrooted into their home directories
* Consider using strong passwords
* FTP is not encrypted by default; consider enabling TLS if exposing publicly

## License

MIT &copy; 2026 Kamaran Layne
