#!/bin/sh
set -eu

CONFIG_PATH="/etc/sing-box/config.json"

PROXY_TYPE="${PROXY_TYPE:-shadowsocks}"
PROXY_ADDRESS="${PROXY_ADDRESS:-}"
PROXY_PORT="${PROXY_PORT:-}"
PROXY_PASSWORD="${PROXY_PASSWORD:-}"
PROXY_ENCRYPTION="${PROXY_ENCRYPTION:-}"
PROXY_SNI="${PROXY_SNI:-}"
PROXY_INSECURE="${PROXY_INSECURE:-false}"
PROXY_UUID="${PROXY_UUID:-}"
PROXY_PUBLIC_KEY="${PROXY_PUBLIC_KEY:-}"
PROXY_SHORT_ID="${PROXY_SHORT_ID:-}"
PROXY_FINGERPRINT="${PROXY_FINGERPRINT:-chrome}"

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
  shadowsocks)
    require_var "PROXY_PASSWORD" "$PROXY_PASSWORD"
    require_var "PROXY_ENCRYPTION" "$PROXY_ENCRYPTION"
    outbound=$(jq -n \
      --arg server "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg method "$PROXY_ENCRYPTION" \
      --arg password "$PROXY_PASSWORD" \
      '{
        type: "shadowsocks",
        tag: "proxy",
        server: $server,
        server_port: $port,
        method: $method,
        password: $password
      }')
    ;;
  anytls)
    require_var "PROXY_PASSWORD" "$PROXY_PASSWORD"
    sni="${PROXY_SNI:-$PROXY_ADDRESS}"
    case "$PROXY_INSECURE" in
      true|false) ;;
      *)
        echo "Error: PROXY_INSECURE must be true or false" >&2
        exit 1
        ;;
    esac
    outbound=$(jq -n \
      --arg server "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg password "$PROXY_PASSWORD" \
      --arg sni "$sni" \
      --argjson insecure "$PROXY_INSECURE" \
      '{
        type: "anytls",
        tag: "proxy",
        server: $server,
        server_port: $port,
        password: $password,
        tls: {
          enabled: true,
          server_name: $sni,
          insecure: $insecure
        }
      }')
    ;;
  vless-reality)
    require_var "PROXY_UUID" "$PROXY_UUID"
    require_var "PROXY_SNI" "$PROXY_SNI"
    require_var "PROXY_PUBLIC_KEY" "$PROXY_PUBLIC_KEY"
    flow="${PROXY_FLOW-xtls-rprx-vision}"
    outbound=$(jq -n \
      --arg server "$PROXY_ADDRESS" \
      --argjson port "$PROXY_PORT" \
      --arg uuid "$PROXY_UUID" \
      --arg flow "$flow" \
      --arg sni "$PROXY_SNI" \
      --arg fingerprint "$PROXY_FINGERPRINT" \
      --arg public_key "$PROXY_PUBLIC_KEY" \
      --arg short_id "$PROXY_SHORT_ID" \
      '{
        type: "vless",
        tag: "proxy",
        server: $server,
        server_port: $port,
        uuid: $uuid,
        tls: {
          enabled: true,
          server_name: $sni,
          utls: {
            enabled: true,
            fingerprint: $fingerprint
          },
          reality: {
            enabled: true,
            public_key: $public_key,
            short_id: $short_id
          }
        }
      } + (if $flow != "" then { flow: $flow } else {} end)')
    ;;
  *)
    echo "Error: Unsupported PROXY_TYPE '$PROXY_TYPE' (expected: shadowsocks, anytls, or vless-reality)" >&2
    exit 1
    ;;
esac

mkdir -p "$(dirname "$CONFIG_PATH")"

jq -n \
  --argjson outbound "$outbound" \
  '{
    log: {
      level: "info"
    },
    inbounds: [
      {
        type: "socks",
        tag: "socks-in",
        listen: "0.0.0.0",
        listen_port: 1080
      }
    ],
    outbounds: [
      $outbound
    ],
    route: {
      final: "proxy"
    }
  }' > "$CONFIG_PATH"

if [ "$#" -eq 0 ]; then
  set -- sing-box run -c "$CONFIG_PATH"
fi

exec "$@"
