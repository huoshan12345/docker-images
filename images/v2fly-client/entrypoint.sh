#!/bin/sh
set -e

echo "更新配置文件..."

src="/etc/v2fly/config.json"
tmp=$(mktemp)

jq \
  --arg address "$PROXY_ADDRESS" \
  --arg encryption "$PROXY_ENCRYPTION" \
  --arg password "$PROXY_PASSWORD" \
  --arg port "$PROXY_PORT" \
  '
  .outbounds[0].settings.servers[0].address = $address |
  .outbounds[0].settings.servers[0].method = $encryption |
  .outbounds[0].settings.servers[0].password = $password |
  .outbounds[0].settings.servers[0].port = ($port | tonumber)
  ' "$src" > "$tmp" && mv "$tmp" "$src"

echo "启动主进程..."

exec /usr/bin/v2ray run -c /etc/v2fly/config.json
