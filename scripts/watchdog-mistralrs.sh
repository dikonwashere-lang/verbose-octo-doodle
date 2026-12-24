#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p logs
MODEL_LOG="$PWD/logs/model-kinetic.log"
PROXY_LOG="$PWD/logs/auth-proxy.log"
TUNNEL_LOG="$PWD/logs/tunnel-kinetic.log"
model_pid=""
proxy_pid=""
tunnel_pid=""
LAST_URL=""

stop_children() {
  [ -z "$model_pid" ] || kill "$model_pid" 2>/dev/null || true
  [ -z "$proxy_pid" ] || kill "$proxy_pid" 2>/dev/null || true
  [ -z "$tunnel_pid" ] || kill "$tunnel_pid" 2>/dev/null || true
  wait 2>/dev/null || true
}
trap stop_children EXIT INT TERM

start_model() {
  echo "Starting Kinetic Qwen3.5-4B model..."
  bash scripts/start-mistralrs.sh >>"$MODEL_LOG" 2>&1 &
  model_pid=$!
}
start_proxy() {
  echo "Starting authenticated API proxy..."
  python3 scripts/auth-proxy.py >>"$PROXY_LOG" 2>&1 &
  proxy_pid=$!
}
start_tunnel() {
  echo "Starting Cloudflare Quick Tunnel..."
  cloudflared tunnel --no-autoupdate --url "http://127.0.0.1:${PORT:-8080}" >"$TUNNEL_LOG" 2>&1 &
  tunnel_pid=$!
}

start_model
start_proxy
start_tunnel

echo "Kinetic watchdog active. Authenticated API: http://127.0.0.1:${PORT:-8080}/v1"

while true; do
  sleep 20
  if ! kill -0 "$model_pid" 2>/dev/null; then
    echo "Kinetic exited; restarting..."
    start_model
  fi
  if ! kill -0 "$proxy_pid" 2>/dev/null; then
    echo "Auth proxy exited; restarting..."
    start_proxy
  fi
  if ! kill -0 "$tunnel_pid" 2>/dev/null; then
    echo "Tunnel exited; restarting..."
    start_tunnel
  fi
  URL="$(grep -oE 'https://[a-zA-Z0-9.-]+\.trycloudflare\.com' "$TUNNEL_LOG" | head -n1 || true)"
  if [ -n "$URL" ] && [ "$URL" != "$LAST_URL" ]; then
    echo "NEXUS_PUBLIC_URL=$URL"
    LAST_URL="$URL"
  fi
  if curl -fsS -H "Authorization: Bearer ${NEXUS_API_KEY}" "http://127.0.0.1:${PORT:-8080}/health" >/dev/null 2>&1; then
    echo "Authenticated model API health: OK"
  else
    echo "API proxy/model: starting or not ready"
  fi
done
