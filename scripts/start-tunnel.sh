#!/usr/bin/env bash
set -Eeuo pipefail
PORT="${PORT:-8080}"
exec cloudflared tunnel --no-autoupdate --url "http://127.0.0.1:$PORT"
