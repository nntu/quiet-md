#!/bin/sh
set -eu

if [ "${#QUIET_KEY}" -lt 16 ]; then
	echo "QUIET_KEY must contain at least 16 characters" >&2
	exit 1
fi
case "$QUIET_KEY" in
	*[!A-Za-z0-9._~-]*) echo "QUIET_KEY may contain only ASCII letters, digits, and -_.~" >&2; exit 1 ;;
esac

printf 'window.QUIET_SELFHOST_LINK = location.origin + "/pair#%s";\n' "$QUIET_KEY" > /srv/selfhost-config.js
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
