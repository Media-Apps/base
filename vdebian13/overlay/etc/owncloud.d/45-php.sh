#!/usr/bin/env bash

echo "Writing objectstore config..."
gomplate \
  -f /etc/templates/objectstore.php.tmpl \
  -o "${OWNCLOUD_VOLUME_CONFIG}/objectstore.config.php"

echo "Writing php config..."
gomplate \
  -f /etc/templates/owncloud.ini.tmpl \
  -o /opt/php-7.4/etc/php/conf.d/90-owncloud.ini
gomplate \
  -f /etc/templates/owncloud-apache.ini.tmpl \
  -o /opt/php-7.4/etc/php/conf.d/91-owncloud-web.ini

true
