#!/usr/bin/env bash

export HOME="${HOME:-/var/www/owncloud}"
export LANG="${LANG:-C}"

export APACHE_ERROR_LOG="${OWNCLOUD_ERRORLOG_LOCATION:-/dev/stderr}"
export APACHE_ACCESS_LOG="${OWNCLOUD_ACCESSLOG_LOCATION:-/dev/stdout}"
export APACHE_DOCUMENT_ROOT="${APACHE_DOCUMENT_ROOT:-/var/www/owncloud}"
export APACHE_LISTEN="${APACHE_LISTEN:-8080}"
export APACHE_SERVER_ADMIN="${APACHE_SERVER_ADMIN:-webmaster@localhost}"
export APACHE_LOG_FORMAT="${APACHE_LOG_FORMAT:-combined}"

if [[ "$(id -g)" == "0" ]]; then
  env >|/etc/environment
fi

true
