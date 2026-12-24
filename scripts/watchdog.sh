#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p logs
MODEL_LOG="$PWD/logs/model.log"
TUNNEL_LOG="$PWD/logs/tunnel.log"
model_pid=""
tunnel_pid=""
LAST_URL=""

stop_children() {
  [ -z "$model_pid" ] || kill "$model_pid" 2>/dev/null || true
  [ -z "$tunnel_pid" ] || kill "$tunnel_pid" 2>/dev/null || true
  wait 2>/dev/null || true
}
trap stop_children EXIT INT TERM

start_model() {
  echo "Starting llama.cpp API..."
  bash scripts/start-model.sh >>"$MODEL_LOG" 2>&1 &
  model_pid=$!
}

start_tunnel() {
  echo "Starting Cloudflare Quick Tunnel..."
  bash scripts/start-tunnel.sh >"$TUNNEL_LOG" 2>&1 &
  tunnel_pid=$!
}

start_model
start_tunnel

echo "Watchdog active. GitHub Actions controls the maximum lifetime."
echo "Local API: http://127.0.0.1:${PORT:-8080}/v1"

while true; do
  sleep 20

  if ! kill -0 "$model_pid" 2>/dev/null; then
    echo "Model exited; restarting..."
    start_model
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

  if curl -fsS "http://127.0.0.1:${PORT:-8080}/health" >/dev/null 2>&1; then
    echo "API health: OK"
  else
    echo "API health: starting/not ready"
  fi
done
