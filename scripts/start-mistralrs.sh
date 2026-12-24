#!/usr/bin/env bash
set -Eeuo pipefail

MODEL_PATH="${MODEL_PATH:-models/Qwen3.5-9B-Q4_K_M.gguf}"
MODEL_PORT="${MODEL_PORT:-8081}"
CONTEXT_SIZE="${CONTEXT_SIZE:-65536}"

test -s "$MODEL_PATH" || { echo "Model file missing: $MODEL_PATH" >&2; exit 1; }
command -v mistralrs >/dev/null 2>&1 || {
  export PATH="$HOME/.local/bin:$PATH"
}

echo "Starting mistral.rs with Qwen3.5-9B, context=$CONTEXT_SIZE"
exec "$HOME/.local/bin/mistralrs" serve \
  --host 127.0.0.1 \
  --port "$MODEL_PORT" \
  --max-model-len "$CONTEXT_SIZE" \
  -f "$MODEL_PATH"
