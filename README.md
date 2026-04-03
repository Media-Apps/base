# ownCloud: Base

[![Build Status](https://drone.owncloud.com/api/badges/owncloud-docker/base/status.svg)](https://drone.owncloud.com/owncloud-docker/base)
[![Docker Hub](https://img.shields.io/docker/v/owncloud/base?logo=docker&label=dockerhub&sort=semver&logoColor=white)](https://hub.docker.com/r/owncloud/base)
[![GitHub contributors](https://img.shields.io/github/contributors/owncloud-docker/base)](https://github.com/owncloud-docker/base/graphs/contributors)
[![Source: GitHub](https://img.shields.io/badge/source-github-blue.svg?logo=github&logoColor=white)](https://github.com/owncloud-docker/base)
[![License: MIT](https://img.shields.io/github/license/owncloud-docker/base)](https://github.com/owncloud-docker/base/blob/master/LICENSE)

ownCloud Docker base image.

## Purpose and scope

This repository builds the ownCloud base image and contains the DHI migration path for `v24.04`.

- For `v24.04`, the runtime path is based on a custom PHP image: `owncloud/php:8.3-dhi`
- The custom PHP image is built from `php-dhi.Dockerfile`
- This repository is responsible for base-image runtime prerequisites and startup compatibility

## Quick start (new team members)

### Prerequisites

- Docker with BuildKit enabled
- Access to `dhi.io` images
- Local checkout of this repository

### Build in the required order

```bash
# 1) Build custom DHI PHP image
docker build -t owncloud/php:8.3-dhi -f php-dhi.Dockerfile .

# 2) Build ownCloud base image (v24.04)
docker build -t owncloud/base:24.04 -f v24.04/Dockerfile.multiarch v24.04
```

### Smoke checks

- `docker build` succeeds for both images
- `docker build` succeeds for target version (`v24.04` or `vdebian13`)
- `wait-for-it` exists on `PATH` (for example `/usr/bin/wait-for-it`)
- startup scripts can find required binaries (`gomplate`, `apachectl`, `cron`)

## Team contract (must hold true)

### Runtime and extension model

- `v24.04` remains the original Ubuntu-based DHI migration path
- `vdebian13` uses `FROM owncloud/php:debian13` and contains Debian 13 runtime adaptations
- Runtime assumptions must remain valid:
  - startup wait helper (`wait-for-it`)
  - service tooling (`apache2`, `cron`, `gomplate`)
  - expected user/layout behavior (`www-data`, writable runtime paths)

### Build and verification order

1. Build custom PHP image
2. Build base image
3. Build server image (in `owncloud-docker/server`)
4. Validate with runtime logs and HTTP checks

## Why DHI PHP differs from distro PHP

The DHI path uses a vendor-provided PHP runtime under `/opt/php-8.3` (from `dhi.io/php:*`), not Debian's package-managed runtime under `/usr`.

- **System PHP (Debian packages):** `apt install php8.3-*` installs binaries, modules, and config for the distro tree (`/usr`, `/etc/php`, `/usr/lib/php`)
- **DHI PHP runtime:** ownCloud in this path uses the PHP toolchain and extension layout under `/opt/php-8.3`
- **Consequence:** distro modules from `php8.3-*` are not a drop-in way to extend `/opt/php-8.3`; extensions must be built/enabled for the same PHP tree used at runtime

In short: the runtime should behave as one consistent PHP environment (`/opt/php-8.3`) with matching modules.

## Resolved issues and current watch list

### Resolved

- Missing DB drivers in DHI runtime (`could not find driver`) fixed by compiling/enabling `mysqli` and `pdo_mysql` in `php-dhi.Dockerfile`
- Redis-compatible cache service for Debian path can use `dhi.io/valkey:8@sha256:b82e8e3b9d78b851f9006ba3e7faf1fb4d48db10dda9b5009f01a2551f4aee64`
- `wait-for-it` startup dependency fixed by shipping it in the base layer for DB readiness waits

### Current watch list

- Runtime parity checks on every base refresh (verify required binaries/services still exist)
- Version alignment between ownCloud server tarball and selected PHP major/minor
- Full stack validation after image build (startup behavior, DB connection, HTTP health)

## Compatibility and tags

- [`20.04`](https://github.com/owncloud-docker/base/blob/master/v20.04/Dockerfile.multiarch) available as `owncloud/base:20.04`, `owncloud/base:latest`
- [`22.04`](https://github.com/owncloud-docker/base/blob/master/v22.04/Dockerfile.multiarch) available as `owncloud/base:22.04`
- `v24.04` in this repository is the DHI migration path described above
- `vdebian13` is the Debian 13 variant aligned with the `php` Debian path

## Quick reference

- **Where to file issues:**\
  [owncloud-docker/base](https://github.com/owncloud-docker/base/issues)
- **Supported architectures:**\
  `amd64`, `arm64v8`
- **Inherited environments:**\
  [owncloud/ubuntu](https://github.com/owncloud-docker/ubuntu#environment-variables),
  [owncloud/php](https://github.com/owncloud-docker/php#environment-variables)

## Default volumes

- `/mnt/data`

## Exposed ports

- 8080

## Environment variables

> **INFO:** The following list contains only a small subset of commonly used environment variables to get started. A complete list of all available environment variables can be found [here](https://github.com/owncloud-docker/base/blob/master/ENVIRONMENT.md#environment-variables).

- `OWNCLOUD_DOMAIN=localhost` \
  Base domain used in `OWNCLOUD_OVERWRITE_CLI_URL` by default.
- `OWNCLOUD_TRUSTED_DOMAINS=${OWNCLOUD_DOMAIN}` \
  List of trusted domains to prevent host header poisoning (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#define-list-of-trusted-domains-that-users-can-log-into)).
- `OWNCLOUD_DB_TYPE=sqlite` \
  Identify the database used with this installation (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#identify-the-database-used-with-this-installation)).
- `OWNCLOUD_DB_NAME=owncloud` \
  Define the ownCloud database name (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#define-the-owncloud-database-name)).
- `OWNCLOUD_DB_USERNAME=` \
  Define the ownCloud database user (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#define-the-owncloud-database-user)).
- `OWNCLOUD_DB_PASSWORD=` \
  Define the password for the database user (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#define-the-password-for-the-database-user)).
- `OWNCLOUD_DB_HOST=` \
  Define the database server host name (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/configuration/server/config_sample_php_parameters.html#define-the-database-server-host-name)).
- `OWNCLOUD_ADMIN_USERNAME=admin` \
  ownCloud admin username.
- `OWNCLOUD_ADMIN_PASSWORD=admin` \
  ownCloud admin password.
- `OWNCLOUD_LICENSE_KEY=` \
  ownCloud Enterprise License Key (see [documentation](https://doc.owncloud.com/server/latest/admin_manual/enterprise/installation/install.html#license-keys)).

## License

This project is licensed under the MIT License - see the [LICENSE](https://github.com/owncloud-docker/base/blob/master/LICENSE) file for details.

## Copyright

```Text
Copyright (c) 2022 ownCloud GmbH
```
