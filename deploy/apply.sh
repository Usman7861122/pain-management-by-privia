#!/bin/bash
# Runs on the server as root. Backs up, installs, tests, reloads. Rolls back if the test fails.
set -u
D=$(dirname "$0"); TS=$(date +%Y%m%d%H%M%S); B=/etc/nginx/backup-$TS
mkdir -p "$B"
cp -a /etc/nginx/sites-available/painmanagespecialists "$B/site"
cp -a /etc/nginx/snippets/pms-sec.conf "$B/pms-sec.conf"
cp -a /etc/nginx/snippets/pms-redirects.conf "$B/pms-redirects.conf" 2>/dev/null
install -m 644 "$D/site.conf" /etc/nginx/sites-available/painmanagespecialists
install -m 644 "$D/pms-sec.conf" /etc/nginx/snippets/pms-sec.conf
install -m 644 "$D/redirects.inc" /etc/nginx/snippets/pms-redirects.conf
if nginx -t; then
  systemctl reload nginx && echo "RELOADED. Backup in $B"
else
  echo "TEST FAILED - rolling back"
  cp -a "$B/site" /etc/nginx/sites-available/painmanagespecialists
  cp -a "$B/pms-sec.conf" /etc/nginx/snippets/pms-sec.conf
  [ -f "$B/pms-redirects.conf" ] && cp -a "$B/pms-redirects.conf" /etc/nginx/snippets/pms-redirects.conf || rm -f /etc/nginx/snippets/pms-redirects.conf
  nginx -t && systemctl reload nginx; exit 1
fi
