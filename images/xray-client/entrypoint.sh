#!/bin/sh
set -eu

CONFIG_PATH="/etc/xray/config.json"

PROXY_TYPE="${PROXY_TYPE:-vless-reality}"
PROXY_ADDRESS="${PROXY_ADDRESS:-}"
PROXY_PORT="${PROXY_PORT:-}"
PROXY_PASSWORD="${PROXY_PASSWORD:-}"
PROXY_ENCRYPTION="${PROXY_ENCRYPTION:-}"
PROXY_UUID="${PROXY_UUID:-}"
PROXY_SNI="${PROXY_SNI:-}"
PROXY_PUBLIC_KEY="${PROXY_PUBLIC_KEY:-}"
PROXY_SHORT_ID="${PROXY_SHORT_ID:-}"
PROXY_FINGERPRINT="${PROXY_FINGERPRINT:-chrome}"
PROXY_SPIDER_X="${PROXY_SPIDER_X:-}"
PROXY_XHTTP_PATH="${PROXY_XHTTP_PATH:-/}"
PROXY_XHTTP_HOST="${PROXY_XHTTP_HOST:-}"
PROXY_XHTTP_MODE="${PROXY_XHTTP_MODE:-auto}"

require_var() {
  var_name="$1"
  var_value="$2"
  if [ -z "$var_value" ]; then
    echo "Error: $var_name is required" >&2
    exit 1
  fi
}

require_var "PROXY_ADDRESS" "$PROXY_ADDRESS"
require_var "PROXY_PORT" "$PROXY_PORT"

case "$PROXY_PORT" in
  ''|0*|*[!0-9]*)
    echo "Error: PROXY_PORT must be a valid port number (1-65535)" >&2
    exit 1
    ;;
esac

if [ "$PROXY_PORT" -gt 65535 ]; then
  echo "Error: PROXY_PORT must be a valid port number (1-65535)" >&2
  exit 1
fi

case "$PROXY_TYPE" in
  vless-reality)
    require_var "PROXY_UUID" "$PROXY_UUID"
    require_var "PROXY_SNI" "$PROXY_SNI"
    require_var "PROXY_PUBLIC_KEY" "$PROXY_PUBLIC_KEY"
    flow="${PROXY_FLOW-xtls-rprx-vision}"
    encryption="${PROXY_ENCRYPTION:-none}"
    outbound=$(jq -n \
      --arg address "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg uuid "$PROXY_UUID" \
      --arg encryption "$encryption" \
      --arg flow "$flow" \
      --arg sni "$PROXY_SNI" \
      --arg fingerprint "$PROXY_FINGERPRINT" \
      --arg public_key "$PROXY_PUBLIC_KEY" \
      --arg short_id "$PROXY_SHORT_ID" \
      --arg spider_x "$PROXY_SPIDER_X" \
      '{
        tag: "proxy",
        protocol: "vless",
        settings: {
          vnext: [
            {
              address: $address,
              port: $port,
              users: [
                (
                  {
                    id: $uuid,
                    encryption: $encryption
                  } + (if $flow != "" then { flow: $flow } else {} end)
                )
              ]
            }
          ]
        },
        streamSettings: {
          network: "raw",
          security: "reality",
          realitySettings: {
            fingerprint: $fingerprint,
            serverName: $sni,
            password: $public_key,
            shortId: $short_id,
            spiderX: $spider_x
          }
        }
      }')
    ;;
  vless-xhttp-reality)
    require_var "PROXY_UUID" "$PROXY_UUID"
    require_var "PROXY_SNI" "$PROXY_SNI"
    require_var "PROXY_PUBLIC_KEY" "$PROXY_PUBLIC_KEY"
    encryption="${PROXY_ENCRYPTION:-none}"
    outbound=$(jq -n \
      --arg address "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg uuid "$PROXY_UUID" \
      --arg encryption "$encryption" \
      --arg sni "$PROXY_SNI" \
      --arg fingerprint "$PROXY_FINGERPRINT" \
      --arg public_key "$PROXY_PUBLIC_KEY" \
      --arg short_id "$PROXY_SHORT_ID" \
      --arg spider_x "$PROXY_SPIDER_X" \
      --arg path "$PROXY_XHTTP_PATH" \
      --arg host "$PROXY_XHTTP_HOST" \
      --arg mode "$PROXY_XHTTP_MODE" \
      '{
        tag: "proxy",
        protocol: "vless",
        settings: {
          vnext: [
            {
              address: $address,
              port: $port,
              users: [
                {
                  id: $uuid,
                  encryption: $encryption
                }
              ]
            }
          ]
        },
        streamSettings: {
          network: "xhttp",
          xhttpSettings: (
            {
              path: $path,
              mode: $mode
            } + (if $host != "" then { host: $host } else {} end)
          ),
          security: "reality",
          realitySettings: {
            fingerprint: $fingerprint,
            serverName: $sni,
            password: $public_key,
            shortId: $short_id,
            spiderX: $spider_x
          }
        }
      }')
    ;;
  shadowsocks)
    require_var "PROXY_PASSWORD" "$PROXY_PASSWORD"
    require_var "PROXY_ENCRYPTION" "$PROXY_ENCRYPTION"
    outbound=$(jq -n \
      --arg address "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg method "$PROXY_ENCRYPTION" \
      --arg password "$PROXY_PASSWORD" \
      '{
        tag: "proxy",
        protocol: "shadowsocks",
        settings: {
          servers: [
            {
              address: $address,
              port: $port,
              method: $method,
              password: $password
            }
          ]
        }
      }')
    ;;
  *)
    echo "Error: Unsupported PROXY_TYPE '$PROXY_TYPE' (expected: vless-reality, vless-xhttp-reality, or shadowsocks)" >&2
    exit 1
    ;;
esac

mkdir -p "$(dirname "$CONFIG_PATH")"

jq -n \
  --argjson outbound "$outbound" \
  '{
    log: {
      loglevel: "info"
    },
    inbounds: [
      {
        tag: "socks-in",
        port: 1080,
        listen: "0.0.0.0",
        protocol: "socks",
        sniffing: {
          enabled: true,
          destOverride: [
            "http",
            "tls",
            "quic"
          ]
        },
        settings: {
          auth: "noauth",
          udp: true
        }
      }
    ],
    outbounds: [
      $outbound
    ]
  }' > "$CONFIG_PATH"

if [ "$#" -eq 0 ]; then
  set -- xray run -c "$CONFIG_PATH"
fi

exec "$@"
