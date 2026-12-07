#!/bin/sh
set -eu

case "${SUPERO_NGINX_TLS:-off}" in
    off) : > /tmp/supero-listeners.conf ;;
    on) cat > /tmp/supero-listeners.conf <<'TLS'
listen 443 ssl;
ssl_certificate /run/supero-tls/fullchain.pem;
ssl_certificate_key /run/supero-tls/privkey.pem;
TLS
        ;;
    *) echo "Nginx startup refused: invalid TLS mode" >&2; exit 1 ;;
esac
# The image ships stdout/stderr links. Logstash tails regular volume files.
for name in access error access-u8; do
    file="/var/log/nginx/$name.log"
    if [ -L "$file" ]; then
        case "$name:$(readlink "$file")" in
            access:/dev/stdout|error:/dev/stderr) unlink "$file" ;;
            *) echo "Nginx startup refused: unexpected log target" >&2; exit 1 ;;
        esac
    fi
    [ ! -e "$file" ] || [ -f "$file" ] || exit 1
    touch "$file"
done
nginx -t
exec nginx -g 'daemon off;'
